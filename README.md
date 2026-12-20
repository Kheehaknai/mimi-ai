# MIMI AI — ผู้ช่วยส่วนตัวหลายเอเจนต์ของคุณ

**MIMI AI — Your Personal Multi-Agent Assistant**

แอป Android สร้างด้วย Flutter ที่รวมผู้ช่วย AI 10 ตัวเป็นทีมเดียว ("MIMI Studio") มีน้องเสิร์ฟใจเป็นผู้ประสานงานรับคำสั่ง แตกงานและส่งต่อให้ผู้เชี่ยวชาญด้านอาหาร ท่องเที่ยว ดวง TCAS กราฟิก วิดีโอ และโค้ด โดยมีหัวหน้า QA ตรวจงานก่อนส่งถึงผู้ใช้ ผลการทำงานดูได้ในหน้าออฟฟิศแบบพิกเซลและหน้างานของทีม

> **สถานะ:** เวอร์ชัน `1.9.0+58` (ตาม `pubspec.yaml`) · ผลงานระหว่างพัฒนา/ทดสอบ ส่งเป็นงานวิชา CPE499 Flutter & Dart Programming · ต่อยอดจากโครงการ [DWeis](https://github.com/3d-jq/personal-agent-app) (MIT)
>
> ไฟล์นี้เขียนเฉพาะสิ่งที่ตรวจได้จากโค้ดหรือรันแล้วจริง ส่วนที่ยังไม่ได้ทดสอบระบุไว้ตรง ๆ ในตาราง "สถานะการตรวจ" ด้านล่าง รายละเอียดเชิงลึกอยู่ในโฟลเดอร์ [`documentation/`](documentation/)

## ทำอะไรได้ และสถานะการตรวจ

| ความสามารถ | สถานะการตรวจ |
|---|---|
| แชทกับ AI หลายผู้ให้บริการ (ตั้งค่าเองในแอป รองรับรูปแบบ OpenAI-compatible และ Anthropic) ตั้งค่าเริ่มต้นเป็น Gemini `gemini-3.5-flash-lite` | **ทดสอบจริงกับ Gemini** แล้ว (checkpoint 1, 2026-12-20: แชทไทย/อังกฤษ เรียกเครื่องมือ 2 รอบ) · ผู้ให้บริการอื่นตรวจจากโค้ด/เทสต์จำลองเท่านั้น |
| ทีม agent 10 ตัว 5 แผนก (`lib/core/studio_roster.dart`) สร้างกลุ่ม "MIMI Studio" อัตโนมัติครั้งแรก | ทดสอบจริง 1 งาน: น้องเสิร์ฟใจ → ที่ปรึกษาอาหาร → หัวหน้า QA (ผ่าน) → สรุป · ชุด persona ใหม่และการตีกลับอัตโนมัติ **ยังไม่ทดสอบกับ Gemini จริง** |
| ประตู QA: ตรวจงานจริง อ่านผลตรวจ ส่งกลับแก้สูงสุด 2 รอบ (`qa_flow.dart`) | ผ่านเทสต์จำลอง · ยังไม่ทดสอบกับ AI จริงครบวงจร |
| ตัวคุมความเร็วคำขอ 12 ครั้ง/นาที/ผู้ให้บริการ พร้อมแถบแจ้งคิวและรอลองใหม่เมื่อโดน 429 | ผ่านเทสต์จำลอง · ยังไม่เคยเกิดคิวจริงบนเครื่อง |
| การ์ดเริ่มงานด่วนในแชทกลุ่ม (เติมข้อความตัวอย่าง ไม่ส่งเอง) | ผ่านเทสต์วิดเจ็ต · ยังไม่ตรวจบนเครื่อง |
| หน้าออฟฟิศพิกเซล (Flame) ตัวละคร 10 ตัว 6 สถานะ และหน้างานของทีม (Task Monitor) | ตรวจจากภาพ golden และภาพบางส่วนบน emulator · ยังไม่ตรวจครบบนเครื่อง |
| ภาษาไทย/อังกฤษ (ARB 618 คีย์เท่ากัน) | ตรวจจากเทสต์และภาพบางหน้า · ยังไม่ตรวจอังกฤษทั้งแอปบนเครื่อง |
| โน้ต ปฏิทิน เตือน ค้นหาเว็บ ฯลฯ (เครื่องมือเดิมของ DWeis) | มีในโค้ด · ไม่ได้ทดสอบทั้งหมดในโครงงานนี้ |
| เทอร์มินัลแซนด์บ็อกซ์ (`terminal_run`) | มีในโค้ด · เรียกใช้ได้ 1 ครั้งใน checkpoint 1 (ถามเวลา) · มีข้อควรระวังด้านใบอนุญาต (ดูด้านล่าง) |
| วิดีโอแนวตั้งจาก JSON (HyperFrames) | เรนเดอร์บนคอมพิวเตอร์ Windows เท่านั้น มีคลิปสำรอง 3 คลิปใน `video/samples/` · **แอปไม่เรนเดอร์บนมือถือ** (ดู `video/README.md`) |

## ข้อจำกัดที่ต้องรู้ (ซื่อสัตย์ตามจริง)
- **ไม่จองตั๋วหรือที่พักให้ได้** (ไม่มีเครื่องมือจอง)
- **ไม่สร้างไฟล์ภาพหรือวิดีโอเองในแอป** agent ในทีมไม่ได้รับเครื่องมือสร้างภาพ/วิดีโอ (เป็นบริการเสียเงิน) กราฟิกส่งมอบเป็น brief, prompt, เลย์เอาต์ หรือ SVG/HTML ส่วนวิดีโอส่งมอบเป็น storyboard + JSON ให้ผู้ใช้เรนเดอร์บนพีซี
- **ข้อมูล TCAS ยังไม่ผ่านการตรวจของเจ้าของโปรเจกต์** ผู้ใช้ต้องตรวจที่ mytcas.com ในแอปไม่มีคะแนนขั้นต่ำหรือเกณฑ์รับ
- **ดวงเพื่อความบันเทิงเท่านั้น** ไม่ใช่ข้อเท็จจริง ไม่ให้คำแนะนำทางการแพทย์ กฎหมาย หรือการลงทุน
- **ราคา วันหยุด ฤดูกาล และกติกาเปลี่ยนได้ทุกปี** ให้ตรวจซ้ำก่อนใช้งานจริง · **AI อาจผิดพลาด**
- **โควตาฟรีของผู้ให้บริการมีจำกัด** ยังไม่ทราบโควตารายวัน (RPD) ของโมเดลที่ใช้ เมื่อเกินจะขึ้น 429 ให้รอหรือเปลี่ยนโมเดล
- **ระดับฟรีของ Google อาจนำข้อมูลไปปรับปรุงบริการและมนุษย์อาจอ่านได้** ตอนทดสอบให้ใช้ข้อมูลสมมติเท่านั้น
- **ทุก agent ใช้โมเดลเดียวกัน** (โมเดลที่เลือกในหน้าตั้งค่า) ตัวคุมความเร็วนับตามโฮสต์ ไม่แยกตามโมเดล
- **Android เท่านั้น** (`minSdk 26`, ABI `arm64-v8a` และ `x86_64`) ไม่ได้ทดสอบบน iOS · รุ่น release ยังเซ็นด้วยกุญแจ debug · `applicationId` ยังเป็น `com.dweis.app` ตามต้นฉบับ
- ข้อความในโค้ดบางส่วน (คอมเมนต์ใน `lib/` และเอกสารเก่าใน `docs/`) ยังเป็นภาษาจีนจาก DWeis ต้นฉบับ ข้อความที่ผู้ใช้เห็นในเส้นทางหลักเป็นไทย/อังกฤษ

## วิธีติดตั้งและรัน (สำหรับนักพัฒนา)
ขั้นตอนต่อไปนี้ตรวจจากไฟล์ตั้งค่าของโครงการ รุ่นที่ใช้พัฒนาคือ Flutter 3.47.7 (stable) / Dart 3.13.5 (`pubspec.yaml` ต้องการ Dart SDK `^3.11.5`) รายละเอียดเพิ่มอยู่ที่ [`documentation/INSTALL.md`](documentation/INSTALL.md)

```bash
flutter pub get
cp .env.example .env        # pubspec.yaml ประกาศ .env เป็น asset จึงต้องมีไฟล์นี้ ปล่อยค่าว่างได้
flutter run                 # emulator หรืออุปกรณ์ Android
flutter test                # เทสต์ทั้งชุด (ใช้ข้อมูลจำลอง ไม่เรียก AI จริง)
flutter build apk --debug   # หรือ --release
```

**การใส่คีย์ AI:** เปิดแอป > ตั้งค่า > โมเดล > เพิ่มผู้ให้บริการ แล้ววางคีย์ของคุณเอง (เช่น Google AI Studio สำหรับ Gemini) คีย์เก็บใน secure storage ของเครื่อง **ห้ามใส่คีย์ในโค้ดหรือในไฟล์ `.env` ที่คอมมิต** (`.env` ถูกระบุใน `.gitignore`; `.env.example` มีแต่ชื่อตัวแปรและเป็นค่าว่าง) ไม่มีคีย์ใดอยู่ในรีโปนี้

## โครงสร้างโดยย่อ
| โฟลเดอร์ | หน้าที่ |
|---|---|
| `lib/core/` | รายชื่อทีม (`studio_roster.dart`) ธีมมัทฉะ/กาแฟ การนำทาง ตัวหา service |
| `lib/services/` | เรียก AI (`ai_service*.dart`) ตัวคุมความเร็ว (`request_pacer.dart`) เก็บ agent/กลุ่ม (SQLite) |
| `lib/widgets/agent_group/` | แชทกลุ่ม ประตู QA (`qa_flow.dart`) การ์ดเริ่มงานด่วน |
| `lib/office/` | หน้าออฟฟิศ (Flame) และ Task Monitor |
| `lib/tools/` | เครื่องมือที่ agent เรียกได้ (ส่วนใหญ่มาจาก DWeis) |
| `lib/l10n/` | ไฟล์ ARB ไทย/อังกฤษ |
| `assets/agents/*.md` | persona ภาษาไทยของ agent ทั้ง 10 |
| `video/` | สคริปต์เรนเดอร์วิดีโอบนพีซี (HyperFrames + FFmpeg) |
| `documentation/` | สถาปัตยกรรม วิดเจ็ตที่ใช้ การติดตั้ง ข้อจำกัด |

## เครดิตและใบอนุญาต
โครงการนี้ใช้ใบอนุญาต **MIT** ตามไฟล์ [`LICENSE`](LICENSE) และต้องคงประกาศลิขสิทธิ์ของต้นฉบับ

- **DWeis (MIT)** — MIMI AI ต่อยอดจากโครงการ DWeis Copyright (c) 2026 3d-jq https://github.com/3d-jq/personal-agent-app ระบบแชท agent แชทกลุ่ม เครื่องมือ และการเก็บข้อมูลส่วนใหญ่มาจากโครงการนี้ ส่วนที่เพิ่มใน MIMI AI ได้แก่ ทีม 10 agent และ persona ไทย ประตู QA ตัวคุมความเร็วคำขอ หน้าออฟฟิศและ Task Monitor ธีม ภาษาไทย/อังกฤษ และสายเรนเดอร์วิดีโอ
- **Operit (LGPL-3.0)** — โมดูลเทอร์มินัลแซนด์บ็อกซ์ `android/operit_terminal` ดัดแปลงจากโครงการ Operit https://github.com/AAswordman/Operit ใบอนุญาต LGPL-3.0 (ดู `android/operit_terminal/LICENSE` และ `NOTICE.md`) โมดูลนี้รวมไบนารี busybox (GPL-2.0), proot (GPL-2.0 หรือใหม่กว่า) และ bash (GPL-3.0 หรือใหม่กว่า) ซอร์สของโมดูลอยู่ในรีโปนี้ **ยังไม่ได้ตรวจว่ามีซอร์สที่ตรงกับไบนารี busybox/proot/bash ทุกตัวครบ** ก่อนแจกจ่าย APK ภายนอกต้องตรวจเรื่องนี้ (รายละเอียดใน `documentation/KNOWN_LIMITATIONS.md`)
- **ภาพตัวละครและพื้นหลังออฟฟิศ** — สร้างโดยเจ้าของโปรเจกต์ด้วย ChatGPT (ภาพที่ AI สร้าง) รายละเอียดใน [`assets/office/CREDITS.md`](assets/office/CREDITS.md)
- **ฟอนต์ Sarabun** — SIL Open Font License 1.1 (รวมในแอปผ่าน `pubspec.yaml`)
- **ไลบรารีโอเพนซอร์ส** — ดูรายการใบอนุญาตได้ที่หน้า "ดูสัญญาอนุญาตโอเพนซอร์ส" ในแอป และหน้าเกี่ยวกับมีเครดิต DWeis และ Operit
- **HyperFrames (Apache-2.0)** — เครื่องมือเรนเดอร์วิดีโอบนพีซี ไม่รวมใน APK
- **Gemini API (Google)** — บริการ AI ที่ผู้ใช้ใส่คีย์เอง ตามเงื่อนไขของ Google

---

# MIMI AI — Your Personal Multi-Agent Assistant

An Android app built with Flutter that puts ten AI assistants into one team, "MIMI Studio". A front-desk coordinator receives your request, splits the work and hands it to specialists (food, travel, fortune, TCAS admissions, graphics, video, code). A QA lead checks each piece before it reaches you. You can watch the team in a pixel-art office view and a team-task screen.

> **Status:** version `1.9.0+58` (from `pubspec.yaml`) · work in progress / under testing · submitted as a course project (CPE499 Flutter & Dart Programming) · built on [DWeis](https://github.com/3d-jq/personal-agent-app) (MIT).
> This file states only what was checked in code or actually run. Anything not yet tested is marked in the table below. More detail is in [`documentation/`](documentation/).

## What it does and how far it was checked
| Capability | Verification |
|---|---|
| Chat with several AI providers (OpenAI-compatible and Anthropic formats); default is Gemini `gemini-3.5-flash-lite` | **Tested against Gemini** (checkpoint 1, 2026-12-20: Thai/English chat, two tool-call rounds) · other providers checked from code and mocked tests only |
| 10 agents in 5 departments; the "MIMI Studio" group is created on first launch | One real job tested (coordinator → food advisor → QA pass → summary) · the newer personas and automatic rework are **not yet tested with Gemini** |
| QA gate: reviews the real work, parses the verdict, sends work back at most 2 times | Passes mocked tests · not yet tested end to end with a real model |
| Request pacer, 12 requests per minute per provider, visible queue, retry on HTTP 429 | Passes mocked tests · a real queue has not yet occurred on a device |
| Quick-start cards in the group chat (fill the message box, never auto-send) | Widget tests pass · not yet checked on a device |
| Pixel office (Flame), 10 characters with 6 statuses, team-task monitor | Checked from golden images and some emulator screenshots · not fully checked on a device |
| Thai/English UI (618 ARB keys in each language) | Checked by tests and some screens · English everywhere not yet checked on a device |
| Notes, calendar, reminders, web search, etc. (original DWeis tools) | In code · not all tested in this project |
| Terminal sandbox (`terminal_run`) | In code · used once in checkpoint 1 · licence caution below |
| Vertical video from JSON (HyperFrames) | Renders on a Windows PC only; 3 backup clips in `video/samples/` · **the app does not render video on the phone** |

## Limitations (honest list)
- **Cannot book tickets or hotels.**
- **Does not create image or video files inside the app.** The agents have no image/video generation tool (paid services). Graphics come as a brief, prompts, layout or SVG/HTML; video comes as a storyboard plus JSON that you render on a PC.
- **TCAS information has not been verified by the project owner.** Check mytcas.com. The app shows no minimum scores or admission criteria.
- **Fortune content is entertainment only.** No medical, legal or investment advice.
- **Prices, holidays, seasons and rules change every year; AI can be wrong.** Check important facts yourself.
- **Free-tier quotas are limited**, and the daily quota (RPD) of the chosen model is unknown. On HTTP 429 wait or switch model.
- **Google's free tier may use submitted data to improve its services and humans may read it.** Use fictional data when testing.
- **All agents use the same model** (the one chosen in Settings); the pacer counts per host, not per model.
- **Android only** (`minSdk 26`, ABIs `arm64-v8a` and `x86_64`); not tested on iOS · release builds are still signed with the debug key · `applicationId` is still `com.dweis.app` from the original.
- Some comments in `lib/` and the old files in `docs/` are still Chinese (from DWeis). User-facing text on the main paths is Thai/English.

## Build and run (developers)
Checked from the project files. Developed with Flutter 3.47.7 (stable) / Dart 3.13.5 (`pubspec.yaml` requires Dart SDK `^3.11.5`). See [`documentation/INSTALL.md`](documentation/INSTALL.md).

```bash
flutter pub get
cp .env.example .env        # pubspec.yaml lists .env as an asset, so the file must exist; empty values are fine
flutter run
flutter test                # full suite, mocked data, no real AI calls
flutter build apk --debug   # or --release
```

**AI key:** open the app > Settings > Models > Add provider and paste your own key (for example from Google AI Studio). Keys are kept in the device's secure storage. **Never put a key in code or in a committed `.env`** (`.env` is in `.gitignore`; `.env.example` has variable names with empty values). This repository contains no keys.

## Credits and licences
This project is under the **MIT** licence ([`LICENSE`](LICENSE)); the original copyright notice must be kept.

- **DWeis (MIT)** — MIMI AI is derived from DWeis, Copyright (c) 2026 3d-jq, https://github.com/3d-jq/personal-agent-app. Chat, agents, group chat, tools and storage mostly come from it. Added in MIMI AI: the 10-agent team and Thai personas, the QA gate, the request pacer, the office view and task monitor, the theme, Thai/English UI, and the video-rendering pipeline.
- **Operit (LGPL-3.0)** — the terminal sandbox module `android/operit_terminal` is adapted from Operit, https://github.com/AAswordman/Operit, under LGPL-3.0 (see `android/operit_terminal/LICENSE` and `NOTICE.md`). It bundles busybox (GPL-2.0), proot (GPL-2.0-or-later) and bash (GPL-3.0-or-later). The module source is in this repository; **it has not been verified that the corresponding source for every bundled busybox/proot/bash binary is present** — check this before distributing an APK (see `documentation/KNOWN_LIMITATIONS.md`).
- **Character and office-background images** — created by the project owner with ChatGPT (AI-generated); see [`assets/office/CREDITS.md`](assets/office/CREDITS.md).
- **Sarabun font** — SIL Open Font License 1.1 (bundled via `pubspec.yaml`).
- **Open-source libraries** — see "View open-source licenses" in the app; the About page credits DWeis and Operit.
- **HyperFrames (Apache-2.0)** — PC-side video renderer, not part of the APK.
- **Gemini API (Google)** — the AI service; you supply your own key under Google's terms.
