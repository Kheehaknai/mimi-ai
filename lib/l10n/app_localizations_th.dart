// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'MIMI AI';

  @override
  String get appTagline => 'ผู้ช่วยส่วนตัวหลายเอเจนต์ของคุณ';

  @override
  String get settingsLanguage => 'ภาษา';

  @override
  String get settingsLanguageSubtitle => 'เลือกภาษาที่ใช้แสดงในแอป';

  @override
  String get languageThai => 'ไทย';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystem => 'ตามระบบ';

  @override
  String get agentStatusIdle => 'ว่าง';

  @override
  String get agentStatusThinking => 'กำลังคิด';

  @override
  String get agentStatusReplied => 'ตอบแล้ว';

  @override
  String get agentStatusError => 'ผิดพลาด';

  @override
  String get agentStatusTimeout => 'หมดเวลา';

  @override
  String get agentStatusCancelled => 'ถูกหยุด';

  @override
  String systemErrorGeneric(String error) {
    return 'เกิดข้อผิดพลาด: $error';
  }

  @override
  String get systemStopped => 'ผู้ใช้หยุดการทำงาน';

  @override
  String get systemTimeout => 'ไม่มีการตอบกลับ หมดเวลา';

  @override
  String systemGroupJoined(String name) {
    return '$name เข้าร่วมกลุ่ม';
  }

  @override
  String systemAgentError(String name, String error) {
    return '$name เกิดข้อผิดพลาด: $error';
  }

  @override
  String systemAgentTimeout(String name) {
    return '$name ไม่ตอบกลับภายในเวลาที่กำหนด';
  }

  @override
  String systemAgentCancelled(String name) {
    return '$name ถูกหยุดการทำงาน';
  }

  @override
  String get privacyFreeTierNotice =>
      'ระหว่างทดสอบ/demo ใช้ข้อมูลสมมติเท่านั้น — Gemini ระดับฟรีอาจนำข้อมูลไปปรับปรุงบริการ';

  @override
  String rateLimitWaiting(int seconds, int attempt, int max) {
    return 'กำลังรอโควตา ลองใหม่ใน $seconds วินาที (ครั้งที่ $attempt/$max)';
  }

  @override
  String rateLimitFailed(int max) {
    return 'ส่งคำขอถี่เกินโควตา (429) ระบบลองใหม่ $max ครั้งแล้วยังไม่ผ่าน กรุณารอสักครู่แล้วส่งใหม่';
  }

  @override
  String get rateLimitDaily =>
      'โควตารายวันของโมเดลนี้หมดแล้ว (429) ลองใหม่พรุ่งนี้ หรือเปลี่ยนโมเดล/ผู้ให้บริการในหน้าตั้งค่า';
}
