// แปลงรายงาน Markdown เป็น PDF: Markdown -> HTML (ตัวแปลงเล็กๆ ในไฟล์นี้ ไม่ต้องติดตั้งแพ็กเกจเพิ่ม)
// -> Chrome headless (puppeteer-core ที่มากับ HyperFrames) พิมพ์เป็น PDF ฟอนต์ Sarabun (assets/video/fonts)
// ใช้: node tools/md-to-pdf.mjs <input.md> <output.pdf> [--html-only] [--chrome <path>]
import fs from "node:fs";
import path from "node:path";
import { pathToFileURL, fileURLToPath } from "node:url";
import { createRequire } from "node:module";

const args = process.argv.slice(2);
const flags = new Set(args.filter((a) => a.startsWith("--")));
const optVal = (n) => { const k = args.indexOf(n); return k >= 0 ? args[k + 1] : null; };
const minImageTime = new Date(optVal("--min-image-time") || "2026-12-20T19:49:00+07:00").getTime();
const compact = flags.has("--compact");
const chromeIdx = args.indexOf("--chrome");
const chromeArg = chromeIdx >= 0 ? args[chromeIdx + 1] : null;
const valIdx = new Set(["--chrome", "--min-image-time"].map((n) => args.indexOf(n)).filter((k) => k >= 0).map((k) => k + 1));
const pos = args.filter((a, i) => !a.startsWith("--") && !valIdx.has(i));
const [inFile, outFile] = pos;
if (!inFile || !outFile) {
  console.error("ใช้: node tools/md-to-pdf.mjs <input.md> <output.pdf> [--html-only] [--chrome <path>]");
  process.exit(2);
}
const here = path.dirname(fileURLToPath(import.meta.url));
const fontDir = path.resolve(here, "..", "..", "assets", "video", "fonts");
const mdDir = path.dirname(path.resolve(inFile));

const esc = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");

// ---------- inline ----------
function inline(src) {
  const codes = [];
  let s = src.replace(/`([^`]+)`/g, (_, c) => { codes.push(c); return `\u0000${codes.length - 1}\u0000`; });
  s = esc(s);
  s = s.replace(/&lt;(br\s*\/?)&gt;/gi, "<br>");
  s = s.replace(/!\[([^\]]*)\]\(([^)\s]+)\)/g, (_, alt, url) => `<img alt="${alt}" src="${resolveUrl(url)}" onerror="this.style.display='none'">`);
  s = s.replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (_, t, url) => `<a href="${url}">${t}</a>`);
  s = s.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");
  s = s.replace(/(^|[^*\w])\*([^*\s][^*]*)\*(?!\w)/g, "$1<em>$2</em>");
  s = s.replace(/\u0000(\d+)\u0000/g, (_, i) => `<code>${esc(codes[+i])}</code>`);
  return s;
}
function resolveUrl(u) {
  if (/^(https?:|file:|data:)/i.test(u)) return u;
  return pathToFileURL(path.resolve(mdDir, decodeURI(u))).href;
}


const assetRoots = [mdDir, path.resolve(mdDir, ".."), path.resolve(mdDir, "..", "..", "source"), path.resolve(mdDir, "..", "..", "wt", "lane-f")];
// ---------- ประตูตรวจรูปก่อนใส่เล่ม ----------
// ห้าม: ตรงรายการใน report-image-denylist.txt / ภาพ golden / ภาพหน้าจอ checkpoint1 ที่เก่ากว่า --min-image-time
// (รุ่นก่อนโลโก้/UI ปัจจุบัน) / ไฟล์ที่ในไบต์มีรูปแบบ API key หรืออีเมล / ข้อความ PNG ที่เป็นอักษรจีน
const denyRx = fs.existsSync(path.join(here, "report-image-denylist.txt"))
  ? fs.readFileSync(path.join(here, "report-image-denylist.txt"), "utf8").split(/\r?\n/).map((l) => l.trim()).filter((l) => l && !l.startsWith("#")).map((l) => new RegExp(l, "i"))
  : [];
const skipped = [];
// อ่านเฉพาะ chunk ข้อความของ PNG (tEXt/iTXt/zTXt) -- ข้อความที่อยู่ในภาพเองตรวจด้วยตา (ดู night/F.md)
function pngTextHasCjk(buf) {
  let o = 8;
  while (o + 8 <= buf.length) {
    const len = buf.readUInt32BE(o), type = buf.toString("latin1", o + 4, o + 8);
    if (type === "tEXt" || type === "iTXt") { if (/[\u4e00-\u9fff]/.test(buf.toString("utf8", o + 8, o + 8 + len))) return true; }
    if (type === "IDAT" || type === "IEND") break;
    o += 12 + len;
  }
  return false;
}
const gateCache = new Map();
function gate(file) {
  if (gateCache.has(file)) return gateCache.get(file);
  const norm = file.replace(/\\/g, "/");
  let why = null;
  const hit = denyRx.find((r) => r.test(norm));
  if (hit) why = "denylist " + hit.source;
  else if (/checkpoint1\/screens\//i.test(norm) && fs.statSync(file).mtimeMs < minImageTime) why = "ภาพรุ่นเก่า (ก่อน " + new Date(minImageTime).toISOString() + ")";
  else {
    const raw = fs.readFileSync(file).toString("latin1");
    if (/AIza[0-9A-Za-z_-]{20,}|sk-[A-Za-z0-9]{20,}|[A-Za-z0-9._-]+@[A-Za-z0-9-]+\.[a-z]{2,}/.test(raw)) why = "พบรูปแบบ key/อีเมลในไบต์ไฟล์";
    else if (/\.png$/i.test(file) && pngTextHasCjk(fs.readFileSync(file))) why = "พบอักษรจีนในข้อความ (metadata) ของ PNG";
  }
  if (why) skipped.push(`${path.basename(file)} — ${why}`);
  gateCache.set(file, why);
  return why;
}
const imgData = new Map(); // file -> data URI (ย่อเป็น JPEG)
const imgSrc = (f) => imgData.get(f) || pathToFileURL(f).href;
function resolveImg(rel) {
  const roots = assetRoots.concat(path.resolve(mdDir, "..", "checkpoint1", "screens"));
  return roots.map((r) => path.resolve(r, rel)).find((f) => fs.existsSync(f) && fs.statSync(f).isFile());
}

// [รูป: path — คำอธิบาย] -> ถ้าพบไฟล์ภาพจริงให้แทรกรูป ถ้าไม่พบแสดงกรอบประ (บอกว่ายังขาดภาพ)
let figFound = 0, figMissing = 0;
function figure(line) {
  const body = line.replace(/^\[รูป:\s*/, "").replace(/\]\s*$/, "");
  const k = body.search(/\s[—–]\s|\s-\s/);
  const filesPart = (k >= 0 ? body.slice(0, k) : body).trim();
  const cap = k >= 0 ? body.slice(k).replace(/^\s[—–-]\s/, "").trim() : "";
  const names = filesPart.split(/\s*,\s*/).map((x) => x.replace(/\\/g, "/"));
  const found = [];
  for (const rel of names) {
    if (!/\.(png|jpe?g|gif|webp)$/i.test(rel)) continue;
    const file = resolveImg(rel);
    if (file) found.push(file);
  }
  if (found.length && found.some((f) => gate(f))) return "";
  if (found.length && found.length === names.length) {
    figFound += found.length;
    return found.map((f, n) => `<figure><img src="${imgSrc(f)}" alt="">${n === found.length - 1 ? `<figcaption>${inline(cap || filesPart)}</figcaption>` : ""}</figure>`).join("");
  }
  figMissing++;
  return `<p class="fig">${inline(line)}</p>`;
}

// ---------- block ----------
const heads = [];
function buildToc(pages) {
  const rows = [];
  heads.forEach((h, k) => {
    if (h.plain === "สารบัญ" || h.plain === "รายงาน") return;
    const sec = /^(\d+\.\d+|[ก-ฮ]\.)\s/.test(h.plain);
    if (h.n === 1 || (h.n === 2 && sec)) {
      rows.push(`<div class="toc t${h.n}"><a href="#${h.id}">${esc(h.plain)}</a><span class="dots"></span><span class="pg">${pages ? (pages[k] ?? "") : "00"}</span></div>`);
    }
  });
  return `<div class="tocbox">${rows.join("")}</div>`;
}
function convert(md) {
  const lines = md.replace(/\r\n/g, "\n").split("\n");
  const out = [];
  let i = 0;
  const isTableSep = (l) => /^\s*\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?\s*$/.test(l) && l.includes("-");
  const splitRow = (l) => l.trim().replace(/^\|/, "").replace(/\|$/, "").split(/(?<!\\)\|/).map((c) => c.trim().replace(/\\\|/g, "|"));
  const listRe = /^(\s*)([-*+]|\d+[.)])\s+(.*)$/;

  while (i < lines.length) {
    const line = lines[i];
    if (/^\s*$/.test(line)) { i++; continue; }

    // fenced code
    const fence = line.match(/^\s*```(\S*)\s*$/);
    if (fence) {
      const buf = []; i++;
      while (i < lines.length && !/^\s*```\s*$/.test(lines[i])) buf.push(lines[i++]);
      i++;
      out.push(`<pre><code>${esc(buf.join("\n"))}</code></pre>`);
      continue;
    }
    // <p align="center"><img src="..." width="220"><br>คำอธิบาย</p> -> รูป + คำบรรยาย (แก้ src ให้ชี้ไฟล์จริง)
    const pim = line.match(/^\s*<p[^>]*>\s*<img\s+src="([^"]+)"(?:\s+width="(\d+)")?[^>]*>\s*(?:<br\s*\/?>)?(.*?)<\/p>\s*$/i);
    if (pim) {
      const f = path.resolve(mdDir, decodeURI(pim[1]));
      if (fs.existsSync(f) && gate(f)) { i++; continue; }
      if (fs.existsSync(f)) {
        figFound++;
        out.push(`<figure class="shot"><img src="${imgSrc(f)}" style="width:${Math.min(+pim[2] || 220, 300)}px"><figcaption>${inline(pim[3].trim())}</figcaption></figure>`);
      } else { figMissing++; out.push(`<p class="fig">${inline(`[รูป: ไม่พบไฟล์ ${pim[1]}]`)}</p>`); }
      i++; continue;
    }
    // <div style="page-break-after: always;"></div> -> ตัดหน้า
    if (/^\s*<div[^>]*page-break-(?:after|before):\s*always;?[^>]*>\s*<\/div>\s*$/i.test(line)) { out.push('<div class="pb"></div>'); i++; continue; }
    // raw html block line (เช่น <div style=...> ... </div>)
    if (/^\s*<\/?(div|center|span|p|img|hr|br|table|section)\b[^>]*>\s*$/i.test(line)) { out.push(line); i++; continue; }
    // heading
    const h = line.match(/^(#{1,6})\s+(.*?)\s*#*\s*$/);
    if (h) {
      const n = h[1].length;
      const html = inline(h[2]);
      const plain = html.replace(/<[^>]+>/g, "").replace(/&amp;/g, "&").replace(/&lt;/g, "<").replace(/&gt;/g, ">").trim();
      const id = "h" + heads.length;
      heads.push({ n, plain, id });
      out.push(`<h${n} id="${id}">${html}</h${n}>`);
      i++;
      if (n === 1 && plain === "สารบัญ") {
        // แทนสารบัญที่เขียนมือด้วยสารบัญอัตโนมัติ (มีเลขหน้า) : ข้ามรายการเดิมจนถึงหัวข้อ/บล็อกถัดไป
        out.push("%%TOC%%");
        while (i < lines.length && !/^#{1,6}\s/.test(lines[i]) && !/^\s*<div/i.test(lines[i])) i++;
      }
      continue;
    }
    // hr -> ตัดหน้า
    if (/^\s*(-{3,}|\*{3,}|_{3,})\s*$/.test(line)) { out.push('<div class="pb"></div>'); i++; continue; }
    // table
    if (line.includes("|") && i + 1 < lines.length && isTableSep(lines[i + 1])) {
      const head = splitRow(line); i += 2;
      const rows = [];
      while (i < lines.length && lines[i].includes("|") && !/^\s*$/.test(lines[i])) rows.push(splitRow(lines[i++]));
      out.push("<table><thead><tr>" + head.map((c) => `<th>${inline(c)}</th>`).join("") + "</tr></thead><tbody>" +
        rows.map((r) => "<tr>" + r.map((c) => `<td>${inline(c)}</td>`).join("") + "</tr>").join("") + "</tbody></table>");
      continue;
    }
    // blockquote
    if (/^\s*>/.test(line)) {
      const buf = [];
      while (i < lines.length && /^\s*>/.test(lines[i])) buf.push(lines[i++].replace(/^\s*>\s?/, ""));
      out.push(`<blockquote>${convert(buf.join("\n"))}</blockquote>`);
      continue;
    }
    // list (ซ้อนชั้นตามการย่อหน้า)
    if (listRe.test(line)) {
      const items = [];
      while (i < lines.length) {
        const m = lines[i].match(listRe);
        if (m) { items.push({ indent: m[1].replace(/\t/g, "    ").length, ordered: /\d/.test(m[2]), text: m[3] }); i++; }
        else if (/^\s+\S/.test(lines[i]) && items.length && !/^\s*```/.test(lines[i])) { items[items.length - 1].text += "<br>" + lines[i].trim(); i++; }
        else break;
      }
      out.push(renderList(items));
      continue;
    }
    // paragraph (บรรทัดเดียวกัน = ย่อหน้าเดียว ขึ้นบรรทัดใหม่ = <br>)
    const buf = [];
    while (i < lines.length && !/^\s*$/.test(lines[i]) && !/^\s*```/.test(lines[i]) && !/^(#{1,6})\s/.test(lines[i]) &&
      !listRe.test(lines[i]) && !/^\s*>/.test(lines[i]) && !/^\s*(-{3,}|\*{3,})\s*$/.test(lines[i]) &&
      !(lines[i].includes("|") && i + 1 < lines.length && isTableSep(lines[i + 1])) &&
      !/^\s*<\/?(div|center|table|section)\b[^>]*>\s*$/i.test(lines[i]) && !/^\s*<div[^>]*page-break[^>]*>\s*<\/div>\s*$/i.test(lines[i]) && !/^\s*<p[^>]*>\s*<img\s/i.test(lines[i])) buf.push(lines[i++]);
    const text = buf.map((l) => l.trim()).join("\n");
    const figLines = buf.map((l) => l.trim());
    if (figLines.every((l) => /^\[รูป:/.test(l))) {
      const figs = figLines.map(figure);
      out.push(`<div class="figs">${figs.join("")}</div>`);
      continue;
    }
    const cls = /^\[รูป:/.test(text) ? ' class="fig"' : "";
    out.push(`<p${cls}>${inline(text).replace(/\n/g, "<br>")}</p>`);
  }
  // รูปหน้าจอที่อยู่ติดกัน -> จัดเรียงข้างกัน (ประหยัดหน้า) แถวละไม่เกิน 3 รูป
  const joined = [];
  let row = [];
  const flush = () => { if (row.length) { joined.push(`<div class="shotrow">${row.join("")}</div>`); row = []; } };
  for (const l of out) {
    if (l.startsWith('<figure class="shot">')) { row.push(l); if (row.length === 3) flush(); }
    else if (row.length && l.trim() === "") { /* คั่นว่างระหว่างรูป ไม่ตัดแถว */ }
    else { flush(); joined.push(l); }
  }
  flush();
  return joined.join("\n");
}
function renderList(items) {
  items = items.filter((it) => it.text.trim() !== ""); // ข้อความว่าง ("- " เปล่าๆ) ไม่แสดงจุดลอย
  if (!items.length) return "";
  let html = ""; const stack = [];
  const open = (it) => { const t = it.ordered ? "ol" : "ul"; html += `<${t}>`; stack.push({ indent: it.indent, t }); };
  for (const it of items) {
    while (stack.length && it.indent < stack[stack.length - 1].indent) { html += `</li></${stack.pop().t}>`; }
    if (!stack.length) open(it);
    else if (it.indent > stack[stack.length - 1].indent) open(it);
    else html += "</li>";
    html += /^\[รูป:/.test(it.text) ? `<li class="figli">${`<div class="figs">${figure(it.text.split("<br>")[0])}</div>`}` : `<li>${inline(it.text)}`;
  }
  while (stack.length) html += `</li></${stack.pop().t}>`;
  return html;
}

const fontUrl = (f) => pathToFileURL(path.join(fontDir, f)).href;
const cssBase = `
@font-face { font-family: Sarabun; font-weight: 400; src: url("${fontUrl("Sarabun-Regular.ttf")}"); }
@font-face { font-family: Sarabun; font-weight: 700; src: url("${fontUrl("Sarabun-Bold.ttf")}"); }
@page { size: A4; margin: 25mm 20mm 25mm 30mm; }
html { font-family: Sarabun, sans-serif; font-size: 14pt; line-height: 1.55; color: #111; }
body { margin: 0; }
h1 { font-size: 22pt; text-align: center; page-break-before: always; margin: 0 0 14pt; break-after: avoid-page; }
h2 { font-size: 17pt; margin: 18pt 0 6pt; break-after: avoid-page; break-inside: avoid; }
h3 { font-size: 15pt; margin: 14pt 0 4pt; break-after: avoid-page; break-inside: avoid; }
h4, h5, h6 { font-size: 14pt; margin: 10pt 0 3pt; break-after: avoid-page; break-inside: avoid; }
p { margin: 0 0 8pt; orphans: 2; widows: 2; }
p.fig { border: 1px dashed #8B5E34; background: #F6F6F1; padding: 6pt 8pt; font-size: 12pt; color: #582F0E; }
ul, ol { margin: 0 0 8pt; padding-left: 22pt; }
li { margin: 0 0 2pt; }
code { font-family: Consolas, "Courier New", Sarabun, monospace; font-size: 11.5pt; background: #F1EFE8; padding: 0 2pt; }
pre { font-family: Consolas, "Courier New", Sarabun, monospace; font-size: 10pt; line-height: 1.35; background: #F6F6F1; border: 1px solid #D9D5C7; padding: 6pt 8pt; white-space: pre-wrap; overflow-wrap: anywhere; page-break-inside: auto; margin: 0 0 10pt; }
pre code { font-size: inherit; background: none; padding: 0; }
table { border-collapse: collapse; width: 100%; margin: 0 0 10pt; font-size: 12pt; }
th, td { border: 1px solid #999; padding: 3pt 5pt; vertical-align: top; overflow-wrap: break-word; }
td code, th code { overflow-wrap: anywhere; }
th { background: #E4E8D4; }
tr { page-break-inside: avoid; }
blockquote { margin: 0 0 8pt; padding: 2pt 10pt; border-left: 3px solid #ADC178; color: #333; }
img { max-width: 100%; max-height: 200mm; display: block; margin: 6pt auto; }
.figs { display: flex; flex-wrap: wrap; justify-content: center; gap: 8pt 12pt; margin: 6pt 0 10pt; page-break-inside: avoid; }
li.figli { list-style: none; margin-left: -14pt; }
figure { margin: 0; text-align: center; max-width: 48%; }
div.shotrow { display: flex; gap: 8pt; justify-content: center; align-items: flex-start; page-break-inside: avoid; margin: 8pt 0; }
div.shotrow figure.shot { margin: 0; max-width: 33%; }
figure.shot { max-width: 100%; margin: 8pt auto; page-break-inside: avoid; }
figure.shot img { max-height: 100mm; width: auto; max-width: 100%; }
figure.shot figcaption { font-size: 10pt; }
figure img { max-height: 105mm; width: auto; max-width: 100%; margin: 0 auto; border: 1px solid #ccc; }
figcaption { font-size: 10.5pt; color: #444; margin-top: 2pt; }
.figs > p.fig { width: 100%; margin: 0; }
.tocbox { margin: 0 0 10pt; }
.toc { display: flex; align-items: baseline; gap: 4pt; margin: 0 0 2pt; }
.toc a { color: inherit; text-decoration: none; }
.toc .dots { flex: 1; border-bottom: 1px dotted #888; transform: translateY(-3pt); }
.toc.t1 { font-weight: 700; margin-top: 7pt; }
.toc.t2 { padding-left: 16pt; }
.toc .pg { min-width: 18pt; text-align: right; }
.pb { page-break-after: always; height: 0; }
.pb + h1 { page-break-before: auto; }
body > div:first-child { padding-top: 55mm; }
body > div:first-child h1 { page-break-before: auto; }
`;
const cssCompact = `
@page { size: A4; margin: 20mm 17mm 22mm 25mm; }
html { font-size: 12pt; line-height: 1.55; }
h1, h2, h3, h4, h5, h6 { line-height: 1.7; padding-top: 3pt; }
h1 { font-size: 18pt; margin: 0 0 8pt; } h2 { font-size: 14.5pt; margin: 12pt 0 4pt; } h3 { font-size: 13pt; margin: 9pt 0 3pt; }
h4, h5, h6 { font-size: 12pt; }
p { margin: 0 0 5pt; } li { margin: 0; } ul, ol { margin: 0 0 5pt; }
code { font-size: 10pt; } pre { font-size: 8.5pt; line-height: 1.28; padding: 4pt 6pt; margin: 0 0 7pt; }
table { font-size: 10.5pt; margin: 0 0 7pt; } th, td { padding: 2pt 4pt; }
div.shotrow { gap: 6pt; margin: 4pt 0; }
figure.shot img { max-height: 78mm; } figure img { max-height: 80mm; }
figure.shot figcaption, figcaption { font-size: 9pt; }
body > div:first-child { padding-top: 45mm; }
`;
// Chrome พิมพ์ปลายวรรณยุกต์ของบรรทัดแรกหน้าถัดไปทะลักลงขอบล่างของหน้าก่อน -> ปิดแถบขอบล่างด้วยแถบขาวที่วนซ้ำทุกหน้า (position: fixed)
const bottomMm = compact ? 22 : 25;
const cssMask = `.pagemask { position: fixed; left: -40mm; right: -40mm; bottom: -${bottomMm}mm; height: ${bottomMm + 1.1}mm; background: #fff; z-index: 99999; }`;
const css = cssBase + (compact ? cssCompact : "") + cssMask;
const md = fs.readFileSync(inFile, "utf8");

const htmlPath = path.resolve(outFile).replace(/\.pdf$/i, "") + ".html";
fs.mkdirSync(path.dirname(path.resolve(outFile)), { recursive: true });
const wrap = (body) => `<!DOCTYPE html><html lang="th"><head><meta charset="utf-8"><title>รายงาน MIMI AI</title><style>${css}</style></head><body><div class="pagemask"></div>${body}</body></html>`;

// ---------- Chrome ----------
function findChrome() {
  if (chromeArg) return chromeArg;
  const c = [
    "C:/Program Files/Google/Chrome/Application/chrome.exe",
    "C:/Program Files (x86)/Google/Chrome/Application/chrome.exe",
    "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
  ];
  return c.find((p) => fs.existsSync(p));
}

const chrome = findChrome();
if (!chrome) { console.error("ไม่พบ Chrome/Edge ในเครื่อง (ระบุเองด้วย --chrome <path>)"); process.exit(1); }
const require = createRequire(path.join(here, "..", "package.json"));
const puppeteer = require("puppeteer-core");
const browser = await puppeteer.launch({ executablePath: chrome, headless: true, args: ["--no-sandbox", "--allow-file-access-from-files"] });

// อ่านเลขหน้าของหัวข้อจากโครงร่าง (outline) ของ PDF ที่ Chrome สร้าง
function outlinePages(pdfPath) {
  const raw = fs.readFileSync(pdfPath).toString("latin1");
  const objs = new Map();
  for (const m of raw.matchAll(/(\d+) 0 obj\s*<<([\s\S]*?)>>\s*(?:stream|endobj)/g)) objs.set(m[1], m[2]);
  const cat = [...objs.values()].find((b) => /\/Type \/Catalog/.test(b));
  const rootId = cat && cat.match(/\/Outlines (\d+) 0 R/)?.[1];
  const pagesId = cat && cat.match(/\/Pages (\d+) 0 R/)?.[1];
  if (!rootId || !pagesId) return null;
  const kids = [];
  const walkPages = (id) => {
    const b = objs.get(id) || "";
    const km = b.match(/\/Kids \[([^\]]*)\]/);
    if (!km) { kids.push(id); return; }
    for (const r of km[1].matchAll(/(\d+) 0 R/g)) walkPages(r[1]);
  };
  walkPages(pagesId);
  const out = [];
  const walk = (id) => {
    for (let cur = id; cur; cur = objs.get(cur)?.match(/\/Next (\d+) 0 R/)?.[1]) {
      const b = objs.get(cur) || "";
      const d = b.match(/\/Dest \[(\d+) 0 R/);
      out.push(d ? kids.indexOf(d[1]) + 1 : null);
      const first = b.match(/\/First (\d+) 0 R/)?.[1];
      if (first) walk(first);
    }
  };
  const first = objs.get(rootId)?.match(/\/First (\d+) 0 R/)?.[1];
  if (first) walk(first);
  return out;
}

try {
  // ย่อรูปเป็น JPEG ก่อนฝัง (ลดขนาดไฟล์) เฉพาะรูปที่ผ่านประตูตรวจ
  const want = new Set();
  for (const m of md.matchAll(/<img\s+src="([^"]+)"/g)) { const f = path.resolve(mdDir, decodeURI(m[1])); if (fs.existsSync(f)) want.add(f); }
  for (const m of md.matchAll(/^\s*(?:-\s*)?\[รูป:\s*([^\]]+)\]/gm)) {
    for (const n of m[1].split(/\s[—–-]\s/)[0].split(/\s*,\s*/)) { const f = /\.(png|jpe?g)$/i.test(n.trim()) ? resolveImg(n.trim()) : null; if (f) want.add(f); }
  }
  const comp = await browser.newPage();
  await comp.goto("about:blank");
  let before = 0, after = 0;
  for (const f of want) {
    if (gate(f)) continue;
    const buf = fs.readFileSync(f);
    before += buf.length;
    const uri = await comp.evaluate(async (b64, mime, maxW) => {
      const img = new Image();
      await new Promise((ok, no) => { img.onload = ok; img.onerror = no; img.src = `data:${mime};base64,${b64}`; });
      const sc = Math.min(1, maxW / img.naturalWidth);
      const c = document.createElement("canvas");
      c.width = Math.round(img.naturalWidth * sc); c.height = Math.round(img.naturalHeight * sc);
      const g = c.getContext("2d"); g.fillStyle = "#fff"; g.fillRect(0, 0, c.width, c.height); g.drawImage(img, 0, 0, c.width, c.height);
      return c.toDataURL("image/jpeg", 0.8);
    }, buf.toString("base64"), /\.png$/i.test(f) ? "image/png" : "image/jpeg", 640);
    imgData.set(f, uri);
    after += Math.round(uri.length * 0.75);
  }
  await comp.close();
  console.log(`ย่อรูป ${imgData.size} ไฟล์: ${(before / 1048576).toFixed(1)} MB -> ${(after / 1048576).toFixed(1)} MB`);

  const render = async (tocPages) => {
    heads.length = 0; figFound = 0; figMissing = 0; skipped.length = 0; gateCache.clear();
    const body = convert(md).replace("%%TOC%%", buildToc(tocPages));
    fs.writeFileSync(htmlPath, wrap(body), "utf8");
    if (flags.has("--html-only")) { console.log("HTML:", htmlPath); await browser.close(); process.exit(0); }
    const page = await browser.newPage();
    await page.goto(pathToFileURL(htmlPath).href, { waitUntil: "load", timeout: 120000 });
    await page.evaluate(() => document.fonts.ready);
    await page.pdf({
      path: path.resolve(outFile), format: "A4", printBackground: true, preferCSSPageSize: true, outline: true, tagged: true,
      displayHeaderFooter: true, headerTemplate: "<span></span>",
      footerTemplate: `<div style="width:100%;font-size:10px;text-align:center;color:#555;font-family:sans-serif"><span class="pageNumber"></span></div>`,
    });
    await page.close();
    return outlinePages(path.resolve(outFile));
  };
  let pages = await render(null);
  if (!pages || pages.length !== heads.length) {
    console.log(`คำเตือน: อ่านเลขหน้าจากโครงร่างไม่ครบ (${pages ? pages.length : 0}/${heads.length}) สารบัญจะไม่มีเลขหน้า`);
    pages = null;
    await render(null);
  } else {
    const again = await render(pages);
    const same = again && again.length === pages.length && again.every((v, k) => v === pages[k]);
    if (!same && again) { pages = again; await render(pages); }
    console.log(`สารบัญมีเลขหน้า (${heads.length} หัวข้อ) ${same ? "เลขหน้าเสถียรตั้งแต่รอบแรก" : "คำนวณซ้ำแล้ว"}`);
  }
  fs.writeFileSync(path.resolve(outFile).replace(/\.pdf$/i, "") + ".skipped-images.txt", skipped.join("\n") + "\n", "utf8");
  console.log(`รูปที่แทรกจริง ${figFound} | ยังไม่มีไฟล์ภาพ ${figMissing} | ถูกคัดออก ${new Set(skipped).size}`);
  for (const x of new Set(skipped)) console.log("  คัดออก:", x);
  console.log("PDF:", path.resolve(outFile), (fs.statSync(path.resolve(outFile)).size / 1024 / 1024).toFixed(2) + " MB");
} finally { await browser.close(); }
