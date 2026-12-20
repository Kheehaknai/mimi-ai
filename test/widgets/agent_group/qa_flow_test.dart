import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/widgets/agent_group/qa_flow.dart';

void main() {
  const food = 'ที่ปรึกษาอาหาร';
  const travel = 'ที่ปรึกษาท่องเที่ยว';
  const names = [food, travel];

  group('parseVerdict', () {
    test('reads labelled Thai and English verdicts', () {
      expect(
        QaFlow.parseVerdict('- ผลตรวจ: ผ่าน\n- เหตุผล: ครบ'),
        QaVerdict.pass,
      );
      expect(QaFlow.parseVerdict('**ผลตรวจ:** **ไม่ผ่าน**'), QaVerdict.fail);
      expect(QaFlow.parseVerdict('ผลตรวจ: ❌ ไม่ผ่าน'), QaVerdict.fail);
      // Real Gemini output of 2026-12-20.
      expect(
        QaFlow.parseVerdict(
          '**เมนู:** ข้าวผัด\n**ประเมิน:** **ผ่าน** (งบไม่เกิน)',
        ),
        QaVerdict.pass,
      );
      expect(QaFlow.parseVerdict('Result: pass'), QaVerdict.pass);
      expect(QaFlow.parseVerdict('Result: FAIL'), QaVerdict.fail);
    });

    test('partial pass or one failed piece fails the review', () {
      expect(QaFlow.parseVerdict('ผลตรวจ: ผ่านบางส่วน'), QaVerdict.fail);
      expect(
        QaFlow.parseVerdict('ผลตรวจ: ผ่าน\nผลตรวจ: ไม่ผ่าน'),
        QaVerdict.fail,
      );
    });

    test('never guesses without a labelled verdict', () {
      expect(QaFlow.parseVerdict('ข้อ 1 ผ่าน ข้อ 2 ไม่แน่ใจ'), isNull);
      expect(QaFlow.parseVerdict('ผลตรวจ: ผ่าน หรือ ไม่ผ่าน'), isNull);
      expect(QaFlow.parseVerdict(''), isNull);
    });
  });

  test('review brief carries the real work, shortened when very long', () {
    final q = QaFlow()
      ..recordWork(food, 'ข้าวผัดไข่ 80 บาท')
      ..recordWork(travel, 'x' * (QaFlow.maxWorkChars + 5));
    final brief = q.reviewBrief('ตรวจงาน');
    expect(brief, startsWith('ตรวจงาน'));
    expect(brief, contains('<work agent="$food">\nข้าวผัดไข่ 80 บาท'));
    expect(brief, contains('cut: 5 more'));
  });

  test('fail goes back only to the named department', () {
    final q = QaFlow()
      ..recordWork(food, 'a')
      ..recordWork(travel, 'b');
    final note = q.applyReview('ผลตรวจ: ไม่ผ่าน\nแผนกที่ต้องแก้: $food', names);
    expect(note, contains('"$food"'));
    expect(note, isNot(contains(travel)));
    expect(q.attemptOf(food), 2);
    expect(q.attemptOf(travel), 1);
  });

  test('fail without a department goes back to the reviewed work', () {
    final q = QaFlow()..recordWork(travel, 'b');
    expect(q.applyReview('ผลตรวจ: ไม่ผ่าน', names), contains(travel));
  });

  test('stops after two reworks; a pass resets the count', () {
    final q = QaFlow();
    for (var i = 1; i <= QaFlow.maxRework; i++) {
      q.recordWork(food, 'v$i');
      q.applyReview('ผลตรวจ: ไม่ผ่าน', names);
      expect(q.isReworkExhausted(food), isFalse);
    }
    q.recordWork(food, 'v3');
    expect(
      q.applyReview('ผลตรวจ: ไม่ผ่าน', names),
      contains('rework limit (2) reached'),
    );
    expect(q.isReworkExhausted(food), isTrue);

    final ok = QaFlow()..recordWork(food, 'v1');
    ok.applyReview('ผลตรวจ: ไม่ผ่าน', names);
    ok.recordWork(food, 'v2');
    expect(ok.applyReview('ผลตรวจ: ผ่าน', names), contains('PASS'));
    expect(ok.attemptOf(food), 1);
  });

  test('an unclear verdict is reported as not passed', () {
    final q = QaFlow()..recordWork(food, 'a');
    expect(q.applyReview('ดูดีครับ', names), contains('Do not tell the user'));
    expect(q.attemptOf(food), 1);
  });
}
