import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/screens/message_list_page.dart';

void main() {
  test('plainPreview removes raw Markdown markers', () {
    expect(plainPreview('**สรุปทริป** วันที่ 1\n- ไปวัด\n- กินข้าว'),
        'สรุปทริป วันที่ 1 ไปวัด - กินข้าว'.replaceAll(' - ', ' '));
    expect(plainPreview('## หัวข้อ\n`code` ปกติ'), 'หัวข้อ code ปกติ');
    expect(plainPreview('plain text'), 'plain text');
  });
}
