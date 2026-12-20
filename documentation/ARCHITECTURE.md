# สถาปัตยกรรมของ MIMI AI

เอกสารนี้อธิบายโครงสร้างของแอปตามโค้ดใน branch `mimi` (ตรวจจากซอร์ส ไม่ได้รันใหม่เพื่อเขียนเอกสารนี้) แยกชัดว่าส่วนใดมาจากโครงการ DWeis (MIT) และส่วนใดเพิ่มใน MIMI AI ส่วนที่ยังไม่ได้ทดสอบจริงระบุไว้ท้ายแต่ละหัวข้อ และรวมไว้ใน [KNOWN_LIMITATIONS.md](KNOWN_LIMITATIONS.md)

## 1. ภาพรวม
แอป Flutter (Dart SDK `^3.11.5`) สำหรับ Android แบ่งชั้นดังนี้

```
หน้าจอ/วิดเจ็ต (lib/screens, lib/widgets, lib/office)
        │  ฟังสถานะผ่าน ChangeNotifier / ValueNotifier
ตัวควบคุม (lib/controllers, lib/widgets/agent_group/group_chat_controller.dart)
        │  เรียกผ่าน get_it (lib/core/service_locator.dart)
บริการ (lib/services): AIService → OpenAiProtocol / AnthropicProtocol → AiHttpClient (dio)
        │                 ↘ RequestPacer (ตัวคุมความเร็ว)       ↘ ToolRegistry (lib/tools)
ที่เก็บข้อมูล (lib/services/storage): sqflite + CachedRepository, flutter_secure_storage
```

| ชั้น | เทคโนโลยี | ที่มา |
|---|---|---|
| ลงทะเบียน service | `get_it` (`lib/core/service_locator.dart`) | DWeis |
| จัดการสถานะ | `StatefulWidget`+`setState`, `ChangeNotifier`, `ValueNotifier` (ไม่ใช้ Provider/Riverpod/Bloc) | DWeis |
| เครือข่าย | `dio` (`AiHttpClient.sharedDio`) สตรีม SSE | DWeis |
| เก็บข้อมูล | SQLite ผ่าน `sqflite` (`app_database.dart`) | DWeis |
| เก็บคีย์ | `flutter_secure_storage` | DWeis |
| ภาษา | ARB + `flutter_localizations` (`lib/l10n/app_th.arb`, `app_en.arb`) | MIMI AI เติมให้ครบไทย/อังกฤษ |
| ฉากออฟฟิศ | `flame` (`lib/office/`) | MIMI AI |

## 2. การเริ่มแอป
`lib/main.dart` ทำตามลำดับ: ตั้งตัวจัดการข้อผิดพลาด → เปิดบันทึก log → `configureDependencies()` (ลงทะเบียน service) → เปิดฐานข้อมูลและย้ายข้อมูลเก่า (ถ้ามี) → โหลดการตั้งค่า TTS และสถิติ token → `dotenv.load()` และ `AppConfig.init()` → `runApp` ลำดับนี้ให้ที่เก็บข้อมูลพร้อมก่อนหน้าจอแรก

## 3. หน้าจอหลัก
`MainShell` (`lib/screens/main_shell.dart`) ใช้ `IndexedStack` เก็บสถานะ 3 แท็บ: ออฟฟิศ, งานของทีม, แชท (`enum MainTab`) แท็บเริ่มต้นคือออฟฟิศ (ค่าคงที่ `kDefaultMainTab` ตามที่เจ้าของตัดสิน) แถบล่างเป็นวิดเจ็ตที่เขียนเอง ไม่ใช่ `NavigationBar` ของ Material ธีมมัทฉะ/กาแฟสร้างจาก `buildAppTheme` (`lib/app.dart`) และ `AgentColors` (`lib/core/agent_colors.dart`)

## 4. ชั้นเรียก AI (ส่วนใหญ่ DWeis แก้เพิ่มใน MIMI AI)
- `AIService.sendMessageStream` วนรอบ: เรียกโมเดลแบบไม่สตรีมเมื่อมีเครื่องมือ → ถ้าโมเดลขอเรียกเครื่องมือ รันผ่าน `executeAllTools` แล้วส่งผลกลับ → จบเมื่อได้ข้อความ (เพดาน 20 รอบ) ดู `lib/services/ai_service.dart`
- Gemini ใช้ปลายทาง OpenAI-compatible (`OpenAiProtocol`) MIMI AI แก้: ไม่ส่ง `chat_template_kwargs` ให้ Google, ส่ง thought signature (`extra_content`) กลับ, ล้างอักขระผิดปกติออกจากคีย์ (`cleanApiKey`)
- `AiHttpClient.retryPost`: ลองใหม่เมื่อเครือข่ายขัดข้อง และจัดการ HTTP 429 แยก (อ่านเวลารอจากเซิร์ฟเวอร์ แยกโควตารายวันที่ไม่ลองซ้ำ)
- `RequestPacer` (**เพิ่มใน MIMI AI**): หน้าต่างเลื่อน 12 คำขอ/นาที/โฮสต์ ให้คิวและแสดงแถบรอ เซิร์ฟเวอร์ในเครื่อง (Ollama) ไม่ถูกคุม ข้อจำกัด: นับตามโฮสต์ ไม่แยกตามโมเดล

## 5. ทีม agent (เพิ่มใน MIMI AI บนระบบ agent/แชทกลุ่มของ DWeis)
- `lib/core/studio_roster.dart`: agent 10 ตัว 5 แผนก (`StudioGroup`) ชื่อไทยต้องตรงกับที่ `delegate_task` จับคู่ ทุกตัวอักษร
- `lib/services/agent_storage.dart`: seed agent ครั้งแรกจาก roster และ persona `assets/agents/<key>.md` ให้เฉพาะเครื่องมืออ่านอย่างเดียว ไม่ให้ `generate_image`/`generate_video`; `vendorId`/`model` ว่าง = ใช้โมเดลที่เลือกในแอป
- `lib/services/agent_prompt_history.dart`: ลายนิ้วมือ (fingerprint) ของ persona ที่เคยแจกจ่าย เมื่ออัปเดตแอป persona ที่ผู้ใช้ไม่เคยแก้จะถูกแทนด้วยฉบับใหม่ ฉบับที่ผู้ใช้แก้แล้วไม่ถูกแตะ ต้องเพิ่มค่าใหม่ทุกครั้งที่แก้ไฟล์ persona (เทสต์ `every current persona is fingerprinted` จะบอกค่า)
- `lib/services/agent_group_storage.dart`: สร้างกลุ่ม "MIMI Studio" เมื่อยังไม่มีกลุ่ม
- `lib/services/agent_runner.dart`: รัน agent หนึ่งตัวในบริบทแยก agent ที่ไม่ใช่ผู้ประสานงานได้เฉพาะเครื่องมือ `readOnly` และไม่มี `ask_user`; เสนอเฉพาะเครื่องมือที่ตั้งค่าแล้ว (`isConfigured`)

## 6. การส่งงานและประตู QA (เพิ่มใน MIMI AI)
`GroupChatController` (`lib/widgets/agent_group/group_chat_controller.dart`):
1. ผู้ประสานงานเป็นคนแรกเสมอ เรียกเครื่องมือ `delegate_task(ชื่อ, brief)`
2. `_delegateOnce` ส่งงานให้ผู้เชี่ยวชาญทีละคนผ่าน `SerialLock` (ไม่ขนาน) เพดาน 12 ครั้งต่อข้อความ (`_maxDelegates`)
3. ชิ้นงานถูกเก็บใน `QaFlow.recordWork`; เมื่อส่งให้หัวหน้า QA `reviewBrief` แนบชิ้นงานจริง และสั่งให้ตรวจเทียบเงื่อนไขของผู้ใช้
4. `QaFlow.parseVerdict` อ่านป้าย "ผลตรวจ: ผ่าน/ไม่ผ่าน" ไม่เดาถ้าไม่มีป้าย; ไม่ผ่านจะส่งกลับเฉพาะแผนกที่ระบุ สูงสุด `maxRework = 2` รอบ รอบแรกแอปส่งกลับเอง (`takeAutoRework`) พร้อมงานเดิมและผลตรวจ แล้วให้ QA ตรวจรอบสอง
5. ข้อความ `[System]` ต่อท้ายผลตรวจบอกผู้ประสานงานว่าห้ามบอกผู้ใช้ว่าผ่านเมื่อ QA ไม่มีผลชัดเจนหรือยังไม่ได้ตรวจ

ทดสอบจริงกับ Gemini ครั้งเดียว (checkpoint 1) ในรุ่นก่อนเพิ่มการส่งกลับอัตโนมัติ ส่วนที่เหลือผ่านเทสต์จำลอง (`test/widgets/agent_group/qa_flow_test.dart`, `test/controllers/group_chat_qa_flow_test.dart`)

## 7. ออฟฟิศและงานของทีม (เพิ่มใน MIMI AI)
`lib/office/`: ฉาก Flame (`office_game.dart`) พื้นหลังและตัวละคร 10 ตัวเป็นภาพที่เจ้าของสร้างด้วย ChatGPT (`assets/office/CREDITS.md`) ที่นั่งและทางเดินอยู่ใน `office_layout.dart` ท่าทาง 6 สถานะ (`AgentStatus`) ขยับด้วยโค้ด ไม่ใช้สไปรต์เพิ่ม `AgentActivityHub` (`lib/services/agent_activity_hub.dart`) เก็บงานและสถานะให้หน้าออฟฟิศและ Task Monitor ใช้ร่วมกัน ตรวจด้วย golden test และภาพบางส่วนบน emulator

## 8. วิดีโอ (นอกแอป)
`video/` และ `assets/video/templates/`: agent นักตัดต่อสร้างเฉพาะ JSON ตามเทมเพลต ผู้ใช้เรนเดอร์บนพีซีด้วย `video\render.ps1` (HyperFrames + FFmpeg, Windows) แอปเรนเดอร์วิดีโอบนมือถือไม่ได้ รายละเอียดใน `video/README.md`

## 9. โมดูล Android
`android/operit_terminal` (LGPL-3.0 ดัดแปลงจาก Operit) ให้เทอร์มินัลแซนด์บ็อกซ์แก่เครื่องมือ `terminal_run` (`lib/tools/terminal_tool.dart`) ช่องทางเรียกจาก Dart ผ่าน `lib/platform/` (MethodChannel) ดูข้อควรระวังใบอนุญาตใน KNOWN_LIMITATIONS
