// ใช้ทดสอบ "เรนเดอร์โดยไม่พึ่งอินเทอร์เน็ต" โดยไม่แตะ Wi-Fi:
// ครอบ puppeteer.launch ให้ Chrome ที่ HyperFrames เปิด แก้ชื่อโฮสต์ CDN ไม่ได้ (DNS = NOTFOUND)
// คำขอที่ HyperFrames ดักและตอบจากไฟล์ในแพ็กเกจ (Fetch.fulfillRequest) จะไม่ผ่านเครือข่าย จึงยังทำงาน
// ส่วนคำขอที่ไม่ถูกดักจะล้มเหลวจริง ใช้: NODE_OPTIONS="--import file:///.../block-cdn-preload.mjs"
import puppeteer from "puppeteer-core";

const hosts = (process.env.MIMI_BLOCK_HOSTS || "cdn.jsdelivr.net").split(",").map((h) => h.trim()).filter(Boolean);
const rules = hosts.map((h) => `MAP ${h} ~NOTFOUND`).join(", ");
const orig = puppeteer.launch.bind(puppeteer);
puppeteer.launch = (opts = {}) => {
  const args = [...(opts.args || []), `--host-resolver-rules=${rules}`];
  console.error(`[block-cdn-preload] launch Chrome with --host-resolver-rules=${rules}`);
  return orig({ ...opts, args });
};
