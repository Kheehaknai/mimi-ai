# วิดีโอ MIMI AI (HyperFrames)

เครื่องมือสร้างคลิปแนวตั้ง 1080×1920 (30 fps) จาก template 3 แบบ เรนเดอร์เป็น MP4 **บน PC เท่านั้น** (มือถือเรนเดอร์ไม่ได้) agent "นักตัดต่อวิดีโอ" เขียนเฉพาะข้อมูล JSON ไม่ต้องเขียน HTML

## ข้อกำหนดเครื่อง
- Node.js >= 22 (ทดสอบกับ v24.16.0) และ FFmpeg ใน PATH
- ติดตั้งครั้งแรก: `cd video` แล้ว `npm install` (ล็อกเวอร์ชัน `hyperframes@0.9.95` แบบตรงตัว ห้ามอัปเกรดเป็น 0.10.x โดยไม่ผ่านเจ้าของโปรเจกต์)
- Chrome headless ใช้ตัวที่ HyperFrames ดาวน์โหลดไว้ใน `~/.cache/hyperframes`
- แนะนำ RAM ว่างก่อนเริ่ม >= 2.5 GB (การเรนเดอร์ใช้ราว 1.7 GB) และไม่ควรรันพร้อม emulator / build

## วิธีใช้
```powershell
cd video
.\render.ps1 -Template trip-summary -Data ..\assets\video\templates\trip-summary.example.json
# ระบุไฟล์ปลายทางเอง: เพิ่ม -Output out\my.mp4   (ค่าเริ่มต้น: video\out\<template>-<เวลา>.mp4)
```
สคริปต์จะ: ตรวจ Node/FFmpeg → ตรวจ JSON ตาม `<template>.schema.json` (ขาดช่องหรือจำนวนรายการเกินจะแจ้ง error ชัดเจนและไม่เรนเดอร์) → แทรกข้อมูลลงสำเนา template ใน `video\.render-tmp\` → เรนเดอร์ด้วย CLI ในเครื่อง (worker 1 ตัว ไม่ใช้ cloud) → แสดงเวลาที่ใช้

เปิดดู template ในเบราว์เซอร์: เปิดไฟล์ `assets\video\templates\<ชื่อ>.html` ตรง ๆ (แสดงข้อมูลตัวอย่างในไฟล์; ต้องมีอินเทอร์เน็ตเพราะโหลด GSAP จาก CDN — ดูหัวข้อ GSAP)

## สคริปต์
| สคริปต์ | หน้าที่ |
|---|---|
| `render.ps1 -Template <ชื่อ> -Data <ไฟล์.json> [-Output <mp4>] [-ValidateOnly]` | เรนเดอร์ 1 คลิป; `-ValidateOnly` ตรวจข้อมูลอย่างเดียว |
| `make-demo-clips.ps1 [-OutDir <โฟลเดอร์>]` | เรนเดอร์ทั้ง 3 template จากไฟล์ตัวอย่างในคำสั่งเดียว ทีละคลิป รอ RAM ว่าง >= 2.5 GB ก่อนเริ่ม หยุดถ้า < 0.8 GB แสดงตารางเวลา (ผลลัพธ์ใน `video\out\demo\`) |
| `render-from-json.ps1 <ไฟล์.json>` | รับ JSON จาก agent เดาชนิด template เอง ตรวจข้อมูล แล้วเรนเดอร์เป็น MP4 พร้อมสรุปผลภาษาไทย |
| `compose-presentation.ps1 -Screen <คลิปอัดหน้าจอ> [-Srt ..] [-Narration ..]` | ต่อไตเติ้ลเปิด + คลิปอัดหน้าจอ + ไตเติ้ลปิด เบิร์นซับ .srt ใส่เสียงบรรยาย ออก 1080p (ดู `PRESENTATION-HOWTO.md`) |
| `report-to-pdf.ps1 [-Md <report.md>] [-Output <pdf>]` | แปลงรายงาน Markdown (`Change Planning\report\MIMI_AI_report.md`) เป็น PDF ด้วย Chrome headless + ฟอนต์ Sarabun ใช้ `tools\md-to-pdf.mjs` ไม่ต้องติดตั้งเพิ่ม |

สำหรับ agent/เลน A/ผู้ใช้: ดู [AGENT-HANDOFF.md](AGENT-HANDOFF.md)

## ความยาวข้อความ (ไม่ให้ล้นกรอบเงียบ ๆ)
- แต่ละช่องข้อความใน schema มี `maxLength` (ความยาวที่แนะนำ) และ `x-hardMax` (ยาวสุดที่ยอมรับ)
- เกิน `maxLength`: `render.ps1` **เตือน** ระบุชื่อช่องและจำนวนตัวอักษร แล้วเรนเดอร์ต่อ; template ย่อขนาดตัวอักษรอัตโนมัติ (ชื่อทริป/ชื่อเมนู/วันเกิด/คำทำนาย/งบ) และชิปวัตถุดิบที่ยาวถูกตัดท้ายด้วย `...`
- เกิน `x-hardMax`: **error ไม่เรนเดอร์** เช่น ชื่อเมนูเกิน 80 ตัวอักษร
- ทดสอบแล้วด้วยภาพจริง: ชื่อทริป ~66 ตัวอักษร, งบ `฿ 1,234,567,890,123 บาทต่อคน` (ย่อลงบรรทัดเดียว), ชื่อเมนู ~71 ตัวอักษร + ชิป 6 อัน, คำทำนาย ~180 ตัวอักษร — อยู่ในกรอบทั้งหมด (คลิปเรนเดอร์จริงของเมนูยาว: `samples\food-menu-long-text-frame-10s.png`)

## ช่องข้อมูล JSON (ชื่อช่องเป็นอังกฤษ ค่าเป็นไทย/อังกฤษได้)
| Template | ยาว | ช่องบังคับ | ช่องไม่บังคับ |
|---|---|---|---|
| `trip-summary` | 16–20 วิ | `title`, `dates`, `budget`, `scenes` (1–6 รายการ ของ `{place, note}`) | – |
| `food-menu` | 12 วิ | `title`, `ingredients` (1–6 ข้อความ) | `price`, `calories` |
| `fortune-card` | 12 วิ | `birthday`, `luckyColor`, `prediction` (ไม่เกิน ~120 ตัวอักษร) | `luckyColorHex` (`#RRGGBB` ค่าเริ่มต้น `#ADC178`), `disclaimer` (ค่าเริ่มต้น "เพื่อความบันเทิง") |

ตัวอย่างอยู่ใน `assets\video\templates\*.example.json` และนิยามเต็มใน `*.schema.json` ข้อความยาวเกินไปอาจล้นกรอบ — ควรสั้นตามที่ระบุ

## เวลาเรนเดอร์จริง (เครื่องนี้ Intel Iris Xe, worker 1 ตัว, วัดหลังเปลี่ยนเป็นธีมเขียวมัทฉะ/น้ำตาลกาแฟ)
| คลิป | เวลาเรนเดอร์ | ไฟล์ |
|---|---|---|
| `trip-summary` 3 ฉาก, 16 วิ (480 เฟรม) | 27.8 วินาที | 1.22 MB |
| `food-menu` 12 วิ | 24.2 วินาที | 0.81 MB |
| `fortune-card` 12 วิ | 22.6 วินาที | 0.69 MB |
| `trip-summary` ข้อมูลยาว 6 ฉาก, 20 วิ | 30.4 วินาที | 2.39 MB |

ทุกคลิป H.264 1080×1920 30 fps ตรวจเฟรมด้วย ffmpeg แล้ว (ข้อความไทยถูกต้อง, ฟอนต์ Sarabun, ไม่ล้นกรอบ) การเรนเดอร์กิน RAM ราว 1.5–2 GB ถ้า RAM ว่างต่ำกว่า ~2.5 GB ขณะมี emulator/build รันอยู่ อาจต้องหยุดกลางคัน

คลิปตัวอย่างอยู่ใน `video\samples\` (`*-demo.mp4`, `trip-summary-long.mp4` และเฟรมภาพ `*-frame-*.png`) ใช้ข้อมูลสมมติทั้งหมด

## ความยาวและข้อความยาว
- `trip-summary` ยาวอย่างน้อย 16 วิ และเพิ่มเป็น `7 + 2.2 × จำนวนฉาก` วินาทีเมื่อมี 5–6 ฉาก (สูงสุดราว 20 วิ) — `render.ps1` ตั้ง `data-duration` ให้อัตโนมัติ
- ทดสอบข้อมูลยาว (`assets\video\templates\trip-summary.long.example.json`: ชื่อทริปยาว ~50 ตัวอักษร, 6 ฉาก, โน้ตยาว ~55 ตัวอักษร, งบ/วันที่ยาว) ชื่อทริปตัดเป็น 4 บรรทัดแต่อยู่ในกรอบ และเวลาไม่เกิน ข้อความที่ยาวเกิน `x-hardMax` จะถูกปฏิเสธ (ดูหัวข้อความยาวข้อความ)

## ธีมสี
เขียวมัทฉะ + น้ำตาลกาแฟตามธีมแอป: พื้นเข้ม `#373D20`/`#424106`/`#582F0E`, เขียวกลาง `#606C38`, เขียวอ่อน `#ADC178`/`#A4B07E`, ครีมเหลือง `#D4C88C`, น้ำตาลอ่อน `#C6A685`/`#8B5E34`, พื้นครีม `#F6F6F1`→`#EAE7E0` ข้อความบนพื้นเข้มเป็นครีม `#F6F6F1` บนพื้นอ่อนเป็นน้ำตาลเข้ม `#582F0E`

## ข้อมูลตัวอย่าง
ข้อมูลทั้งหมดเป็นข้อมูลสมมติ ภาพเป็นรูปทรง/สีที่สร้างเอง ไม่มีภาพหรือเพลงจากภายนอก

## License และที่มา
- **HyperFrames** (heygen-com/hyperframes) — Apache License 2.0 (ตรวจโดยเลน E ใน `Change Planning/research/01-hyperframes.md`) ใช้ผ่าน CLI เท่านั้น ไม่ได้แจกจ่ายโค้ดของ HyperFrames ใน repo (`node_modules/` ถูก ignore)
- **ฟอนต์ Sarabun** (Regular, Bold) — SIL Open Font License 1.1, ลิขสิทธิ์ 2018 The Sarabun Project Authors, ดาวน์โหลดจาก https://github.com/google/fonts/tree/main/ofl/sarabun ไฟล์ `assets\video\fonts\Sarabun-Regular.ttf` / `Sarabun-Bold.ttf` (~90 KB ต่อไฟล์) พร้อม `OFL.txt`
- **GSAP 3.15.0** — ใช้ภายใต้ GSAP Standard "No Charge" License (https://gsap.com/standard-license) ใช้ได้ทั้งเชิงพาณิชย์และไม่เชิงพาณิชย์ตราบที่ไม่เก็บค่าธรรมเนียมจากผู้ใช้ปลายทาง และห้ามใช้ในเครื่องมือสร้างแอนิเมชันแบบ no-code ที่แข่งกับ Webflow
  - **ข้อควรระวัง:** repo นี้ **ไม่ได้ฝังไฟล์ GSAP** template อ้าง `https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js` (ต้องใช้เวอร์ชันเต็ม `3.15.0` ไม่ใช่ `gsap@3`) ระหว่างเรนเดอร์ HyperFrames 0.9.95 ดัก URL นี้และตอบด้วยไฟล์ที่มากับแพ็กเกจ (`dist/vendor/npm/gsap@3.15.0/`) จึงไม่ต้องใช้เน็ตตอนเรนเดอร์
  - **สถานะการตรวจ: ยืนยันจากการอ่านโค้ด (`dist/chunk-NGFDTITY.js` ฟังก์ชัน `serveBundledGsap`) ยังไม่ได้พิสูจน์ด้วยการรันแบบไม่มีเน็ต** ถ้าทดสอบตัดเน็ตจริงได้ภายหลังให้อัปเดตที่นี่ ถ้าผลไม่ผ่าน ให้คัดลอก `gsap.min.js` จากแพ็กเกจ (คงหัวไฟล์ license ไว้) มาอ้างแบบ local
  - ยังไม่ชัดเจนว่าการฝังไฟล์ GSAP ในแอปที่แจกจ่ายได้หรือไม่ (เลน E: ข้อความ license ไม่ระบุตรง ๆ) จึงไม่ฝัง; หัวไฟล์ลิขสิทธิ์ต้องคงไว้เสมอ และ Webflow แก้เงื่อนไขได้ทุกเมื่อ
