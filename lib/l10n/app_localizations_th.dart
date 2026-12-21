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
  String get appTagline => 'สตูดิโอไลฟ์สไตล์ครบวงจร';

  @override
  String get officeTaskMonitorTitle => 'มอนิเตอร์งาน';

  @override
  String get officeTitle => 'ออฟฟิศ';

  @override
  String get officeMockBadge => 'จำลอง';

  @override
  String get officeMockBanner =>
      'จำลอง — ข้อมูลตัวอย่าง ไม่ใช่งานจริง (ยังไม่มีงานจากทีม)';

  @override
  String get officeAgentsHeader => 'สถานะทีม';

  @override
  String get officeTasksHeader => 'รายการงาน';

  @override
  String get officeNoTasks => 'ยังไม่มีงานที่มอบหมาย';

  @override
  String get officeStatusUnknown => 'ยังไม่ทราบ';

  @override
  String get officeStarted => 'เริ่ม';

  @override
  String get officeFinished => 'จบ';

  @override
  String get officeDuration => 'ใช้เวลา';

  @override
  String get officeResult => 'ผลลัพธ์';

  @override
  String get officeError => 'ข้อผิดพลาด';

  @override
  String get officeRunning => 'กำลังทำ';

  @override
  String get officeRequests => 'คำขอ AI';

  @override
  String get officeVerdictPass => 'QA ผ่าน';

  @override
  String get officeVerdictFail => 'QA ไม่ผ่าน';

  @override
  String officeRework(int count) {
    return 'ถูกตีกลับ แก้ครั้งที่ $count';
  }

  @override
  String get officeAttempt => 'ครั้งที่';

  @override
  String get officeCurrentTask => 'งานปัจจุบัน';

  @override
  String get officeLastTask => 'งานล่าสุด';

  @override
  String get officeNothingYet => 'ยังไม่มีงาน';

  @override
  String get officeAgentIdle => 'ว่าง';

  @override
  String get officeAgentThinking => 'กำลังคิด';

  @override
  String get officeAgentReplied => 'ตอบแล้ว';

  @override
  String get officeAgentError => 'ผิดพลาด';

  @override
  String get officeAgentTimeout => 'หมดเวลา';

  @override
  String get officeAgentCancelled => 'ถูกยกเลิก';

  @override
  String get officeTaskQueued => 'รอคิว';

  @override
  String get officeTaskRunning => 'กำลังทำ';

  @override
  String get officeTaskDone => 'เสร็จ';

  @override
  String get officeTaskError => 'ผิดพลาด';

  @override
  String get officeTaskTimeout => 'หมดเวลา';

  @override
  String get officeTaskCancelled => 'ถูกยกเลิก';

  @override
  String get officeZoomIn => 'ขยาย';

  @override
  String get officeZoomOut => 'ย่อ';

  @override
  String get officeZoomFit => 'พอดีจอ';

  @override
  String get officeGroupFront => 'หน้าบ้าน';

  @override
  String get officeGroupManagement => 'บริหาร';

  @override
  String get officeGroupAdvisor => 'ที่ปรึกษา';

  @override
  String get officeGroupProduction => 'ผลิต';

  @override
  String get officeGroupQuality => 'ตรวจสอบ';

  @override
  String officeDurationSeconds(int s) {
    return '$s วินาที';
  }

  @override
  String officeDurationMinutes(int m, int s) {
    return '$m นาที $s วินาที';
  }

  @override
  String get officeCommandTeam => 'สั่งงานทีม';

  @override
  String get settingsLanguage => 'ภาษา';

  @override
  String get officeFlairChat1 => 'กาแฟหมดอีกแล้ว';

  @override
  String get officeFlairChat2 => 'ประชุมนี้ส่งข้อความก็ได้นะ';

  @override
  String get officeFlairChat3 => 'วันนี้บั๊กน่ารักผิดปกติ';

  @override
  String get officeFlairChat4 => 'เมื่อไหร่จะถึงวันศุกร์';

  @override
  String get officeFlairChat5 => 'ใครกดรีเฟรชอีกแล้ว';

  @override
  String get officeFlairChat6 => 'งานเสร็จแล้ว… มั้ง';

  @override
  String officeTipWorking(String name, String task) {
    return '$name: กำลังทำ $task';
  }

  @override
  String officeTipStatus(String name, String status) {
    return '$name: $status';
  }

  @override
  String officeTipIdle(String name, String doing) {
    return '$name: ว่าง · $doing';
  }

  @override
  String officeTipSample(String text) {
    return 'จำลอง · $text';
  }

  @override
  String get officeDoSitting => 'นั่งพักที่โต๊ะ';

  @override
  String get officeDoWalking => 'กำลังเดินเล่น';

  @override
  String get officeDoSofa => 'กำลังนอนโซฟา';

  @override
  String get officeDoStool => 'กำลังนั่งเก้าอี้กลม';

  @override
  String get officeDoCafeOrder => 'กำลังสั่งกาแฟ';

  @override
  String get officeDoCafeTable => 'กำลังนั่งจิบกาแฟ';

  @override
  String get officeDoChat => 'กำลังคุยกัน';

  @override
  String get officeDoCarrying => 'กำลังเดินส่งงาน';

  @override
  String get officeWaitingTeam => 'รอทีม';

  @override
  String officeTipWaiting(String name) {
    return '$name: รอทีม';
  }

  @override
  String officeTipWaitingRework(String name, int round) {
    return '$name: รอทีม · ตีกลับครั้งที่ $round';
  }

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
  String rateLimitQueued(int seconds) {
    return 'เว้นจังหวะไม่ให้เกินโควตาต่อนาที ส่งต่อใน $seconds วินาที';
  }

  @override
  String rateLimitFailed(int max) {
    return 'ส่งคำขอถี่เกินโควตา (429) ระบบลองใหม่ $max ครั้งแล้วยังไม่ผ่าน กรุณารอสักครู่แล้วส่งใหม่';
  }

  @override
  String get rateLimitDaily =>
      'โควตารายวันของโมเดลนี้หมดแล้ว (429) ลองใหม่พรุ่งนี้ หรือเปลี่ยนโมเดล/ผู้ให้บริการในหน้าตั้งค่า';

  @override
  String get commonCancel => 'ยกเลิก';

  @override
  String get commonDelete => 'ลบ';

  @override
  String get commonRetry => 'ลองใหม่';

  @override
  String get commonSave => 'บันทึก';

  @override
  String get commonBack => 'ย้อนกลับ';

  @override
  String get stateErrorTitle => 'เกิดข้อผิดพลาด';

  @override
  String get chatMenuMore => 'เพิ่มเติม';

  @override
  String get chatMenuBrowser => 'เบราว์เซอร์';

  @override
  String get chatMenuTerminal => 'เทอร์มินัลแซนด์บ็อกซ์';

  @override
  String get chatMenuNewChat => 'แชทใหม่';

  @override
  String get chatMenuSessionInfo => 'ข้อมูลเซสชัน';

  @override
  String get chatLoadingConversation => 'กำลังโหลดการสนทนา…';

  @override
  String get chatLoadOlder => 'โหลดข้อความก่อนหน้า';

  @override
  String get chatLoadNewer => 'โหลดข้อความล่าสุด';

  @override
  String get chatInputCompressing => 'กำลังบีบอัดบริบท…';

  @override
  String get chatInputReplyToContinue => 'ตอบเพื่อดำเนินการต่อ…';

  @override
  String get chatInputAddCaption => 'เพิ่มคำอธิบาย (ไม่บังคับ)';

  @override
  String chatInputMessageTo(String appName) {
    return 'ส่งข้อความถึง $appName';
  }

  @override
  String get chatAiDisclaimer =>
      'AI อาจผิดพลาดได้ โปรดตรวจสอบข้อมูลสำคัญอีกครั้ง';

  @override
  String get chatAttachmentImageHint => 'รูปภาพ · แตะ + เพื่อเปลี่ยน';

  @override
  String get chatAttachmentDocHint => 'เอกสาร · แตะ + เพื่อเปลี่ยน';

  @override
  String get drawerAgnesCredit => 'การสร้างภาพและวิดีโอใช้ Agnes-AI';

  @override
  String get drawerNotes => 'โน้ต';

  @override
  String get drawerMedia => 'สื่อ';

  @override
  String get drawerAgentGroup => 'กลุ่มเอเจนต์';

  @override
  String get drawerRecent => 'ล่าสุด';

  @override
  String get drawerNoConversations => 'ยังไม่มีการสนทนา';

  @override
  String get drawerNewChat => 'แชทใหม่';

  @override
  String get drawerDeleteTitle => 'ลบการสนทนา';

  @override
  String drawerDeleteConfirm(String title) {
    return 'ต้องการลบ \"$title\" หรือไม่?';
  }

  @override
  String get groupLoadEarlier => 'ดูข้อความก่อนหน้า';

  @override
  String groupLoadEarlierCount(int count) {
    return 'ดูข้อความก่อนหน้า ($count ข้อความ)';
  }

  @override
  String get groupEmptyHint =>
      'พิมพ์ข้อความได้เลย ระบบจะเรียกเอเจนต์มาตอบให้อัตโนมัติ\nหรือ @ชื่อ เพื่อเรียกเอเจนต์เข้าร่วมสนทนา';

  @override
  String get groupInputNoMembers => 'เพิ่มเอเจนต์เข้ากลุ่มก่อน';

  @override
  String get groupInputHint => 'พิมพ์ข้อความ, @ชื่อ เพื่อเรียกเอเจนต์';

  @override
  String get groupInputFooter =>
      'พิมพ์ข้อความได้เลย ระบบจะเรียกเอเจนต์ให้อัตโนมัติ';

  @override
  String groupParticipants(int count) {
    return 'มีส่วนร่วม $count คน';
  }

  @override
  String groupRoundBadge(int round) {
    return 'รอบที่ $round';
  }

  @override
  String get groupMentionTitle => 'เลือกเอเจนต์ที่จะ @';

  @override
  String get toolWeather => 'พยากรณ์อากาศ';

  @override
  String get toolSearxng => 'ค้นหา SearXNG';

  @override
  String get toolTavily => 'ค้นหา Tavily';

  @override
  String get toolWebFetch => 'ดึงหน้าเว็บ';

  @override
  String get toolToolSearch => 'ค้นหาเครื่องมือ';

  @override
  String get toolDeferExecute => 'เรียกใช้เครื่องมือที่เลื่อนไว้';

  @override
  String get toolGenerateImage => 'สร้างภาพ';

  @override
  String get toolGenerateVideo => 'สร้างวิดีโอ';

  @override
  String get toolNone => 'ไม่มีเครื่องมือที่ใช้ได้';

  @override
  String chatUnreadMessages(int count) {
    return 'มีข้อความใหม่ $count ข้อความ';
  }

  @override
  String get agentChatNeedConfig => 'โปรดตั้งค่า AI backend ในหน้าตั้งค่าก่อน';

  @override
  String get agentChatTimeout => '[การเชื่อมต่อหมดเวลา โปรดลองใหม่]';

  @override
  String agentChatStart(String name) {
    return 'เริ่มคุยกับ $name กันเลย~';
  }

  @override
  String get agentEditNameRequired => 'โปรดกรอกชื่อเอเจนต์';

  @override
  String get agentEditTitleNew => 'สร้างเอเจนต์ใหม่';

  @override
  String get agentEditTitleEdit => 'แก้ไขเอเจนต์';

  @override
  String get agentEditName => 'ชื่อ';

  @override
  String get agentEditNameHint => 'เช่น ผู้จัดการผลิตภัณฑ์';

  @override
  String get agentEditRole => 'คำอธิบายหน้าที่';

  @override
  String get agentEditRoleHint => 'สรุปสั้น ๆ ว่าเก่งเรื่องอะไร';

  @override
  String get agentEditPromptSubtitle =>
      'กำหนดบทบาท สไตล์ และกฎการทำงานของเอเจนต์';

  @override
  String get agentEditPromptHint => '<role>\nคุณคือ...\n</role>';

  @override
  String get agentEditBackend => 'AI backend';

  @override
  String get agentEditFollowGlobal => 'ตามค่าเริ่มต้นของระบบ';

  @override
  String get agentEditModel => 'โมเดล';

  @override
  String get agentEditModelHint => 'เช่น gpt-4o, claude-3-opus';

  @override
  String get agentEditTools => 'เครื่องมือที่ใช้ได้';

  @override
  String get agentEditToolsSubtitle => 'เลือกเครื่องมือที่เอเจนต์ใช้ได้';

  @override
  String get contactEmptyTitle => 'ยังไม่มีเอเจนต์';

  @override
  String get contactEmptySubtitle => 'แตะ + มุมขวาบนเพื่อสร้างเอเจนต์ตัวแรก';

  @override
  String get contactGroupsHeader => 'กลุ่มแชท';

  @override
  String contactDeleteGroupConfirm(String name) {
    return 'ต้องการลบ \"$name\" หรือไม่?';
  }

  @override
  String get contactDeleteAgentTitle => 'ลบเอเจนต์';

  @override
  String contactDeleteAgentConfirm(String name) {
    return 'ต้องการลบ \"$name\" หรือไม่?';
  }

  @override
  String get contactDeleteGroupTitle => 'ลบกลุ่ม';

  @override
  String get contactNewAgent => 'สร้างเอเจนต์';

  @override
  String get commonEdit => 'แก้ไข';

  @override
  String groupMemberCount(int count) {
    return 'สมาชิก $count คน';
  }

  @override
  String get groupEditNameRequired => 'โปรดกรอกชื่อกลุ่ม';

  @override
  String get groupEditTitleNew => 'สร้างกลุ่มใหม่';

  @override
  String get groupEditTitleEdit => 'แก้ไขกลุ่ม';

  @override
  String get groupEditName => 'ชื่อกลุ่ม';

  @override
  String get groupEditDesc => 'คำอธิบาย (ไม่บังคับ)';

  @override
  String get groupEditPickAgents => 'เลือกเอเจนต์';

  @override
  String get groupEditNoAgents => 'ยังไม่มีเอเจนต์ในคลัง สร้างก่อนเลย';

  @override
  String get messagesTitle => 'ข้อความ';

  @override
  String get messagesEmptyTitle => 'ยังไม่มีข้อความ';

  @override
  String get messagesEmptySubtitle =>
      'แตะ + มุมขวาบนเพื่อสร้างแชทกลุ่ม หรือไปที่หน้าเอเจนต์เพื่อเริ่มคุย';

  @override
  String messagesYouPrefix(String text) {
    return 'คุณ: $text';
  }

  @override
  String get messagesDeleteGroup => 'ลบกลุ่ม';

  @override
  String get messagesDeleteHistory => 'ลบประวัติแชท';

  @override
  String messagesDeleteGroupConfirm(String name) {
    return 'ต้องการลบ \"$name\" หรือไม่?';
  }

  @override
  String messagesDeleteHistoryConfirm(String name) {
    return 'ต้องการลบประวัติแชทกับ \"$name\" หรือไม่?';
  }

  @override
  String get messagesCreateGroup => 'สร้างแชทกลุ่ม';

  @override
  String get timeJustNow => 'เมื่อสักครู่';

  @override
  String timeMinutesAgo(int count) {
    return '$count นาทีที่แล้ว';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count ชั่วโมงที่แล้ว';
  }

  @override
  String weekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'จ.',
      'tue': 'อ.',
      'wed': 'พ.',
      'thu': 'พฤ.',
      'fri': 'ศ.',
      'sat': 'ส.',
      'other': 'อา.',
    });
    return '$_temp0';
  }

  @override
  String get toolLabel00 => 'ดูตำแหน่ง';

  @override
  String get toolLabel01 => 'ค้นหา SearXNG';

  @override
  String get toolLabel02 => 'ค้นหา Tavily';

  @override
  String get toolLabel03 => 'ค้นหาเชิงลึก';

  @override
  String get toolLabel04 => 'ดึงหน้าเว็บ';

  @override
  String get toolLabel05 => 'ตั้งการแจ้งเตือน';

  @override
  String get toolLabel06 => 'สร้างภาพ';

  @override
  String get toolLabel07 => 'สร้างวิดีโอ';

  @override
  String get toolLabel08 => 'บันทึกโน้ต';

  @override
  String get toolLabel09 => 'ดูโน้ต';

  @override
  String get toolLabel10 => 'อ่านโน้ต';

  @override
  String get toolLabel11 => 'แก้ไขโน้ต';

  @override
  String get toolLabel12 => 'ลบโน้ต';

  @override
  String get toolLabel13 => 'โน้ตภาพและข้อความ';

  @override
  String get toolLabel14 => 'ดูปฏิทิน';

  @override
  String get toolLabel15 => 'เพิ่มกิจกรรมในปฏิทิน';

  @override
  String get toolLabel16 => 'ลบกิจกรรมในปฏิทิน';

  @override
  String get toolLabel17 => 'สรุปข่าว AI รายวัน';

  @override
  String get toolLabel18 => 'แสดงรายการโฟลเดอร์';

  @override
  String get toolLabel19 => 'อ่านไฟล์';

  @override
  String get toolLabel20 => 'เขียนไฟล์';

  @override
  String get toolLabel21 => 'สร้างโฟลเดอร์';

  @override
  String get toolLabel22 => 'ลบไฟล์';

  @override
  String get toolLabel23 => 'ไล่ดูโฟลเดอร์';

  @override
  String get toolLabel24 => 'ดูสกิล';

  @override
  String get toolLabel25 => 'อ่านสกิล';

  @override
  String get toolLabel26 => 'อ่านขั้นตอน';

  @override
  String get toolLabel27 => 'สร้างสกิล';

  @override
  String get toolLabel28 => 'จับคู่สกิล';

  @override
  String get toolLabel29 => 'แผนงาน · สร้าง';

  @override
  String get toolLabel30 => 'แผนงาน · อัปเดต';

  @override
  String get toolLabel31 => 'แผนงาน · ดำเนินการต่อ';

  @override
  String get toolLabel32 => 'แผนงาน · ดู';

  @override
  String get toolLabel33 => 'แผนงาน · ตรวจสอบ';

  @override
  String get toolLabel34 => 'แผนงาน · ล้าง';

  @override
  String get toolLabel35 => 'ค้นหาเครื่องมือ';

  @override
  String get toolLabel36 => 'เรียกใช้เครื่องมือที่เลื่อนไว้';

  @override
  String get toolLabel37 => 'ดูเวลา';

  @override
  String get toolLabel38 => 'ถามผู้ใช้';

  @override
  String get toolLabel39 => 'เปิดหน้าในเบราว์เซอร์';

  @override
  String get toolLabel40 => 'สแนปช็อตหน้าเว็บ';

  @override
  String get toolLabel41 => 'คลิกองค์ประกอบ';

  @override
  String get toolLabel42 => 'พิมพ์ข้อความ';

  @override
  String get toolLabel43 => 'กรอกฟอร์ม';

  @override
  String get toolLabel44 => 'รันสคริปต์';

  @override
  String get toolLabel45 => 'ย้อนกลับในเบราว์เซอร์';

  @override
  String get toolLabel46 => 'ปิดเบราว์เซอร์';

  @override
  String get toolLabel47 => 'จับภาพหน้าจอเบราว์เซอร์';

  @override
  String get toolLabel48 => 'อ่านข้อความในหน้าเว็บ';

  @override
  String get toolLabel49 => 'ดึงเนื้อหาหลัก';

  @override
  String get toolLabel50 => 'ข้อมูลหน้าเว็บ';

  @override
  String get toolLabel51 => 'ค้นหาองค์ประกอบ';

  @override
  String get toolLabel52 => 'เลื่อนหน้า';

  @override
  String get toolLabel53 => 'รอโหลดหน้า';

  @override
  String get toolLabel54 => 'ค้นหา';

  @override
  String get toolLabel55 => 'ตั้ง User-Agent';

  @override
  String get toolLabel56 => 'ตั้งวิวพอร์ต';

  @override
  String get toolLabel57 => 'อ่านคุกกี้';

  @override
  String get toolLabel58 => 'ตั้งคุกกี้';

  @override
  String get toolLabel59 => 'วางเมาส์บนองค์ประกอบ';

  @override
  String get toolLabel60 => 'โครง DOM';

  @override
  String get toolLabel61 => 'เลื่อนและเก็บข้อมูล';

  @override
  String get toolLabel62 => 'ดูสภาพอากาศ';

  @override
  String get toolLabelCtxRead => 'เอกสารบริบท · อ่าน';

  @override
  String get toolLabelCtxWrite => 'เอกสารบริบท · เขียน';

  @override
  String get toolLabelDelegate => 'มอบหมายงาน';

  @override
  String toolLabelDelegateTo(String agent) {
    return 'มอบหมายงานให้ \"$agent\"';
  }

  @override
  String get docLabelKnowledge => 'ฐานความรู้';

  @override
  String get settingsTitle => 'ตั้งค่า';

  @override
  String get settingsSectionApp => 'แอปพลิเคชัน';

  @override
  String get settingsTheme => 'ธีม';

  @override
  String get themeLight => 'สว่าง';

  @override
  String get themeDark => 'มืด';

  @override
  String get themeSystem => 'ตามระบบ';

  @override
  String get settingsModel => 'โมเดล';

  @override
  String get settingsManage => 'จัดการ';

  @override
  String get settingsImageCache => 'แคชรูปภาพ';

  @override
  String get settingsSectionSpeech => 'บริการเสียง';

  @override
  String get settingsSpeechService => 'บริการเสียง';

  @override
  String get speechSystem => 'ระบบ';

  @override
  String get settingsSectionDebug => 'ดีบัก';

  @override
  String get settingsEnableLog => 'เปิดบันทึกการทำงาน';

  @override
  String get settingsEnableLogSubtitle => 'บันทึกล็อกเพื่อใช้ตรวจสอบปัญหา';

  @override
  String get settingsSectionAbout => 'เกี่ยวกับ';

  @override
  String get settingsCheckUpdate => 'ตรวจสอบอัปเดต';

  @override
  String get settingsRunLog => 'ล็อกการทำงาน';

  @override
  String get settingsOn => 'เปิด';

  @override
  String get settingsOff => 'ปิด';

  @override
  String get settingsTokenUsage => 'การใช้ Token';

  @override
  String get settingsTokenUsageSubtitle => 'คำนวณต้นทุนตามผู้ให้บริการ/โมเดล';

  @override
  String get settingsAbout => 'เกี่ยวกับแอป';

  @override
  String get settingsAcknowledgements => 'กิตติกรรมประกาศ';

  @override
  String get settingsBubbleColor => 'สีบับเบิลแชท';

  @override
  String get bubbleDefault => 'ค่าเริ่มต้น';

  @override
  String get bubbleGraphite => 'เทากราไฟต์';

  @override
  String get bubbleIndigo => 'คราม';

  @override
  String get bubbleTeal => 'เขียวน้ำทะเล';

  @override
  String get bubbleGreen => 'เขียว';

  @override
  String get bubbleOrange => 'ส้ม';

  @override
  String get bubblePink => 'ชมพู';

  @override
  String get bubblePurple => 'ม่วง';

  @override
  String get updateChecking => 'กำลังตรวจสอบอัปเดต…';

  @override
  String get updateCheckFailed => 'ตรวจสอบอัปเดตไม่สำเร็จ';

  @override
  String get updateRetryLater => 'โปรดลองใหม่ภายหลัง';

  @override
  String get updateUpToDate => 'เป็นเวอร์ชันล่าสุดแล้ว';

  @override
  String updateCurrentVersion(String version) {
    return 'เวอร์ชันปัจจุบัน v$version';
  }

  @override
  String get commonOk => 'ตกลง';

  @override
  String updateNewVersion(String version) {
    return 'พบเวอร์ชันใหม่ v$version';
  }

  @override
  String updateCurrentVersionLine(String version) {
    return 'เวอร์ชันปัจจุบัน: $version';
  }

  @override
  String get updateLater => 'ไว้ทีหลัง';

  @override
  String get updateNow => 'อัปเดตเลย';

  @override
  String get updateNoPackage => 'ไม่มีไฟล์ติดตั้ง';

  @override
  String get updateCheckNetwork => 'โปรดตรวจสอบเครือข่ายแล้วลองใหม่';

  @override
  String get updateDownloadDone => 'ดาวน์โหลดเสร็จแล้ว';

  @override
  String get updateDownloading => 'กำลังดาวน์โหลดอัปเดต…';

  @override
  String get updatePreparingInstall => 'กำลังเตรียมติดตั้ง…';

  @override
  String get updateConnecting => 'กำลังเชื่อมต่อ…';

  @override
  String get updateDownloadFailed => 'ดาวน์โหลดไม่สำเร็จ';

  @override
  String get updateInstalling => 'กำลังติดตั้ง…';

  @override
  String get updateInstallFailed => 'ติดตั้งไม่สำเร็จ';

  @override
  String get updateInstallManually =>
      'โปรดติดตั้งด้วยตนเองหรือตรวจสอบการอนุญาต';

  @override
  String get modelTitle => 'โมเดล';

  @override
  String get modelSectionChat => 'ตั้งค่าการสนทนา';

  @override
  String get modelVendor => 'ผู้ให้บริการ AI';

  @override
  String get modelNotConfigured => 'ยังไม่ได้ตั้งค่า';

  @override
  String get modelChatModel => 'โมเดลสนทนา';

  @override
  String get modelNotSet => 'ยังไม่ได้เลือก';

  @override
  String get modelThinkingEffort => 'ระดับการคิด';

  @override
  String get modelThinkingHint =>
      'ควบคุมความลึกของการให้เหตุผล ใช้ได้เฉพาะโมเดลที่รองรับ';

  @override
  String get thinkingLow => 'ต่ำ';

  @override
  String get thinkingMedium => 'กลาง';

  @override
  String get thinkingHigh => 'สูง';

  @override
  String get thinkingLowDesc => 'ตอบเร็ว เหมาะกับงานง่าย';

  @override
  String get thinkingMediumDesc => 'สมดุลระหว่างความเร็วและความลึก (แนะนำ)';

  @override
  String get thinkingHighDesc => 'คิดเชิงลึก เหมาะกับงานที่ซับซ้อน';

  @override
  String get modelContextWindow => 'หน้าต่างบริบท';

  @override
  String get modelContextWindowHint =>
      'กำหนดขนาดหน้าต่างบริบทของโมเดล ระบบจะบีบอัดบริบทอัตโนมัติเมื่อใช้ประมาณ 80% (หน้าต่างเล็กจะสำรองที่ให้ผลลัพธ์ จึงบีบอัดเร็วขึ้น)';

  @override
  String get modelCustom => 'กำหนดเอง';

  @override
  String get modelCustomTokensHint => 'ใส่จำนวน token ที่ต้องการ';

  @override
  String get modelCustomContextTitle => 'กำหนดหน้าต่างบริบทเอง';

  @override
  String get modelEnterTokens => 'ใส่จำนวน token';

  @override
  String get modelSectionVendorInfo => 'ข้อมูลผู้ให้บริการ';

  @override
  String get modelVendorName => 'ชื่อ';

  @override
  String get bubbleCopied => 'คัดลอกแล้ว';

  @override
  String get bubbleCopy => 'คัดลอก';

  @override
  String get bubbleSpeak => 'อ่านออกเสียง';

  @override
  String get bubbleRegenerate => 'สร้างใหม่';

  @override
  String bubbleSpeakFailed(String error) {
    return 'อ่านออกเสียงไม่สำเร็จ: $error';
  }

  @override
  String get bubbleUnknownError => 'ข้อผิดพลาดที่ไม่ทราบสาเหตุ';

  @override
  String get bubbleImageLoadFailed => 'โหลดรูปภาพไม่สำเร็จ';

  @override
  String get bubbleDocAttachment => 'เอกสารแนบ';

  @override
  String get bubbleThinking => 'กำลังคิด';

  @override
  String bubbleStepFailed(String label) {
    return '$label (ล้มเหลว)';
  }

  @override
  String get bubbleThinkingAndTools => 'การคิดและการเรียกใช้เครื่องมือ';

  @override
  String get mediaPlayerOpenFailed => 'เปิดเครื่องเล่นของระบบไม่ได้';

  @override
  String get mediaVideo => 'วิดีโอ';

  @override
  String get mediaLoadFailed => 'โหลดไม่สำเร็จ';

  @override
  String get mediaLoading => 'กำลังโหลด…';

  @override
  String get mediaCopiedToClipboard => 'คัดลอกไปยังคลิปบอร์ดแล้ว';

  @override
  String get mediaSavedToGallery => 'บันทึกลงแกลเลอรีแล้ว';

  @override
  String mediaSaveFailed(String error) {
    return 'บันทึกไม่สำเร็จ: $error';
  }

  @override
  String get mediaTapToPlay => 'แตะเพื่อเล่นด้วยเครื่องเล่นของระบบ';

  @override
  String mediaPlayFailed(String error) {
    return 'เล่นไม่ได้: $error';
  }

  @override
  String get mediaOpenWithPlayer => 'เปิดด้วยเครื่องเล่น';

  @override
  String get modelPickerTitle => 'เลือกโมเดล';

  @override
  String get modelPickerAuto => 'เลือกอัตโนมัติ';

  @override
  String get modelPickerManual => 'พิมพ์เอง';

  @override
  String get modelPickerSwitchManual => 'เปลี่ยนไปพิมพ์เอง';

  @override
  String get modelPickerNoModels => 'ไม่พบโมเดลที่ใช้ได้';

  @override
  String get modelPickerEnterName => 'ใส่ชื่อโมเดล';

  @override
  String get modelPickerNameHint => 'เช่น gpt-4o, claude-3-5-sonnet';

  @override
  String get modelPickerUse => 'ใช้';

  @override
  String get sessionInfoNearThreshold =>
      'ใกล้ถึงเกณฑ์บีบอัด ระบบจะบีบอัดอัตโนมัติเร็ว ๆ นี้';

  @override
  String get sessionInfoHigh => 'ใช้ค่อนข้างมาก โปรดระวังความยาวบริบท';

  @override
  String get sessionInfoNormal => 'การใช้งานปกติ';

  @override
  String get sessionInfoTitle => 'ข้อมูลเซสชัน';

  @override
  String get sessionInfoContextUsage => 'การใช้หน้าต่างบริบท';

  @override
  String sessionInfoApprox(String used, String total) {
    return 'ประมาณ $used / $total';
  }

  @override
  String sessionInfoEstimateNote(int percent) {
    return 'ค่าเป็นการประมาณ (ไม่ใช่การแยก token จริง) ระบบจะบีบอัดอัตโนมัติเมื่อใช้ประมาณ $percent%';
  }

  @override
  String get scratchTitle => 'สมุดร่างของ AI';

  @override
  String get attachAdd => 'เพิ่มไฟล์แนบ';

  @override
  String get attachImage => 'รูปภาพ';

  @override
  String get attachDocument => 'เอกสาร';

  @override
  String attachPickFailed(String error) {
    return 'เลือกไฟล์ไม่สำเร็จ: $error';
  }

  @override
  String get taskPlanDone => 'เสร็จสิ้น';

  @override
  String get taskPlanPendingVerify => 'รอตรวจสอบ';

  @override
  String get ctxDocSoul => 'บุคลิก AI';

  @override
  String get ctxDocUser => 'ข้อมูลผู้ใช้';

  @override
  String get ctxDocAgent => 'ประสบการณ์การทำงาน';

  @override
  String get ctxDocMemory => 'ความจำระยะยาว';

  @override
  String get ctxDocKnowledge => 'ฐานความรู้';

  @override
  String get ctxDocSoulDesc => 'บุคลิกและสไตล์ของ AI';

  @override
  String get ctxDocUserDesc => 'ข้อมูลและความชอบของคุณ';

  @override
  String get ctxDocAgentDesc => 'ประสบการณ์และเคล็ดลับการทำงาน';

  @override
  String get ctxDocMemoryDesc => 'ความจำระยะยาวข้ามสถานการณ์';

  @override
  String get ctxDocKnowledgeDesc => 'ฐานความรู้อ้างอิง';

  @override
  String get scratchReadFailed => 'อ่านไม่สำเร็จ';

  @override
  String get scratchEmptyFile => '(ไฟล์ว่าง)';

  @override
  String get scratchEmptyTitle => 'สมุดร่างยังว่างอยู่';

  @override
  String get scratchEmptySubtitle =>
      'ผลลัพธ์ระหว่างทางของงานซับซ้อนที่ AI ทำจะถูกเขียนไว้ที่นี่';

  @override
  String get terminalTitle => 'เทอร์มินัลแซนด์บ็อกซ์';

  @override
  String get terminalClear => 'ล้าง';

  @override
  String get terminalClose => 'ปิดเทอร์มินัล';

  @override
  String get terminalHint =>
      'พิมพ์คำสั่งในแซนด์บ็อกซ์ หรือให้ AI สั่งผ่านเครื่องมือ terminal_run';

  @override
  String terminalStreamError(String error) {
    return 'สตรีมเอาต์พุตของเทอร์มินัลผิดพลาด: $error';
  }

  @override
  String terminalNotReady(String diag) {
    return 'สภาพแวดล้อมเทอร์มินัลยังไม่พร้อม (bash ไม่ได้เริ่ม) $diag';
  }

  @override
  String terminalDiag(String diag) {
    return '\nการวินิจฉัย: $diag';
  }

  @override
  String get browserBack => 'ย้อนกลับ';

  @override
  String get browserUrlHint => 'ใส่ URL หรือคำค้นหา';

  @override
  String get browserClose => 'ปิดเบราว์เซอร์';

  @override
  String get browserAndroidOnly => 'เบราว์เซอร์รองรับเฉพาะ Android';

  @override
  String get browserHint =>
      'เปิดดูเองได้ หรือให้ AI ควบคุมผ่านเครื่องมือ browser_*';

  @override
  String get browserSnapshot => 'สแนปช็อต';

  @override
  String browserElements(int count) {
    return 'องค์ประกอบในหน้า ($count)';
  }

  @override
  String get browserCollapse => 'ย่อ';

  @override
  String get browserNoElements => 'ไม่มีองค์ประกอบที่โต้ตอบได้ในหน้านี้';

  @override
  String get browserNoText => '(ไม่มีข้อความ)';

  @override
  String get searchTypeChat => 'แชท';

  @override
  String get searchTypeNote => 'โน้ต';

  @override
  String searchMessageCount(int count) {
    return '$count ข้อความ';
  }

  @override
  String get searchHint => 'ค้นหาแชท, โน้ต…';

  @override
  String get searchEmptyTitle => 'พิมพ์คำค้นหา';

  @override
  String get searchEmptySubtitle => 'ค้นหาในแชทและโน้ต';

  @override
  String get searchNoResults => 'ไม่พบข้อมูลที่เกี่ยวข้อง';

  @override
  String get searchSearching => 'กำลังค้นหา…';

  @override
  String get tokenTitle => 'สถิติการใช้ Token';

  @override
  String get tokenModelDetails => 'รายละเอียดโมเดล';

  @override
  String get tokenTapToEdit => 'แตะการ์ดเพื่อแก้ไขราคา';

  @override
  String get tokenClearAllTitle => 'ล้างสถิติทั้งหมด';

  @override
  String get tokenClearAllBody =>
      'จะล้างสถิติ token และต้นทุนของทุกผู้ให้บริการ/โมเดล (ราคายังคงอยู่)';

  @override
  String get tokenClear => 'ล้าง';

  @override
  String get tokenClearModelTitle => 'ล้างโมเดลนี้';

  @override
  String tokenClearModelBody(String model) {
    return 'จะล้างสถิติ token และต้นทุนของ \"$model\" (ราคายังคงอยู่)';
  }

  @override
  String tokenEditPricing(String model) {
    return 'แก้ไขราคา · $model';
  }

  @override
  String get tokenBillingMode => 'วิธีคิดเงิน';

  @override
  String get tokenPerToken => 'ต่อ token';

  @override
  String get tokenPerRequest => 'ต่อคำขอ';

  @override
  String get tokenPriceInCny => 'ราคาใช้หน่วยเงินตามที่คุณเลือก';

  @override
  String get tokenInputPrice => 'ราคาอินพุต (ต่อ 1M)';

  @override
  String get tokenCachedInputPrice => 'ราคาอินพุตแคช (ต่อ 1M)';

  @override
  String get tokenOutputPrice => 'ราคาเอาต์พุต (ต่อ 1M)';

  @override
  String get tokenRequestPrice => 'ราคาต่อคำขอ';

  @override
  String get tokenSummary => 'สรุปการใช้งาน';

  @override
  String get tokenTotal => 'Token ทั้งหมด';

  @override
  String get tokenRequests => 'จำนวนคำขอ';

  @override
  String get tokenTotalCost => 'ต้นทุนรวม';

  @override
  String get tokenInput => 'Token อินพุต';

  @override
  String get tokenOutput => 'Token เอาต์พุต';

  @override
  String get tokenCacheHit => 'Token ที่แคชโดน';

  @override
  String get tokenCacheHitRate => 'อัตราแคชโดน';

  @override
  String get tokenDistribution => 'สัดส่วนการใช้โมเดล';

  @override
  String get tokenCellRequests => 'คำขอ';

  @override
  String get tokenCellInput => 'เข้า';

  @override
  String get tokenCellOutput => 'ออก';

  @override
  String get tokenCellCache => 'แคช';

  @override
  String get tokenCellCost => 'ต้นทุน';

  @override
  String get tokenEmptyTitle => 'ยังไม่มีสถิติ token';

  @override
  String get tokenEmptySubtitle =>
      'เริ่มคุยแล้วระบบจะสะสมตามผู้ให้บริการ+โมเดล';

  @override
  String get tokenCompression => 'ประวัติการบีบอัด';

  @override
  String get aboutTitle => 'เกี่ยวกับ';

  @override
  String get aboutTagline => 'สตูดิโอไลฟ์สไตล์ครบวงจร';

  @override
  String get aboutSectionInfo => 'ข้อมูลแอป';

  @override
  String get aboutVersion => 'เวอร์ชัน';

  @override
  String get aboutBuild => 'บิลด์';

  @override
  String get aboutFramework => 'เฟรมเวิร์ก';

  @override
  String get aboutSectionCapabilities => 'ความสามารถ';

  @override
  String get aboutCapChat => 'แชทกับ AI';

  @override
  String get aboutCapImage => 'สร้างภาพ';

  @override
  String get aboutCapVideo => 'สร้างวิดีโอ';

  @override
  String get aboutCapWeb => 'ค้นหาเว็บ';

  @override
  String get aboutCapMemory => 'ระบบความจำ';

  @override
  String get aboutCapNotes => 'จัดการโน้ต';

  @override
  String get aboutSectionLicense => 'โอเพนซอร์ส';

  @override
  String get aboutViewLicenses => 'ดูสัญญาอนุญาตโอเพนซอร์ส';

  @override
  String get ackTitle => 'กิตติกรรมประกาศ';

  @override
  String get ackSapiens =>
      'Sapiens AI คือบริษัทแม่ของ Agnes AI มุ่งพัฒนาโมเดล AI หลายโหมดและโครงสร้างพื้นฐานขั้นสูง เพื่อสนับสนุนแอปอัจฉริยะ แอปสร้างสรรค์ และผลิตภัณฑ์เชิงโต้ตอบรุ่นต่อไป';

  @override
  String get ackSlogan => 'AI ระดับโลกสำหรับทุกคน';

  @override
  String get ackMission =>
      'ผ่าน Agnes AI เราต้องการลดอุปสรรคในการใช้ AI คุณภาพสูง ให้นักพัฒนา ครีเอเตอร์ ทีมสตาร์ทอัป และองค์กรนำ AI ขั้นสูงไปใช้ในผลิตภัณฑ์และธุรกิจได้ง่าย เสถียร และประหยัดขึ้น';

  @override
  String get ackBelief =>
      'เราเชื่อว่า AI ระดับโลกไม่ควรเป็นของสถาบันใหญ่เพียงไม่กี่แห่ง แต่ควรเป็นพื้นฐานที่นักพัฒนาทุกคนใช้ได้ ทุกผลิตภัณฑ์นำไปรวมได้ และผู้ใช้ทุกคนได้ประโยชน์';

  @override
  String get ackAgnesSlogan => 'Agnes AI — AI ระดับโลกสำหรับทุกคน';

  @override
  String get ackMediaCredit =>
      'เครื่องมือสร้างภาพและวิดีโอแบบเลือกใช้ของโปรเจกต์ต้นฉบับใช้โมเดลที่ Agnes AI เปิดให้ใช้ฟรี (MIMI AI รุ่นนี้ไม่ได้เปิดใช้งานส่วนนี้)';

  @override
  String get ackThanks =>
      'ขอบคุณ Sapiens AI ที่เปิดให้ทุกคนเข้าถึง AI ระดับโลก';

  @override
  String get speechTitle => 'บริการเสียง';

  @override
  String get speechSample =>
      'นี่คือข้อความทดสอบการสังเคราะห์เสียง เพื่อฟังตัวอย่างบริการเสียงปัจจุบัน';

  @override
  String get speechSaved => 'บันทึกการตั้งค่าบริการเสียงแล้ว';

  @override
  String get speechSectionVendor => 'ผู้ให้บริการ';

  @override
  String get speechStop => 'หยุดอ่าน';

  @override
  String get speechSaveConfig => 'บันทึกการตั้งค่า';

  @override
  String get speechPreview => 'ลองฟัง';

  @override
  String get speechModel => 'โมเดล';

  @override
  String get speechModelHint => 'gpt-4o-mini-tts ฯลฯ';

  @override
  String get speechVoiceIdHint =>
      'เว้นว่างเพื่อใช้ค่าเริ่มต้นของผู้ให้บริการ (เช่น alloy)';

  @override
  String get speechReadVoice => 'เสียงอ่านออกเสียง';

  @override
  String get speechDefault => 'ค่าเริ่มต้น';

  @override
  String get speechInstallVoices => 'ติดตั้งชุดเสียง';

  @override
  String get speechSystemSettings => 'ตั้งค่าระบบ';

  @override
  String get speechRate => 'ความเร็วเสียง';

  @override
  String get speechPitch => 'ระดับเสียง';

  @override
  String get ttsOpenSettingsFailed =>
      'เปิดการตั้งค่าเสียงของระบบไม่ได้ โปรดไปที่: ตั้งค่าระบบ → เอาต์พุตการอ่านออกเสียง (TTS)';

  @override
  String get ttsCurrent => 'ที่เลือกอยู่';

  @override
  String get ttsDefaultVoice => 'ค่าเริ่มต้น (ตามระบบ)';

  @override
  String get ttsClear => 'ล้าง';

  @override
  String get ttsAvailable => 'เสียงที่ใช้ได้';

  @override
  String get ttsNoVoices =>
      'ไม่พบเสียง TTS โปรดแตะปุ่มด้านล่างเพื่อติดตั้งชุดเสียงในการตั้งค่าระบบ';

  @override
  String get ttsOpenSystem => 'เปิดการตั้งค่าเสียงของระบบ';

  @override
  String get ttsOpenSystemSub => 'ติดตั้ง / เลือกชุดเสียงภาษาอื่นเพิ่มในระบบ';

  @override
  String get ttsGo => 'ไป';

  @override
  String get ttsTip =>
      'เคล็ดลับ: Android ไม่อนุญาตให้แอปดาวน์โหลดข้อมูลเสียง TTS โดยตรง ชุดเสียงจัดการโดยระบบ \"เอาต์พุตการอ่านออกเสียง (TTS)\" (เช่น Google TTS) เลือกเสียงที่ติดตั้งแล้วในหน้านี้ หรือกดปุ่มด้านบนเพื่อไปติดตั้งเพิ่มในระบบ';

  @override
  String get ttsChineseBadge => 'จีน';

  @override
  String get mediaTitle => 'สื่อ';

  @override
  String get mediaEmptyTitle => 'ยังไม่มีรูปภาพและวิดีโอ';

  @override
  String get mediaEmptySubtitle => 'ลองสั่งให้ผู้ช่วยสร้างในแชท';

  @override
  String get mediaDeleteConfirm => 'ต้องการลบไฟล์สื่อนี้หรือไม่?';

  @override
  String get mediaFileMissing => 'ไม่พบไฟล์';

  @override
  String get remindersTitle => 'งานตามเวลา';

  @override
  String get remindersEmptyTitle => 'ไม่มีงานตามเวลา';

  @override
  String get remindersEmptySubtitle => 'ลองสั่งให้ผู้ช่วยตั้งการแจ้งเตือนในแชท';

  @override
  String get reminderDone => 'เสร็จแล้ว';

  @override
  String get reminderExpired => 'หมดเวลา';

  @override
  String get reminderWaiting => 'รออยู่';

  @override
  String get reminderCancel => 'ยกเลิก';

  @override
  String get reminderCancelTitle => 'ยกเลิกการแจ้งเตือน';

  @override
  String reminderCancelConfirm(String title) {
    return 'ต้องการยกเลิก \"$title\" หรือไม่?';
  }

  @override
  String reminderInMinutes(int count) {
    return 'อีก $count นาที';
  }

  @override
  String reminderInHours(int count) {
    return 'อีก $count ชั่วโมง';
  }

  @override
  String get imageCacheTitle => 'แคชรูปภาพ';

  @override
  String get imageCacheClear => 'ล้างแคช';

  @override
  String imageCacheClearConfirm(int count) {
    return 'ต้องการล้างแคชรูปภาพหรือไม่?\nจะลบแคชของรูปภาพ $count รูป';
  }

  @override
  String get imageCacheCleared => 'ล้างแคชแล้ว';

  @override
  String imageCacheCount(int count) {
    return '$count รูป';
  }

  @override
  String get imageCacheAbout => 'เกี่ยวกับแคช';

  @override
  String get imageCacheAboutBody =>
      'แคชรูปภาพช่วยให้โหลดรูปเร็วขึ้น หลังล้างแคชต้องดาวน์โหลดรูปใหม่';

  @override
  String get logTitle => 'ล็อกการทำงาน';

  @override
  String get logExportTooltip => 'ส่งออกเป็น Markdown และแชร์';

  @override
  String get logNothingToExport => 'ไม่มีล็อกให้ส่งออก';

  @override
  String logShareTitle(String app) {
    return 'ล็อกการทำงานของ $app';
  }

  @override
  String get logReportReady => 'สร้างรายงาน Markdown แล้ว โปรดเลือกวิธีส่ง';

  @override
  String get logCopied => 'คัดลอกล็อกแล้ว';

  @override
  String logSize(String size) {
    return 'ขนาดล็อก: $size';
  }

  @override
  String logLines(int count) {
    return '$count บรรทัด';
  }

  @override
  String get logEmpty => 'ไม่มีล็อก';

  @override
  String get skillEmptyTitle => 'ยังไม่มี Skill';

  @override
  String get skillEmptyHint =>
      'บอก AI ในแชทว่า \"ช่วยสร้าง Skill ให้หน่อย\" ได้เลย';

  @override
  String get skillEnabled => 'เปิดใช้งาน';

  @override
  String get skillDescription => 'คำอธิบาย';

  @override
  String get skillTriggers => 'คีย์เวิร์ดที่เรียกใช้';

  @override
  String get notesTitle => 'โน้ต';

  @override
  String get notesEmptyTitle => 'ยังไม่มีโน้ต';

  @override
  String get notesEmptySubtitle =>
      'แตะ + มุมขวาล่างเพื่อสร้าง หรือสั่งให้ผู้ช่วยจดในแชท';

  @override
  String get notesDeleteTitle => 'ลบโน้ต';

  @override
  String notesDeleteConfirm(String title) {
    return 'ต้องการลบ \"$title\" หรือไม่?';
  }

  @override
  String notesExportFailed(String error) {
    return 'ส่งออกไม่สำเร็จ: $error';
  }

  @override
  String notesCreatedAt(String date, String time) {
    return 'สร้างเมื่อ $date $time';
  }

  @override
  String get notesEditTitle => 'แก้ไขโน้ต';

  @override
  String get notesNewTitle => 'สร้างโน้ตใหม่';

  @override
  String get notesTitleHint => 'ชื่อเรื่อง';

  @override
  String get notesBodyHint => 'เริ่มเขียนโน้ต…\n\nรองรับรูปแบบ Markdown';

  @override
  String get notesMarkdownHint => 'รองรับ Markdown';

  @override
  String get notesUntitled => 'ไม่มีชื่อเรื่อง';

  @override
  String get notesSaved => 'บันทึกแล้ว';

  @override
  String notesSaveFailed(String error) {
    return 'บันทึกไม่สำเร็จ: $error';
  }

  @override
  String get notesDiscardTitle => 'ทิ้งการเปลี่ยนแปลงหรือไม่?';

  @override
  String get notesDiscardBody => 'การเปลี่ยนแปลงที่ยังไม่บันทึกจะหายไป';

  @override
  String get notesDiscard => 'ทิ้ง';

  @override
  String timeDaysAgo(int count) {
    return '$count วันที่แล้ว';
  }

  @override
  String get mcpAddTitle => 'เพิ่มเซิร์ฟเวอร์ MCP';

  @override
  String get mcpManualAdd => 'เพิ่มด้วยตนเอง';

  @override
  String get mcpCustomInfo => 'ข้อมูลเซิร์ฟเวอร์แบบกำหนดเอง';

  @override
  String get mcpTesting => 'กำลังทดสอบการเชื่อมต่อ…';

  @override
  String get mcpConnected => 'เชื่อมต่อสำเร็จ';

  @override
  String mcpConnectedTo(String name) {
    return 'เชื่อมต่อกับ $name แล้ว';
  }

  @override
  String mcpToolsFound(int count) {
    return 'พบ $count เครื่องมือ:';
  }

  @override
  String get mcpConnectFailed => 'เชื่อมต่อไม่สำเร็จ';

  @override
  String get mcpDeleteTitle => 'ลบเซิร์ฟเวอร์';

  @override
  String mcpDeleteConfirm(String name) {
    return 'ต้องการลบ \"$name\" หรือไม่?';
  }

  @override
  String get mcpEmptyTitle => 'ยังไม่มีเซิร์ฟเวอร์ MCP';

  @override
  String get mcpEmptyHint => 'แตะ + มุมขวาล่างเพื่อเพิ่มเซิร์ฟเวอร์';

  @override
  String get mcpStatusConnected => 'เชื่อมต่อแล้ว';

  @override
  String get mcpStatusDisconnected => 'ยังไม่เชื่อมต่อ';

  @override
  String get mcpStatusDisabled => 'ปิดใช้งาน';

  @override
  String get mcpTest => 'ทดสอบ';

  @override
  String get mcpFieldName => 'ชื่อ';

  @override
  String get mcpFieldNameHint => 'เช่น GitHub MCP';

  @override
  String get mcpFieldUrl => 'URL เซิร์ฟเวอร์';

  @override
  String get mcpFieldEndpoint => 'เส้นทางคำขอ (ค่าเริ่มต้น /)';

  @override
  String get mcpFieldEndpointHint => '/ หรือ /mcp';

  @override
  String get mcpFieldApiKey => 'API Key (ไม่บังคับ)';

  @override
  String get mcpAdd => 'เพิ่ม';

  @override
  String get mcpEditTitle => 'แก้ไขเซิร์ฟเวอร์ MCP';

  @override
  String get tabOffice => 'ออฟฟิศ';

  @override
  String get tabTeamTasks => 'งานของทีม';

  @override
  String get tabChat => 'แชท';

  @override
  String get onboardingWelcome => 'ยินดีต้อนรับสู่ MIMI AI';

  @override
  String get onboardingSubtitle =>
      'ผู้ช่วยหลายเอเจนต์ส่วนตัวของคุณ คุย ค้นหา จดโน้ต และตั้งเตือนได้';

  @override
  String get onboardingStart => 'เริ่มตั้งค่า';

  @override
  String get onboardingLater => 'ตั้งค่าภายหลัง';

  @override
  String get onboardingBackendTitle => 'ตั้งค่า AI';

  @override
  String get onboardingBackendHint => 'เลือกผู้ให้บริการแล้วใส่ API Key';

  @override
  String get onboardingKeyNotNeeded => '(ไม่ต้องใช้)';

  @override
  String get onboardingFinish => 'เสร็จสิ้น';

  @override
  String get vendorPickTitle => 'เลือกผู้ให้บริการ AI';

  @override
  String get vendorDeleteTitle => 'ลบผู้ให้บริการ';

  @override
  String vendorDeleteConfirm(String name) {
    return 'ต้องการลบ \"$name\" ใช่ไหม';
  }

  @override
  String get vendorAddTitle => 'เพิ่มผู้ให้บริการ API';

  @override
  String get vendorEditTitle => 'แก้ไขผู้ให้บริการ API';

  @override
  String get vendorConfigureAgnes => 'ตั้งค่า Agnes';

  @override
  String get vendorAgnesDesc => 'Agnes เป็นบริการในตัว สร้างรูปและวิดีโอ';

  @override
  String get vendorName => 'ชื่อผู้ให้บริการ';

  @override
  String get vendorNameHint => 'เช่น Gemini, OpenAI';

  @override
  String get vendorBaseUrlOptional => 'Base URL (ไม่บังคับ)';

  @override
  String get vendorBuiltIn => 'ในตัว';

  @override
  String get vendorModelNotSet => 'ยังไม่ได้ตั้งโมเดล';

  @override
  String get vendorProtocol => 'รูปแบบ API';

  @override
  String get vendorFormatOpenAI => 'รูปแบบ OpenAI';

  @override
  String get vendorFormatAnthropic => 'รูปแบบ Anthropic';

  @override
  String get vendorAddButton => 'เพิ่มผู้ให้บริการ';

  @override
  String get commonAdd => 'เพิ่ม';

  @override
  String systemGroupLeft(String name) {
    return '$name ออกจากกลุ่ม';
  }

  @override
  String get chatLinkImageFailed =>
      'โหลดรูปจากลิงก์ไม่สำเร็จ ส่งเป็นข้อความอย่างเดียวแทน';

  @override
  String get systemNoNetwork => 'ไม่มีอินเทอร์เน็ต ตรวจสอบแล้วลองใหม่';

  @override
  String get systemConfigureBackendFirst => 'ตั้งค่า AI ในเมนูตั้งค่าก่อน';

  @override
  String systemAgentNoBackend(String name) {
    return '$name ยังไม่มี AI ที่ใช้ได้';
  }

  @override
  String stepToolDetail(String name) {
    return 'เครื่องมือ: $name';
  }

  @override
  String get stepSucceeded => 'สำเร็จ';

  @override
  String get stepTaskDone => 'เสร็จงาน';

  @override
  String get chatStopped => 'หยุดแล้ว';

  @override
  String get stepWaitingInput => 'รอข้อมูลจากคุณ';

  @override
  String get stepWaitingVerify => 'รอการตรวจสอบ';

  @override
  String get chatThinkingTooLong =>
      'โมเดลคิดนานเกินไปจึงตัดการเชื่อมต่อ โปรดลองใหม่';

  @override
  String get chatNoResponse => '(ไม่มีการตอบกลับ)';

  @override
  String get mediaPreparing => 'กำลังเตรียม…';

  @override
  String get mediaTaskDone => 'เสร็จแล้ว';

  @override
  String get mediaTaskFailed => 'ไม่สำเร็จ';

  @override
  String get errNetwork =>
      'การเชื่อมต่อเครือข่ายไม่เสถียร โปรดตรวจสอบแล้วลองใหม่';

  @override
  String get errTimeout => 'คำขอหมดเวลา โปรดลองอีกครั้งในอีกสักครู่';

  @override
  String get errAuth => 'การยืนยันตัวตนของ backend ล้มเหลว โปรดตรวจสอบ API Key';

  @override
  String get errRateLimitShort => 'ส่งคำขอถี่เกินไป โปรดรอสักครู่แล้วลองใหม่';

  @override
  String get errQuota => 'โควตาบัญชีไม่พอ โปรดตรวจสอบแพ็กเกจ';

  @override
  String get errContextLength =>
      'เนื้อหาเกินความยาวที่โมเดลรองรับ ลองแบ่งส่งเป็นส่วน ๆ';

  @override
  String get errGeneric => 'เกิดปัญหาเล็กน้อย โปรดลองใหม่ภายหลัง';

  @override
  String get errPageTitle => 'หน้านี้เกิดข้อผิดพลาด';

  @override
  String get errPageBody =>
      'โปรดรีสตาร์ทแอปหรือย้อนกลับแล้วลองใหม่ ข้อผิดพลาดทั้งหมดถูกบันทึกไว้ และส่งออกล็อกได้';

  @override
  String get errExportShareLog => 'ส่งออกและแชร์ล็อกการทำงาน';

  @override
  String get errApiKeyInvalid => 'API Key ไม่ถูกต้องหรือหมดอายุ (401)';

  @override
  String get errForbidden => 'ไม่มีสิทธิ์เข้าถึงหรือถูกปฏิเสธ (403)';

  @override
  String get errNotFound =>
      'ไม่พบ API URL หรือโมเดล (404) โปรดตรวจสอบ URL และชื่อโมเดล';

  @override
  String errServerDown(int code) {
    return 'เซิร์ฟเวอร์ไม่พร้อมใช้งานชั่วคราว ($code)';
  }

  @override
  String get errNetTimeout =>
      'เครือข่ายหมดเวลา โปรดตรวจสอบเครือข่ายหรือ Base URL';

  @override
  String get errCannotConnect =>
      'เชื่อมต่อเซิร์ฟเวอร์ไม่ได้ โปรดตรวจสอบเครือข่ายหรือ API URL';

  @override
  String get errUnknown => 'ข้อผิดพลาดที่ไม่ทราบสาเหตุ';

  @override
  String errRequestFailedCheckNet(String code) {
    return 'คำขอล้มเหลว$code โปรดตรวจสอบการเชื่อมต่อเครือข่าย';
  }

  @override
  String errRequestFailedCode(String code) {
    return 'คำขอล้มเหลว ($code)';
  }

  @override
  String errRequestException(String error) {
    return 'คำขอผิดพลาด: $error';
  }

  @override
  String errUnknownWithDetail(String error) {
    return 'ข้อผิดพลาดที่ไม่ทราบสาเหตุ: $error';
  }

  @override
  String get errTruncated =>
      'คำตอบถูกตัดเพราะเกินความยาวที่กำหนด โปรดทำคำถามให้สั้นลงหรือถามเป็นหลายครั้ง';

  @override
  String get errModelListAnthropic => 'Anthropic ไม่รองรับการดึงรายชื่อโมเดล';

  @override
  String get errModelListUnsupported =>
      'ผู้ให้บริการนี้ไม่รองรับการดึงรายชื่อโมเดล';

  @override
  String errModelListFailed(String error) {
    return 'ดึงรายชื่อโมเดลไม่สำเร็จ: $error';
  }

  @override
  String toolBatchRunning(int count) {
    return 'กำลังเรียกใช้ $count เครื่องมือ';
  }

  @override
  String toolBatchProgress(int done, int count) {
    return 'เสร็จแล้ว $done/$count';
  }

  @override
  String exportChatTitle(String app) {
    return '=== บันทึกการสนทนา $app ===';
  }

  @override
  String exportSession(String title) {
    return 'เซสชัน: $title';
  }

  @override
  String exportTime(String time) {
    return 'เวลา: $time';
  }

  @override
  String get exportRoleUser => 'ผู้ใช้';

  @override
  String exportNotesTitle(String app) {
    return '=== ส่งออกโน้ตจาก $app ===';
  }

  @override
  String exportExportedAt(String time) {
    return 'ส่งออกเมื่อ: $time';
  }

  @override
  String exportNotesCount(int count) {
    return 'ทั้งหมด $count โน้ต';
  }

  @override
  String exportCreated(String time) {
    return 'สร้าง: $time';
  }

  @override
  String exportUpdated(String time) {
    return 'แก้ไข: $time';
  }

  @override
  String exportShareTitle(String app) {
    return 'ส่งออกจาก $app';
  }

  @override
  String foregroundRunning(String app) {
    return '$app กำลังทำงานอยู่';
  }

  @override
  String get foregroundMessage => 'รักษาการเชื่อมต่อเครือข่ายและการแจ้งเตือน';

  @override
  String noteExportCreatedOn(String date) {
    return 'สร้างเมื่อ $date';
  }

  @override
  String get noteExportFilePrefix => 'โน้ต';

  @override
  String updateServerReturned(int code) {
    return 'เซิร์ฟเวอร์ตอบกลับ $code';
  }

  @override
  String get updateBadFormat => 'รูปแบบข้อมูลอัปเดตไม่ถูกต้อง';

  @override
  String updateNetworkError(String error) {
    return 'เครือข่ายผิดพลาด: $error';
  }

  @override
  String get ttsNoChineseWarning =>
      'ยังไม่ได้ติดตั้งชุดเสียงภาษาจีน อาจอ่านข้อความภาษาจีนไม่ถูกต้อง โปรดติดตั้งที่ ตั้งค่าระบบ → เอาต์พุตการอ่านออกเสียง (เช่น Google TTS)';

  @override
  String get quickStartTitle => 'เริ่มงานด่วน';

  @override
  String get quickStartSubtitle =>
      'แตะการ์ดเพื่อเติมข้อความตัวอย่างลงช่องพิมพ์ แก้ไขได้ แล้วกดส่งเอง';

  @override
  String get quickStartTripTitle => 'โปสเตอร์ทริปเที่ยว';

  @override
  String get quickStartTripDesc => 'วางแผนทริปสั้นๆ พร้อมออกแบบโปสเตอร์';

  @override
  String get quickStartTripPrompt =>
      'ช่วยวางแผนทริปเชียงใหม่ 3 วัน 2 คืน สำหรับ 2 คน งบตัวอย่าง 8,000 บาท สไตล์สบายๆ และทำโปสเตอร์ทริปให้ด้วย';

  @override
  String get quickStartFortuneTitle => 'การ์ดดวงรายวัน';

  @override
  String get quickStartFortuneDesc => 'สนุกๆ เพื่อความบันเทิง การ์ดดวงประจำวัน';

  @override
  String get quickStartFortunePrompt =>
      'ช่วยทำการ์ดดวงรายวันสนุกๆ สำหรับคนเกิดวันจันทร์ (เพื่อความบันเทิงเท่านั้น) มีสีมงคลและคำคมสั้นๆ';

  @override
  String get quickStartTcasTitle => 'พอร์ต TCAS';

  @override
  String get quickStartTcasDesc =>
      'ร่างโครงพอร์ตโฟลิโอสำหรับสมัครเข้ามหาวิทยาลัย';

  @override
  String get quickStartTcasPrompt =>
      'ช่วยร่างโครงพอร์ตโฟลิโอสำหรับสมัคร TCAS นักเรียนตัวอย่าง: มะลิ ม.6 สนใจสายออกแบบ มีผลงานโปสเตอร์ตัวอย่าง 3 ชิ้น และบอกด้วยว่าควรตรวจข้อมูลจากแหล่งทางการตรงไหน';

  @override
  String get quickStartClipTitle => 'คลิปสรุปทริป';

  @override
  String get quickStartClipDesc => 'สตอรี่บอร์ดสั้นๆ สำหรับคลิปสรุปทริป';

  @override
  String get quickStartClipPrompt =>
      'ช่วยเขียนสตอรี่บอร์ดคลิปสรุปทริปเชียงใหม่ตัวอย่างความยาว 30 วินาที 5 ฉาก พร้อมข้อความบนจอ';

  @override
  String get aboutSectionCredits => 'เครดิต';

  @override
  String get aboutCreditsDweis =>
      'MIMI AI ต่อยอดจากโครงการ DWeis ซึ่งใช้ใบอนุญาต MIT ลิขสิทธิ์ (c) 2026 3d-jq';

  @override
  String get aboutCreditsTerminal =>
      'โมดูลเทอร์มินัลแซนด์บ็อกซ์ (operit_terminal) ดัดแปลงจาก Operit ภายใต้ LGPL-3.0 และรวม busybox (GPL-2.0), proot (GPL-2.0 ขึ้นไป) และ bash (GPL-3.0 ขึ้นไป) ซอร์สโค้ด: https://github.com/3d-jq/personal-agent-app (โฟลเดอร์ android/operit_terminal)';

  @override
  String get aboutCreditsLibraries =>
      'ไลบรารีโอเพนซอร์สที่ใช้ในแอปแสดงอยู่ใน \"ดูใบอนุญาตโอเพนซอร์ส\"';

  @override
  String get agentsTitle => 'เอเจนต์';

  @override
  String get navChats => 'แชท';

  @override
  String toolDeepSearchStart(String query) {
    return 'เริ่มค้นหาเชิงลึก: $query';
  }

  @override
  String toolDeepSearchRound(int round, String query) {
    return 'รอบที่ $round · กำลังค้นหา \"$query\"';
  }

  @override
  String get toolDeepSearchSynthesizing => 'กำลังเรียบเรียงคำตอบ…';

  @override
  String get toolDeepSearchDone => 'ค้นหาเชิงลึกเสร็จแล้ว';
}
