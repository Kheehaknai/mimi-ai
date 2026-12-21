import 'task_plan_tool.dart';

/// Result of a state transition attempt.
class TransitionResult {
  final bool ok;
  final String? error;
  final String? warning;

  const TransitionResult.ok({this.warning}) : ok = true, error = null;
  const TransitionResult.error(this.error, {this.warning}) : ok = false;
}

/// Result of verify().
class VerifyResult {
  final bool passed;
  final String message;

  const VerifyResult(this.passed, this.message);
}

/// Result of advance().
class AdvanceResult {
  final bool ok;
  final String message;
  final String? nextTaskId;

  const AdvanceResult(this.ok, this.message, {this.nextTaskId});
}

/// Pure state machine for TaskPlan.
///
/// All state mutations must go through this machine; it enforces:
/// - Valid state transitions (no skip-step, no multi-in_progress leaf)
/// - Dependency checks (dependsOn must be all done before starting)
/// - Parent-child sync (parent done only when all children done)
/// - Create-time validation (unique IDs, no cycles, valid refs)
class TaskPlanStateMachine {
  final TaskPlan plan;

  TaskPlanStateMachine(this.plan);

  // ── create-time validation ──────────────────────────────────────────

  /// Validates the task list at create time.
  /// Returns null if valid, or an error message.
  String? validateCreate() {
    final tasks = plan.tasks;
    if (tasks.isEmpty) return 'The task list is empty';

    // 1. Unique IDs
    final ids = <String>{};
    for (final t in tasks) {
      if (ids.contains(t.id)) return 'Duplicate task ID ${t.id}';
      ids.add(t.id);
    }

    // 2. parent must exist
    for (final t in tasks) {
      if (t.parentId != null && !ids.contains(t.parentId)) {
        return 'Parent task ${t.parentId} of task ${t.id} does not exist';
      }
    }

    // 3. dependsOn must exist
    for (final t in tasks) {
      for (final dep in t.dependsOn) {
        if (!ids.contains(dep)) {
          return 'Dependency $dep of task ${t.id} does not exist';
        }
      }
    }

    // 4. No parent cycles
    for (final t in tasks) {
      String? p = t.parentId;
      final visited = <String>{};
      while (p != null) {
        if (!visited.add(p)) return 'The parent chain of task ${t.id} contains a cycle';
        p = tasks.cast<TaskNode?>().firstWhere(
              (x) => x?.id == p,
              orElse: () => null,
            )?.parentId;
      }
    }

    // 5. No dependency cycles
    for (final t in tasks) {
      final stack = <String>[t.id];
      final visiting = <String>{t.id};
      final err = _checkDepCycle(t.id, tasks, visiting, stack);
      if (err != null) return err;
    }

    // 6. dep cannot point to self
    for (final t in tasks) {
      if (t.dependsOn.contains(t.id)) {
        return 'Task ${t.id} cannot depend on itself (dependency cycle)';
      }
    }

    // 7. At least one leaf task
    final leafCount = tasks.where((t) => t.isLeaf(tasks)).length;
    if (leafCount == 0) return 'A plan must have at least one leaf task';

    return null; // valid
  }

  String? _checkDepCycle(
    String id,
    List<TaskNode> tasks,
    Set<String> visiting,
    List<String> stack,
  ) {
    final task = tasks.cast<TaskNode?>().firstWhere(
          (t) => t?.id == id,
          orElse: () => null,
        );
    if (task == null) return null;
    for (final dep in task.dependsOn) {
      if (visiting.contains(dep)) {
        stack.add(dep);
        return 'Dependency cycle: ${stack.join(' → ')}';
      }
      visiting.add(dep);
      stack.add(dep);
      final err = _checkDepCycle(dep, tasks, visiting, stack);
      if (err != null) return err;
      stack.removeLast();
      visiting.remove(dep);
    }
    return null;
  }

  /// Returns the first pending leaf task that is ready to execute,
  /// or null if none are ready.
  TaskNode? firstExecutableLeaf() {
    final leaves = plan.tasks.where((t) => t.isLeaf(plan.tasks)).toList();
    for (final leaf in leaves) {
      if (leaf.status != TaskStatus.pending) continue;
      if (!_depsSatisfied(leaf)) continue;
      if (!_parentCanProgress(leaf)) continue;
      return leaf;
    }
    return null;
  }

  // ── state transitions ───────────────────────────────────────────────

  /// Attempt to transition [taskId] to [newStatus].
  TransitionResult transition(
    String taskId,
    TaskStatus newStatus, {
    String? note,
    String? blockedReason,
  }) {
    final task = plan.findTask(taskId);
    if (task == null) return TransitionResult.error('Task $taskId not found');

    final old = task.status;

    // Idempotent cases
    if (old == newStatus) {
      // done → done, failed → failed: allow silently
      if (old == TaskStatus.done || old == TaskStatus.failed) {
        return const TransitionResult.ok();
      }
      // pending → pending, inProgress → inProgress, blocked → blocked: warn
      return TransitionResult.ok(
        warning: 'Task $taskId is already $newStatus',
      );
    }

    // Forbidden: done / failed cannot regress
    if (old == TaskStatus.done || old == TaskStatus.failed) {
      return TransitionResult.error(
        'Task $taskId is already ${old == TaskStatus.done ? 'done' : 'failed'} and cannot be reverted',
      );
    }

    // Check target transition validity
    switch (newStatus) {
      case TaskStatus.pending:
        return TransitionResult.error('A task cannot be reverted to pending');

      case TaskStatus.inProgress:
        return _transitionToInProgress(task, note);

      case TaskStatus.done:
        return _transitionToDone(task, note);

      case TaskStatus.failed:
        return _transitionToFailed(task, note, blockedReason);

      case TaskStatus.blocked:
        return _transitionToBlocked(task, note, blockedReason);
    }
  }

  TransitionResult _transitionToInProgress(TaskNode task, String? note) {
    // Must satisfy dependencies
    if (!_depsSatisfied(task)) {
      final unmet = task.dependsOn
          .where((depId) {
            final d = plan.findTask(depId);
            return d == null || d.status != TaskStatus.done;
          })
          .join(', ');
      return TransitionResult.error(
        'Dependencies not done for task ${task.id}: $unmet',
      );
    }

    // Parent must be able to progress
    if (!_parentCanProgress(task)) {
      final parent = plan.findTask(task.parentId!);
      return TransitionResult.error(
        'Parent task ${task.parentId} is ${parent?.status.name}, so its subtask cannot advance',
      );
    }

    // No other leaf task already in_progress
    final leaves = plan.tasks.where((t) => t.isLeaf(plan.tasks)).toList();
    final otherInProgress = leaves.where(
      (t) => t.id != task.id && t.status == TaskStatus.inProgress,
    );
    if (otherInProgress.isNotEmpty) {
      final ids = otherInProgress.map((t) => t.id).join(', ');
      return TransitionResult.error(
        'Another leaf task is already running: $ids. Finish or block it before starting a new task.',
      );
    }

    // Apply transition
    task.status = TaskStatus.inProgress;
    if (note != null) task.note = note;
    if (task.blockedReason != null) task.blockedReason = null; // clear block
    _syncParents(task);
    return const TransitionResult.ok();
  }

  TransitionResult _transitionToDone(TaskNode task, String? note) {
    // If parent task: all children must be done
    final children = plan.tasks.where((t) => t.parentId == task.id).toList();
    if (children.isNotEmpty) {
      final notDone = children.where(
        (c) => c.status != TaskStatus.done && c.status != TaskStatus.failed,
      );
      if (notDone.isNotEmpty) {
        final ids = notDone.map((c) => c.id).join(', ');
        return TransitionResult.error(
          'Parent task ${task.id} cannot be marked done directly; subtasks not done: $ids',
        );
      }
    }

    task.status = TaskStatus.done;
    if (note != null) task.note = note;
    _syncParents(task);
    return const TransitionResult.ok();
  }

  TransitionResult _transitionToFailed(
    TaskNode task,
    String? note,
    String? blockedReason,
  ) {
    if ((note == null || note.isEmpty) && (blockedReason == null || blockedReason.isEmpty)) {
      return TransitionResult.error(
        'A note explaining the reason is required when setting a task to failed',
      );
    }
    task.status = TaskStatus.failed;
    if (note != null) task.note = note;
    if (blockedReason != null) task.blockedReason = blockedReason;
    _syncParents(task);
    return const TransitionResult.ok();
  }

  TransitionResult _transitionToBlocked(
    TaskNode task,
    String? note,
    String? blockedReason,
  ) {
    if ((note == null || note.isEmpty) && (blockedReason == null || blockedReason.isEmpty)) {
      return TransitionResult.error(
        'A note or blockedReason is required when setting a task to blocked',
      );
    }
    task.status = TaskStatus.blocked;
    if (note != null) task.note = note;
    if (blockedReason != null) task.blockedReason = blockedReason;
    _syncParents(task);
    return const TransitionResult.ok();
  }

  // ── advance ──────────────────────────────────────────────────────────

  /// Completes the current in_progress leaf task and picks the next ready leaf.
  AdvanceResult advance() {
    // 1. Find current in_progress leaf
    final leaves = plan.tasks.where((t) => t.isLeaf(plan.tasks)).toList();
    final current = leaves.where((t) => t.status == TaskStatus.inProgress);

    if (current.isEmpty) {
      // No in_progress leaf — check if we have ready pending leaves
      final next = firstExecutableLeaf();
      if (next != null) {
        next.status = TaskStatus.inProgress;
        _syncParents(next);
        return AdvanceResult(
          true,
          'No task was running; ${next.id} "${next.title}" was set to in progress automatically',
          nextTaskId: next.id,
        );
      }
      // Nothing ready — report blockers
      return AdvanceResult(
        false,
        _buildBlockedReport(),
      );
    }

    if (current.length > 1) {
      // Multiple in_progress leaves — auto-repair
      final ids = current.map((t) => t.id).join(', ');
      return AdvanceResult(
        false,
        'Multiple leaf tasks are running: $ids. Use update to set one to done/failed/blocked, then advance.',
      );
    }

    final cur = current.first;
    cur.status = TaskStatus.done;
    _syncParents(cur);

    // Find next ready leaf
    final next = firstExecutableLeaf();
    if (next != null) {
      next.status = TaskStatus.inProgress;
      _syncParents(next);
      return AdvanceResult(
        true,
        '✅ Completed ${cur.id} "${cur.title}", next: ${next.id} "${next.title}"',
        nextTaskId: next.id,
      );
    }

    // Check if everything is done or failed
    final allDoneOrFailed = plan.tasks.every(
      (t) => t.status == TaskStatus.done || t.status == TaskStatus.failed,
    );
    if (allDoneOrFailed) {
      return AdvanceResult(
        true,
        '✅ Completed ${cur.id} "${cur.title}"\n⚠️ All steps are done. Call verify and pass it before giving the final answer.',
      );
    }

    // Some tasks remain but none are ready
    return AdvanceResult(
      true,
      '✅ Completed ${cur.id} "${cur.title}"\n'
      '${_buildBlockedReport()}',
    );
  }

  String _buildBlockedReport() {
    final pending = plan.tasks
        .where((t) =>
            t.status == TaskStatus.pending || t.status == TaskStatus.blocked)
        .toList();
    if (pending.isEmpty) return 'There are no waiting tasks';

    final buf = StringBuffer();
    buf.writeln('These tasks are not ready yet:');
    for (final t in pending) {
      final reasons = <String>[];
      if (t.status == TaskStatus.blocked) {
        reasons.add('blocked${t.blockedReason != null ? ': ${t.blockedReason}' : ''}');
      }
      for (final dep in t.dependsOn) {
        final d = plan.findTask(dep);
        if (d != null && d.status != TaskStatus.done) {
          reasons.add('dependency ${d.id} "${d.title}" is not done (current: ${d.status.name})');
        }
      }
      if (t.parentId != null) {
        final p = plan.findTask(t.parentId!);
        if (p != null &&
            p.status != TaskStatus.inProgress &&
            p.status != TaskStatus.done) {
          reasons.add('parent task ${p.id} is ${p.status.name}');
        }
      }
      final reasonText = reasons.isEmpty ? 'unknown reason' : reasons.join('; ');
      buf.writeln('  ⬜ ${t.id} "${t.title}" — $reasonText');
    }
    buf.writeln('\nSuggestions:');
    buf.writeln('  - update(task_id, blocked, blockedReason) — block a task that cannot proceed');
    buf.writeln('  - update(task_id, failed, note) — mark as failed');
    buf.writeln('  - update(task_id, in_progress) — start manually (dependencies must be met)');
    return buf.toString();
  }

  // ── verify ───────────────────────────────────────────────────────────

  /// Verifies that all tasks are done or failed, and returns actionable
  /// recovery paths if not.
  VerifyResult verify() {
    final notDone = plan.tasks
        .where((t) =>
            t.status != TaskStatus.done && t.status != TaskStatus.failed)
        .toList();

    if (notDone.isEmpty) {
      // Also check parent-child consistency
      final inconsistent = <String>[];
      for (final t in plan.tasks) {
        final children = plan.tasks.where((c) => c.parentId == t.id).toList();
        if (children.isNotEmpty) {
          if (children.every((c) => c.status == TaskStatus.done) &&
              t.status != TaskStatus.done) {
            inconsistent.add('parent task ${t.id} should be done (all subtasks are done)');
          }
          if (children.any((c) => c.status == TaskStatus.inProgress) &&
              t.status != TaskStatus.inProgress) {
            inconsistent.add('parent task ${t.id} should be in_progress (a subtask is running)');
          }
        }
      }
      if (inconsistent.isNotEmpty) {
        return VerifyResult(
          false,
          '❌ Verification failed! Parent/child task states are inconsistent:\n${inconsistent.map((s) => '  - $s').join('\n')}\n'
          'Fix with update, then verify again.',
        );
      }
      plan.verified = true;
      return const VerifyResult(
        true,
        '✅ Verification passed! All tasks are done. You can now give the final answer.',
      );
    }

    plan.verified = false;

    // Build detailed recovery report
    final buf = StringBuffer();
    buf.writeln('❌ Verification failed! ${notDone.length} task(s) are not done:');
    buf.writeln();

    for (final t in notDone) {
      final statusLabel = switch (t.status) {
        TaskStatus.pending => 'pending',
        TaskStatus.inProgress => 'in progress',
        TaskStatus.blocked => 'blocked',
        _ => t.status.name,
      };
      buf.write('  ${t.id} "${t.title}" — $statusLabel');

      if (t.blockedReason != null) {
        buf.write(' | Blocked reason: ${t.blockedReason}');
      }
      buf.writeln();

      // Show unmet dependencies
      final unmetDeps = t.dependsOn
          .where((depId) {
            final d = plan.findTask(depId);
            return d == null || d.status != TaskStatus.done;
          })
          .toList();
      if (unmetDeps.isNotEmpty) {
        buf.writeln('    Unmet dependencies: ${unmetDeps.join(', ')}');
      }
    }

    buf.writeln();
    buf.writeln('📋 Recommended actions:');
    buf.writeln('  - If a task is blocked: update(task_id, blocked, blockedReason)');
    buf.writeln('  - If a task failed: update(task_id, failed, note)');
    buf.writeln('  - If you can continue: advance() or update(task_id, in_progress)');
    buf.writeln('  - Call verify again when done');

    return VerifyResult(false, buf.toString());
  }

  // ── parent sync ──────────────────────────────────────────────────────

  /// Sync parent status based on children statuses, iterating upward through
  /// the tree. Uses a while loop to avoid stack overflow on deeply nested plans.
  void _syncParents(TaskNode task) {
    var current = task;
    while (current.parentId != null) {
      final parentId = current.parentId!;
      final parent = plan.findTask(parentId);
      if (parent == null) return;

      final children = plan.tasks.where((t) => t.parentId == parentId).toList();
      if (children.isEmpty) return;

      if (children.every((c) => c.status == TaskStatus.done)) {
        parent.status = TaskStatus.done;
      } else if (children.any((c) => c.status == TaskStatus.failed)) {
        parent.status = TaskStatus.failed;
      } else if (children.any((c) => c.status == TaskStatus.blocked) &&
          !children.any((c) => c.status == TaskStatus.inProgress)) {
        parent.status = TaskStatus.blocked;
      } else if (children.any((c) => c.status == TaskStatus.inProgress)) {
        parent.status = TaskStatus.inProgress;
      } else {
        parent.status = TaskStatus.pending;
      }

      current = parent;
    }
  }

  // ── helpers ───────────────────────────────────────────────────────────

  bool _depsSatisfied(TaskNode task) {
    for (final depId in task.dependsOn) {
      final dep = plan.findTask(depId);
      if (dep == null || dep.status != TaskStatus.done) return false;
    }
    return true;
  }

  bool _parentCanProgress(TaskNode task) {
    if (task.parentId == null) return true;
    final parent = plan.findTask(task.parentId!);
    if (parent == null) return true;
    // Parent must be in_progress, done, or pending (not failed/blocked)
    return parent.status != TaskStatus.failed &&
        parent.status != TaskStatus.blocked;
  }
}
