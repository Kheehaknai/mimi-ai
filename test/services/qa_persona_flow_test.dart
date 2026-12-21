import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'package:personal_agent_app/widgets/agent_group/qa_flow.dart';

/// Mock QA examples: no AI is called. They show the exact format written in
/// assets/agents/qa.md and check that QaFlow reads it as intended.
void main() {
  final food = StudioRoster.food.name;
  final travel = StudioRoster.travel.name;
  final team = [for (final s in StudioRoster.all) s.name];

  String persona(String key) =>
      File('assets/agents/$key.md').readAsStringSync();

  // Example 1: food brief (Thai).
  const foodBrief = 'แนะนำเมนูมื้อเย็นสำหรับ 2 คน งบไม่เกิน 200 บาท';
  const foodGood =
      'เมนูเสนอ: ข้าวผัดกะเพราไข่ดาว 2 จาน ประมาณ 100 บาท (ราคาโดยประมาณ ปี 2569 ให้ตรวจซ้ำ)';
  const foodBad = 'เมนูเสนอ: สเต๊กเนื้อ 2 ชุด 450 บาท';

  const passVerdict =
      'ผลตรวจ: ผ่าน\n'
      'เหตุผล: ตรง brief งบไม่เกิน 200 บาท มีคำเตือนให้ตรวจราคาซ้ำ\n'
      'สิ่งที่ต้องแก้: ไม่มี\n'
      'แผนกที่ต้องแก้: ไม่มี';
  final failVerdict =
      'ผลตรวจ: ไม่ผ่าน\n'
      'เหตุผล: เกินงบ 200 บาท และไม่มีคำเตือนราคา\n'
      'สิ่งที่ต้องแก้: 1) เปลี่ยนเมนูให้รวมไม่เกิน 200 บาท 2) เพิ่มคำเตือนตรวจราคาซ้ำ\n'
      'แผนกที่ต้องแก้: $food';

  // Example 2: travel brief (English, two pieces, one fails).
  const tripBrief = 'Plan 2 days in Chiang Mai under 6,000 baht';
  const tripVerdict =
      'Result: fail\n'
      'Reason: day 2 has no budget breakdown\n'
      'To fix: add the budget per category\n'
      'แผนกที่ต้องแก้: ที่ปรึกษาท่องเที่ยว';

  group('QA verdict format in qa.md is what QaFlow parses', () {
    test('persona documents the labels the parser reads', () {
      final qa = persona('qa');
      for (final label in [
        'ผลตรวจ: ผ่าน',
        'ผลตรวจ: ไม่ผ่าน',
        'Result: pass',
        'Result: fail',
        'แผนกที่ต้องแก้',
        'สิ่งที่ต้องแก้',
      ]) {
        expect(qa, contains(label), reason: label);
      }
      expect(qa, contains('ผ่านบางส่วน'));
      expect(File('assets/agents/qa.md').lengthSync(), lessThan(9000));
    });

    test('pass example: review brief carries the work, PASS clears it', () {
      final q = QaFlow()..recordWork(food, foodGood);
      final brief = q.reviewBrief(foodBrief);
      expect(brief, contains(foodBrief));
      expect(brief, contains('<work agent="$food">\n$foodGood'));
      expect(QaFlow.parseVerdict(passVerdict), QaVerdict.pass);
      final note = q.applyReview(passVerdict, team);
      expect(note, contains('PASS'));
      expect(q.attemptOf(food), 1);
    });

    test('fail example: goes back to the named expert with a fix list', () {
      final q = QaFlow()..recordWork(food, foodBad);
      expect(QaFlow.parseVerdict(failVerdict), QaVerdict.fail);
      final note = q.applyReview(failVerdict, team);
      expect(note, contains('"$food"'));
      expect(note, contains('rework 1 of ${QaFlow.maxRework}'));
      expect(q.attemptOf(food), 2);
      expect(q.isReworkExhausted(food), isFalse);
    });

    test('english work: Result: fail is read, Thai department still found', () {
      final q = QaFlow()..recordWork(travel, 'Day 1 ... Day 2 ...');
      expect(q.reviewBrief(tripBrief), contains(tripBrief));
      expect(QaFlow.parseVerdict(tripVerdict), QaVerdict.fail);
      final note = q.applyReview(tripVerdict, team);
      expect(note, contains('"$travel"'));
      expect(note, isNot(contains('"$food"')));
    });

    test('two pieces: one failing block fails the review and names only it', () {
      const two =
          'ผลตรวจ: ผ่าน\nเหตุผล: ชิ้นอาหารครบ\nสิ่งที่ต้องแก้: ไม่มี\nแผนกที่ต้องแก้: ไม่มี\n\n'
          'ผลตรวจ: ไม่ผ่าน\nเหตุผล: ชิ้นเที่ยวไม่มีงบ\nสิ่งที่ต้องแก้: เพิ่มงบ\n'
          'แผนกที่ต้องแก้: ที่ปรึกษาท่องเที่ยว';
      final q = QaFlow()
        ..recordWork(food, foodGood)
        ..recordWork(travel, 'แผน 2 วัน');
      final note = q.applyReview(two, team);
      expect(QaFlow.parseVerdict(two), QaVerdict.fail);
      expect(note, contains('"$travel"'));
      expect(note, isNot(contains('"$food"')));
    });

    test('formats the persona forbids are not trusted', () {
      expect(QaFlow.parseVerdict('ผลตรวจ: ผ่านบางส่วน'), QaVerdict.fail);
      expect(QaFlow.parseVerdict('ผลตรวจ: ผ่าน หรือ ไม่ผ่าน'), isNull);
      expect(QaFlow.parseVerdict('ดูดีมาก ผ่านแน่นอน'), isNull);
    });

    test('rework runs out after two sends back, then the user is told', () {
      final q = QaFlow();
      for (var i = 0; i < QaFlow.maxRework; i++) {
        q.recordWork(food, foodBad);
        q.applyReview(failVerdict, team);
      }
      q.recordWork(food, foodBad);
      expect(q.applyReview(failVerdict, team), contains('rework limit'));
      expect(q.isReworkExhausted(food), isTrue);
    });
  });

  group('specialists know how to rework', () {
    test('every work-producing persona has the rework block', () {
      for (final key in [
        'pm',
        'food',
        'travel',
        'fortune',
        'tcas',
        'dev',
        'graphic',
        'video',
      ]) {
        final t = persona(key);
        expect(t, contains('<rework>'), reason: key);
        expect(t, contains('สิ่งที่ต้องแก้'), reason: key);
        expect(t, contains('แก้แล้ว:'), reason: key);
        // The rework block must come before the rules block.
        expect(t.indexOf('<rework>'), lessThan(t.indexOf('<rules>')));
      }
    });

    test('QA and the front desk are not given the rework block', () {
      expect(persona('qa'), isNot(contains('<rework>')));
      expect(persona('serve'), isNot(contains('<rework>')));
    });

    test(
      'specialists answer politely in Thai and serve knows the 2-rework limit',
      () {
        for (final key in [
          'pm',
          'food',
          'travel',
          'fortune',
          'tcas',
          'dev',
          'graphic',
          'video',
        ]) {
          expect(persona(key), contains('ภาษาไทยสุภาพ'), reason: key);
        }
        final serve = persona('serve');
        expect(serve, contains('ไม่เกิน 2 รอบ'));
        expect(serve, isNot(contains('2-3 รอบ')));
        expect(serve, contains('[System]'));
      },
    );

    test('team names QA may write exist in the roster exactly', () {
      for (final n in [food, travel]) {
        expect(team, contains(n));
      }
      expect(team.toSet().length, team.length);
    });
  });

  group('quick-start cards match personas', () {
    test('tcas can outline a portfolio without inventing criteria', () {
      final t = persona('tcas');
      expect(t, contains('พอร์ตโฟลิโอ'));
      expect(t, contains('ห้ามบอกว่าคณะใดต้องการอะไร'));
    });

    test('video states what to do when length does not fit a template', () {
      final t = persona('video');
      expect(t, contains('ไม่ตรงเทมเพลต'));
      expect(t, contains('ห้ามเขียนว่าเรนเดอร์ได้ตามความยาวที่ขอ'));
    });
  });
}
