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

## ช่องข้อมูล JSON (ชื่อช่องเป็นอังกฤษ ค่าเป็นไทย/อังกฤษได้)
| Template | ยาว | ช่องบังคับ | ช่องไม่บังคับ |
|---|---|---|---|
| `trip-summary` | 16 วิ | `title`, `dates`, `budget`, `scenes` (1–6 รายการ ของ `{place, note}`) | – |
| `food-menu` | 12 วิ | `title`, `ingredients` (1–6 ข้อความ) | `price`, `calories` |
| `fortune-card` | 12 วิ | `birthday`, `luckyColor`, `prediction` (ไม่เกิน ~120 ตัวอักษร) | `luckyColorHex` (`#RRGGBB`), `disclaimer` (ค่าเริ่มต้น "เพื่อความบันเทิง") |

ตัวอย่างอยู่ใน `assets\video\templates\*.example.json` และนิยามเต็มใน `*.schema.json` ข้อความยาวเกินไปอาจล้นกรอบ — ควรสั้นตามที่ระบุ

## เวลาเรนเดอร์จริง (เครื่องนี้ Intel Iris Xe, worker 1 ตัว)
| คลิป | ผล |
|---|---|
| `trip-summary` 16 วิ (480 เฟรม) | **29.8 วินาที** (ส่วน capture 23.8 วิ) ไฟล์ 1.29 MB, H.264 1080×1920 30 fps |
| `food-menu`, `fortune-card` | ยังไม่ได้เรนเดอร์ (ตรวจแค่ภาพตัวอย่างในเบราว์เซอร์) |

คลิปตัวอย่าง: `video\samples\trip-summary-demo.mp4` (ข้อมูลสมมติ) และเฟรมที่ 6 วินาที `video\samples\trip-summary-frame-6s.png`

## ข้อมูลตัวอย่าง
ข้อมูลทั้งหมดเป็นข้อมูลสมมติ ภาพเป็นรูปทรง/สีที่สร้างเอง ไม่มีภาพหรือเพลงจากภายนอก

## License และที่มา
- **HyperFrames** (heygen-com/hyperframes) — Apache License 2.0 (ตรวจโดยเลน E ใน `Change Planning/research/01-hyperframes.md`) ใช้ผ่าน CLI เท่านั้น ไม่ได้แจกจ่ายโค้ดของ HyperFrames ใน repo (`node_modules/` ถูก ignore)
- **ฟอนต์ Sarabun** (Regular, Bold) — SIL Open Font License 1.1, ลิขสิทธิ์ 2018 The Sarabun Project Authors, ดาวน์โหลดจาก https://github.com/google/fonts/tree/main/ofl/sarabun ไฟล์ `assets\video\fonts\Sarabun-Regular.ttf` / `Sarabun-Bold.ttf` (~90 KB ต่อไฟล์) พร้อม `OFL.txt`
- **GSAP 3.15.0** — ใช้ภายใต้ GSAP Standard "No Charge" License (https://gsap.com/standard-license) ใช้ได้ทั้งเชิงพาณิชย์และไม่เชิงพาณิชย์ตราบที่ไม่เก็บค่าธรรมเนียมจากผู้ใช้ปลายทาง และห้ามใช้ในเครื่องมือสร้างแอนิเมชันแบบ no-code ที่แข่งกับ Webflow
  - **ข้อควรระวัง:** repo นี้ **ไม่ได้ฝังไฟล์ GSAP** template อ้าง `https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js` (ต้องใช้เวอร์ชันเต็ม `3.15.0` ไม่ใช่ `gsap@3`) ระหว่างเรนเดอร์ HyperFrames 0.9.95 ดัก URL นี้และตอบด้วยไฟล์ที่มากับแพ็กเกจ (`dist/vendor/npm/gsap@3.15.0/`) จึงไม่ต้องใช้เน็ตตอนเรนเดอร์
  - **สถานะการตรวจ: ยืนยันจากการอ่านโค้ด (`dist/chunk-NGFDTITY.js` ฟังก์ชัน `serveBundledGsap`) ยังไม่ได้พิสูจน์ด้วยการรันแบบไม่มีเน็ต** ถ้าทดสอบตัดเน็ตจริงได้ภายหลังให้อัปเดตที่นี่ ถ้าผลไม่ผ่าน ให้คัดลอก `gsap.min.js` จากแพ็กเกจ (คงหัวไฟล์ license ไว้) มาอ้างแบบ local
  - ยังไม่ชัดเจนว่าการฝังไฟล์ GSAP ในแอปที่แจกจ่ายได้หรือไม่ (เลน E: ข้อความ license ไม่ระบุตรง ๆ) จึงไม่ฝัง; หัวไฟล์ลิขสิทธิ์ต้องคงไว้เสมอ และ Webflow แก้เงื่อนไขได้ทุกเมื่อ
