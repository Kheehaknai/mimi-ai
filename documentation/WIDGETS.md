# Widget และแนวคิด Flutter ที่ใช้จริงในโค้ด MIMI AI

เอกสารนี้ยกมาจากการตรวจของเลน E (`research/17-flutter-widgets-inventory.md`, 2026-12-20) ซึ่งอ่านซอร์ส `lib/` (274 ไฟล์ `.dart`) อย่างเดียวและนับไฟล์ด้วย `grep` ผู้เขียนฉบับนี้ไม่ได้นับซ้ำ ตัวเลขเป็นระดับไฟล์ ไม่ใช่จำนวนครั้งที่เรียก และอาจคลาดเคลื่อนเล็กน้อยกับโค้ดล่าสุด "ใช้จริง" หมายถึงพบการเรียกใช้ในโค้ด ไม่ได้แปลว่ารันผ่านทุกเส้นทาง ตำแหน่งบรรทัดอาจเลื่อนหลังแก้ไฟล์

## 1) Widget พื้นฐาน (Material และ Layout)

| รายการ | ใช้จริง | ตัวอย่าง (ไฟล์:บรรทัด) | ที่มา |
|---|---|---|---|
| `Scaffold` | 31 ไฟล์ | `lib/screens/main_shell.dart:68` | MIMI เพิ่ม (โครงหน้าหลัก 3 แท็บ) |
| `AppBar` | 5 ไฟล์ | `lib/office/office_screen.dart`, `lib/office/task_monitor/task_monitor_screen.dart` | MIMI เพิ่ม |
| `ListView.builder` | 27 ไฟล์ | `lib/screens/agent_chat_screen.dart:364` | DWeis ต้นฉบับ |
| `GridView.builder` | 1 ไฟล์ | `lib/widgets/media_page.dart:59` | DWeis ต้นฉบับ |
| `TabBar` / `TabBarView` | 1 ไฟล์ | `lib/widgets/skill_mcp_page.dart:45`, `:56` | DWeis ต้นฉบับ |
| `Drawer` (ลิ้นชักข้าง) | 1 ไฟล์ | `lib/widgets/agent_side_drawer.dart` | DWeis ต้นฉบับ |
| `Dismissible` (ปัดลบ) | 4 ไฟล์ | `lib/widgets/notes_page.dart:101` | DWeis ต้นฉบับ |
| `RefreshIndicator` (ดึงเพื่อรีเฟรช) | 1 ไฟล์ | `lib/screens/message_list_page.dart:121` | DWeis ต้นฉบับ |
| `SingleChildScrollView` | 15 ไฟล์ | `lib/screens/agent_contact_page.dart` | DWeis ต้นฉบับ |
| `TextField` | 15 ไฟล์ | `lib/screens/agent_edit_page.dart`, `lib/widgets/agent_group/group_chat_input_bar.dart` | DWeis ต้นฉบับ |
| `Stack` / `Positioned` | 12 / 11 ไฟล์ | `lib/office/office_screen.dart`, `lib/widgets/agent_bottom_nav.dart` | ปนกัน (ออฟฟิศเป็น MIMI) |
| `SafeArea` | 10 ไฟล์ | `lib/screens/main_shell.dart` | MIMI เพิ่ม |
| `LayoutBuilder` | 3 ไฟล์ | `lib/office/office_screen.dart`, `lib/widgets/context_usage_bar.dart` | ปนกัน |
| `MediaQuery` | 23 ไฟล์ | `lib/screens/agent_chat_screen.dart` | DWeis ต้นฉบับ |
| `showModalBottomSheet` | 14 ไฟล์ | `lib/widgets/agent_group/group_mention_sheet.dart` | DWeis ต้นฉบับ |
| `showDialog` | 13 ไฟล์ | `lib/widgets/agent_side_drawer.dart` | DWeis ต้นฉบับ |
| `Hero` (แอนิเมชันระหว่างหน้า) | 2 ไฟล์ | `lib/widgets/chat_bubble.dart:282` | DWeis ต้นฉบับ |
| `InteractiveViewer` (ลาก/ดูรูป) | 3 ไฟล์ | `lib/widgets/media_page.dart` | DWeis ต้นฉบับ; MIMI ปิดการบีบซูมแล้ว |
| `Image.asset` | 2 ไฟล์ | `lib/widgets/onboarding_page.dart`, `lib/widgets/about_page.dart` | MIMI เพิ่ม (โลโก้) |
| `CachedNetworkImage` / `Image.network` | 1 / 1 ไฟล์ | `lib/widgets/inline_content.dart:195` | DWeis ต้นฉบับ |
| `ScaffoldMessenger` | 0 การเรียกใช้ (พบเฉพาะในคอมเมนต์ของ `lib/widgets/app_toast.dart:8`) | ใช้ `AppToast` แทน (`lib/widgets/app_toast.dart`) | MIMI เพิ่ม `AppToast` |
| `IndexedStack` (เก็บสถานะแต่ละแท็บ) | 1 ไฟล์ | `lib/screens/main_shell.dart:73` | MIMI เพิ่ม |

**ไม่พบการใช้ (ตรวจแล้ว):**
- `NavigationBar` / `BottomNavigationBar` — ไม่พบ แถบล่างเป็น `AgentBottomNav` ที่เขียนเอง (`lib/widgets/agent_bottom_nav.dart`)
- `PageView` — ไม่พบ
- `CustomPaint` / `CustomPainter` — ไม่พบ การวาดในออฟฟิศใช้ Flame
- `SnackBar` — ไม่พบ ใช้ `AppToast` แทน
- `Form` / `TextFormField` — ไม่พบ
- `MaterialPageRoute` — ไม่พบ การเปลี่ยนหน้าใช้ `IosSlideRoute` ผ่าน `AppRouter`

## 2) การจัดการสถานะ (State)

| รายการ | ใช้จริง | ตัวอย่าง | ที่มา |
|---|---|---|---|
| `StatefulWidget` + `setState` | 47 / 35 ไฟล์ | `lib/screens/agent_chat_screen.dart` | DWeis ต้นฉบับ |
| `StatelessWidget` | 39 ไฟล์ | `lib/office/task_monitor/task_monitor_screen.dart` | ปนกัน |
| `ChangeNotifier` | 17 ไฟล์ | `lib/controllers/chat_controller.dart:33` (`ChatController extends ChangeNotifier`) | DWeis ต้นฉบับ |
| `ChangeNotifier` (ศูนย์กลางสถานะ agent) | 1 คลาส | `lib/services/agent_activity_hub.dart:109` | MIMI เพิ่ม (ใช้แสดง Task Monitor) |
| `ChangeNotifier` (ภาษา) | 1 คลาส | `lib/l10n/locale_controller.dart:12` | MIMI เพิ่ม |
| `ValueNotifier` | 2 ไฟล์ | `lib/services/ai_service_base.dart:140` (นับจำนวนคำขอ) | DWeis ต้นฉบับ |
| `ValueListenableBuilder` | 2 ไฟล์ | `lib/widgets/rate_limit_banner.dart:27` | MIMI เพิ่ม (แถบรอโควตา) |
| `ListenableBuilder` | 13 ไฟล์ | `lib/office/office_screen.dart:60` | MIMI เพิ่ม (ออฟฟิศ) |
| `get_it` (ตัวหา service แบบ service locator) | 1 ไฟล์ | `lib/core/service_locator.dart:28` (ลงทะเบียน `registerSingleton` ที่บรรทัด 39–42) | DWeis ต้นฉบับ |
| `WidgetsBindingObserver` (ดูวงจรของแอป) | 3 ไฟล์ | `lib/screens/chat_screen.dart` | DWeis ต้นฉบับ |
| `Timer` | 7 ไฟล์ | `lib/controllers/chat_controller.dart` | DWeis ต้นฉบับ |
| `async` / `await` | 119 ไฟล์ | `lib/controllers/chat_controller.dart` | DWeis ต้นฉบับ |
| `Completer` | 7 ไฟล์ | `lib/services/async_lock.dart` | DWeis ต้นฉบับ |

**ไม่พบการใช้:** Provider, Riverpod, Bloc (ไม่มีใน pubspec และไม่มีการ import), `StreamBuilder`, `TweenAnimationBuilder`

## 3) ข้อมูลและการจัดเก็บ

| รายการ | ใช้จริง | ตัวอย่าง | ที่มา |
|---|---|---|---|
| `sqflite` (SQLite) | 3 ไฟล์ | `lib/services/storage/app_database.dart:44` (`openDatabase`) | DWeis ต้นฉบับ (ย้ายจาก JSON เป็น SQLite ใน v1.4.0) |
| การย้ายข้อมูล (migration) | 1 ไฟล์ | `lib/services/storage/db_migration.dart` | DWeis ต้นฉบับ |
| `path_provider` (โฟลเดอร์ของแอป) | 24 ไฟล์ | `lib/services/export_service.dart` | DWeis ต้นฉบับ |
| `flutter_secure_storage` (เก็บคีย์แบบเข้ารหัส) | 4 ไฟล์ | `lib/services/secure_storage.dart:12` | DWeis ต้นฉบับ |
| `uuid` (รหัสข้อความ/agent) | 11 ไฟล์ | `lib/models/chat_message.dart` | DWeis ต้นฉบับ |
| `flutter_dotenv` (โหลดไฟล์ `.env`) | 1 ไฟล์ | `lib/main.dart:59` | DWeis ต้นฉบับ (ดูคำเตือนใน 18) |
| โมเดลข้อความ | — | `lib/models/chat_message.dart` | DWeis ต้นฉบับ |

**ไม่ได้ใช้ (ยังอยู่ใน pubspec):** `google_fonts`, `timezone`, `cupertino_icons` ตรวจแล้วไม่มีการ import ใน `lib/` หรือ `test/` ยังไม่ได้ตัดออก (ตัดหรือไม่ให้เจ้าของตัดสิน)

## 4) เครือข่ายและ AI

| รายการ | ใช้จริง | ตัวอย่าง | ที่มา |
|---|---|---|---|
| `dio` (HTTP client) | 11 ไฟล์ | `lib/services/ai_service_base.dart:126` (`sharedDio`) | DWeis ต้นฉบับ |
| `Stream` / `StreamController` (รับข้อความทีละส่วน) | 7 / 12 ไฟล์ | `lib/services/ai_service.dart:229` | DWeis ต้นฉบับ |
| `RequestPacer` (เว้นจังหวะคำขอ 12 ครั้งต่อนาที ต่อผู้ให้บริการ) | 1 คลาส | `lib/services/request_pacer.dart:5–7` | MIMI เพิ่ม (commit `690236e`, 2026-12-20) — **ตรวจจากโค้ดเท่านั้น** |
| `connectivity_plus` (ตรวจอินเทอร์เน็ต) | 1 ไฟล์ | `lib/services/connectivity_service.dart` | DWeis ต้นฉบับ |
| `url_launcher` (เปิดลิงก์ภายนอก) | 1 ไฟล์ | `lib/widgets/inline_content.dart:9` | DWeis ต้นฉบับ |
| `html` (แยกข้อความจากหน้าเว็บ) | 1 ไฟล์ | `lib/tools/web_fetch_tool.dart` | DWeis ต้นฉบับ |
| `http` | — | — | ไม่พบการใช้ (ใช้ `dio` แทน) |

## 5) แอนิเมชันและเกม

| รายการ | ใช้จริง | ตัวอย่าง | ที่มา |
|---|---|---|---|
| `AnimationController` | 10 ไฟล์ | `lib/core/app_animations.dart:103`, `:108` | DWeis ต้นฉบับ |
| `Tween` | 7 ไฟล์ | `lib/widgets/agent_bottom_nav.dart` | DWeis ต้นฉบับ |
| `AnimatedBuilder` | 6 ไฟล์ | `lib/widgets/chat_skeleton.dart` | DWeis ต้นฉบับ |
| `AnimatedContainer` | 3 ไฟล์ | `lib/widgets/chat_input_bar.dart` | DWeis ต้นฉบับ |
| `FadeTransition` | 1 ไฟล์ | `lib/widgets/app_toast.dart:117` | DWeis ต้นฉบับ |
| **Flame (เอนจินเกม)** | 2 ไฟล์ | `lib/office/office_game.dart:29` (`class OfficeGame extends FlameGame`) และ `lib/office/office_screen.dart:296` (`GameWidget`) | MIMI เพิ่ม (commit `cb6259e`) |

**หมายเหตุ Flame:** Flame ใช้จริงสำหรับฉากออฟฟิศพิกเซล ตัวละครเดินหลังมีงานมีหลักฐานจากภาพหน้าจอและรายงานของเลน D (ตรวจจากภาพ ไม่ได้รันซ้ำบนเครื่องในรอบนี้)

## 6) ภาษาและธีม (l10n)

| รายการ | ใช้จริง | ตัวอย่าง | ที่มา |
|---|---|---|---|
| `AppLocalizations` (สร้างจากไฟล์ ARB) | 27 ไฟล์ | `lib/l10n/app_localizations.dart`, `lib/app.dart` | MIMI เพิ่ม (ไฟล์ ARB ที่ `lib/l10n/app_th.arb` และ `app_en.arb`) |
| ไฟล์ ARB (ไทย/อังกฤษ) | 2 ไฟล์ | `lib/l10n/app_th.arb`, `lib/l10n/app_en.arb` | MIMI เพิ่ม (ตรวจ 2026-12-20: 618 คีย์เท่ากันทั้งสองภาษา) |
| `ThemeData` และ `ColorScheme` | 2 ไฟล์ | `lib/app.dart:35`, `:38` (`buildAppTheme`) | DWeis ต้นฉบับ |
| การปิด glow/bounce และจำกัดขนาดตัวอักษร | 2 ไฟล์ | `lib/core/app_scroll_behavior.dart:4`, `:17` (`ClampingScrollPhysics`) | MIMI เพิ่ม (commit `ba7ca8d`, 2026-12-20) — **ตรวจจากโค้ดเท่านั้น** |
| `AppRouter` และ `IosSlideRoute` (การเปลี่ยนหน้า) | 1 ไฟล์ | `lib/core/app_router.dart:36`, `:41` | DWeis ต้นฉบับ (รวมศูนย์ใน commit `e64030f`) |

## 7) สรุปสำหรับใส่ในรายงาน

- **Widget ที่แพร่หลายที่สุด:** `Scaffold`, `ListView.builder`, `TextField`, `SingleChildScrollView`
- **การจัดการสถานะหลัก:** `StatefulWidget` + `setState`, `ChangeNotifier` (กับ `ListenableBuilder`) ไม่ได้ใช้ Provider/Riverpod/Bloc
- **Widget ที่เขียนเองและเป็นจุดเด่น:** แถบล่าง `AgentBottomNav`, แถบ `AppToast`, ออฟฟิศ Flame (`OfficeGame`), Task Monitor
- **งานที่เพิ่มใน MIMI (ตามประวัติ git):** ชื่อและแนวคิด agent 10 ตัว (`studio_roster.dart`), ออฟฟิศ Flame, Task Monitor, ภาษาไทยและอังกฤษผ่าน ARB, การเว้นจังหวะคำขอ, การปิด glow และการจำกัดขนาดตัวอักษร
- **ข้อควรระวัง:** รายการ "ตรวจจากโค้ดเท่านั้น" ยังไม่ได้รันผ่านบนเครื่อง ห้ามเขียนในรายงานว่าใช้งานได้จนกว่าจะทดสอบ

## 8) แหล่งที่มาของการตรวจ (ใช้ในบรรณานุกรม)
- `source/pubspec.yaml` (รายการแพ็กเกจ, เวอร์ชัน 1.9.0+58, Dart SDK ^3.11.5) — อ่านในเครื่อง เข้าถึง 2026-12-20
- ประวัติ commit ของ `source` (อ่านอย่างเดียว) — อ้างด้วยรหัส commit ที่ระบุข้างต้น
- `research/10-licenses.md` — ที่มาของใบอนุญาตแพ็กเกจ
