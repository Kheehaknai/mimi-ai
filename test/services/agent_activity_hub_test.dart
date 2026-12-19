import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/services/agent_activity_hub.dart';
import 'package:personal_agent_app/widgets/agent_group/group_chat_coordinator.dart';

void main() {
  group('AgentActivityHub', () {
    late AgentActivityHub hub;
    setUp(() => hub = AgentActivityHub());

    test('startTask then finishTask records real state and timestamps', () {
      var notified = 0;
      hub.addListener(() => notified++);
      final id = hub.startTask(
        id: 't1',
        groupId: 'g',
        agentId: 'a1',
        agentName: 'ที่ปรึกษาท่องเที่ยว',
        brief: 'plan a trip',
      );
      expect(hub.tasks.single.state, TaskState.running);
      expect(hub.tasks.single.startedAt, isNotNull);
      expect(hub.tasks.single.finishedAt, isNull);

      hub.finishTask(id, state: TaskState.done, result: 'ok');
      expect(hub.tasks.single.state, TaskState.done);
      expect(hub.tasks.single.finishedAt, isNotNull);
      expect(hub.tasks.single.resultPreview, 'ok');
      expect(notified, 2);
    });

    test('result preview is truncated', () {
      hub.startTask(id: 't', groupId: 'g', agentId: 'a', agentName: 'n', brief: 'b');
      hub.finishTask('t', state: TaskState.error, result: 'x' * 1000);
      expect(
        hub.tasks.single.resultPreview!.length,
        AgentActivityHub.previewLength + 1,
      );
    });

    test('reportStatuses only notifies on change', () {
      var notified = 0;
      hub.addListener(() => notified++);
      final s = {'a': AgentStatus.thinking};
      hub.reportStatuses(groupId: 'g', coordinatorId: 'c', statuses: s);
      hub.reportStatuses(groupId: 'g', coordinatorId: 'c', statuses: Map.of(s));
      expect(notified, 1);
      expect(hub.agentStatus['a'], AgentStatus.thinking);
      expect(hub.coordinatorId, 'c');
    });

    test('finishTask with unknown id is ignored', () {
      hub.finishTask('missing', state: TaskState.done);
      expect(hub.tasks, isEmpty);
    });
  });
}
