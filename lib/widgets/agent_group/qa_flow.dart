/// Result of one review by the QA lead.
enum QaVerdict { pass, fail }

/// QA gate of one user message: gives QA the real work, reads its verdict and
/// limits how often a specialist's work is sent back. Pure Dart, no I/O.
///
/// The coordinator (LLM) still decides whom to call; this class supplies facts
/// and enforces the limit.
class QaFlow {
  /// Times one specialist's work may be sent back.
  static const int maxRework = 2;

  /// Longest piece of work copied into the review brief (free-tier tokens).
  static const int maxWorkChars = 6000;

  final Map<String, String> _pending = {};
  final Map<String, int> _fails = {};

  /// Newest work per specialist, kept after a review for the rework brief.
  final Map<String, String> _latest = {};
  List<String> _sendBack = const [];
  bool _autoReworkUsed = false;

  void reset() {
    _pending.clear();
    _fails.clear();
    _latest.clear();
    _sendBack = const [];
    _autoReworkUsed = false;
  }

  bool get hasUnreviewedWork => _pending.isNotEmpty;

  /// Specialists the app itself sends back after the first rejection of a user
  /// message; empty afterwards. Small models tend to report the failure instead
  /// of delegating again, so the first rework does not depend on them.
  List<String> takeAutoRework() {
    final names = _sendBack;
    _sendBack = const [];
    if (_autoReworkUsed || names.isEmpty) return const [];
    _autoReworkUsed = true;
    return names;
  }

  /// Brief for [agent] after QA rejected its work with [review].
  String reworkBrief(String agent, String review) =>
      'QA rejected your work. Fix every point and return the complete corrected '
      'work, not only the changes. If a requirement cannot be met in reality, say '
      'so plainly and offer the closest option that keeps the hard limits; never '
      'invent prices or facts to make it fit.\n\n'
      '<previous_work>\n${_latest[agent] ?? '(missing)'}\n</previous_work>\n\n'
      '<qa_review>\n$review\n</qa_review>';

  /// Newest work of [agents] for the coordinator, which only sees QA's answer.
  String latestWork(Iterable<String> agents) => [
    for (final a in agents)
      if (_latest[a] != null) '<work agent="$a">\n${_latest[a]}\n</work>',
  ].join('\n\n');

  /// 1 = first try, 2+ = rework after QA rejected it.
  int attemptOf(String agent) => (_fails[agent] ?? 0) + 1;

  bool isReworkExhausted(String agent) => (_fails[agent] ?? 0) > maxRework;

  /// Remembers finished work that QA has not seen yet (newest version wins).
  void recordWork(String agent, String text) {
    if (text.trim().isEmpty) return;
    _pending[agent] = text.trim();
    _latest[agent] = text.trim();
  }

  /// The coordinator's brief plus the actual work and the verdict format.
  String reviewBrief(String brief) {
    final b = StringBuffer(brief);
    for (final e in _pending.entries) {
      final text = e.value.length > maxWorkChars
          ? '${e.value.substring(0, maxWorkChars)}\n[cut: ${e.value.length - maxWorkChars} more characters not shown]'
          : e.value;
      b.write('\n\n<work agent="${e.key}">\n$text\n</work>');
    }
    b.write(
      '\n\nReview the work above itself, not only its description. '
      'Judge it against the user\'s original request: check every hard limit '
      '(budget, number of people, dates, must-have items) and add up the numbers. '
      'If one limit is not met, the work fails, even when the work admits it. '
      'The first line must be exactly "ผลตรวจ: ผ่าน" or "ผลตรวจ: ไม่ผ่าน" '
      '(English work: "Result: pass" or "Result: fail"), then the reasons, '
      'what to fix, and "แผนกที่ต้องแก้: <exact team name>".',
    );
    return b.toString();
  }

  /// Applies a finished review; [specialists] are the names QA may send back to.
  /// Returns the note to append for the coordinator.
  String applyReview(String text, Iterable<String> specialists) {
    final verdict = parseVerdict(text);
    _sendBack = const [];
    switch (verdict) {
      case null:
        return '[System] QA gave no clear verdict. Do not tell the user this work passed QA.';
      case QaVerdict.pass:
        for (final a in _pending.keys) {
          _fails.remove(a);
        }
        _pending.clear();
        return '[System] QA verdict: PASS. Present the result to the user.';
      case QaVerdict.fail:
        var targets = _departments(text, specialists);
        if (targets.isEmpty) targets = _pending.keys.toList();
        _pending.clear();
        if (targets.isEmpty) {
          return '[System] QA verdict: FAIL. Tell the user honestly what is missing.';
        }
        for (final t in targets) {
          _fails[t] = (_fails[t] ?? 0) + 1;
        }
        _sendBack = [
          for (final t in targets)
            if (_latest[t] != null && !isReworkExhausted(t)) t,
        ];
        final lines = [
          for (final t in targets)
            isReworkExhausted(t)
                ? '- "$t": rework limit ($maxRework) reached. Do not delegate it again; tell the user honestly what still fails and ask how to continue.'
                : '- "$t": send it back with the full fix list and the previous work (rework ${_fails[t]} of $maxRework), then ask QA again.',
        ];
        return '[System] QA verdict: FAIL.\n${lines.join('\n')}';
    }
  }

  static final _verdictPattern = RegExp(
    r'(?:ผลตรวจ|ผลการตรวจ(?:สอบ)?|ผลประเมิน|ประเมิน|verdict|result)'
    r'[\s:\uFF1A\-–✅❌]*'
    r'(ไม่ผ่าน|ผ่านบางส่วน|ผ่าน(?!\s*(?:หรือ|/)\s*ไม่ผ่าน)|fail|pass(?!\s*(?:or|/)\s*fail))',
    caseSensitive: false,
  );

  /// Reads the labelled verdict. Several pieces: one failure fails the review.
  /// Null when there is no labelled verdict (never guessed from free text).
  static QaVerdict? parseVerdict(String text) {
    final plain = text.replaceAll(RegExp(r'[*_`#]'), '');
    QaVerdict? verdict;
    for (final m in _verdictPattern.allMatches(plain)) {
      final v = m.group(1)!.toLowerCase();
      if (v != 'ผ่าน' && v != 'pass') return QaVerdict.fail;
      verdict = QaVerdict.pass;
    }
    return verdict;
  }

  static List<String> _departments(String text, Iterable<String> names) {
    final found = <String>[];
    for (final m in RegExp(
      r'แผนกที่ต้องแก้(.*?)(?=ผลตรวจ|$)',
      dotAll: true,
    ).allMatches(text)) {
      for (final n in names) {
        if (m.group(1)!.contains(n) && !found.contains(n)) found.add(n);
      }
    }
    return found;
  }
}
