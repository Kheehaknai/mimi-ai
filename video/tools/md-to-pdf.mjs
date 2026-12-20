// แปลงรายงาน Markdown เป็น PDF: Markdown -> HTML (ตัวแปลงเล็กๆ ในไฟล์นี้ ไม่ต้องติดตั้งแพ็กเกจเพิ่ม)
// -> Chrome headless (puppeteer-core ที่มากับ HyperFrames) พิมพ์เป็น PDF ฟอนต์ Sarabun (assets/video/fonts)
// ใช้: node tools/md-to-pdf.mjs <input.md> <output.pdf> [--html-only] [--chrome <path>]
import fs from "node:fs";
import path from "node:path";
import { pathToFileURL, fileURLToPath } from "node:url";
import { createRequire } from "node:module";

const args = process.argv.slice(2);
const flags = new Set(args.filter((a) => a.startsWith("--")));
const chromeIdx = args.indexOf("--chrome");
const chromeArg = chromeIdx >= 0 ? args[chromeIdx + 1] : null;
const pos = args.filter((a, i) => !a.startsWith("--") && !(chromeIdx >= 0 && i === chromeIdx + 1));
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


// [รูป: path — คำอธิบาย] -> ถ้าพบไฟล์ภาพจริงให้แทรกรูป ถ้าไม่พบแสดงกรอบประ (บอกว่ายังขาดภาพ)
const assetRoots = [mdDir, path.resolve(mdDir, ".."), path.resolve(mdDir, "..", "..", "source"), path.resolve(mdDir, "..", "..", "wt", "lane-f")];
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
    const roots = assetRoots.concat(path.resolve(mdDir, "..", "checkpoint1", "screens"));
    const file = roots.map((r) => path.resolve(r, rel)).find((f) => fs.existsSync(f) && fs.statSync(f).isFile());
    if (file) found.push(file);
  }
  if (found.length && found.length === names.length) {
    figFound += found.length;
    return found.map((f, n) => `<figure><img src="${pathToFileURL(f).href}" alt="">${n === found.length - 1 ? `<figcaption>${inline(cap || filesPart)}</figcaption>` : ""}</figure>`).join("");
  }
  figMissing++;
  return `<p class="fig">${inline(line)}</p>`;
}

// ---------- block ----------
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
      if (fs.existsSync(f)) {
        figFound++;
        out.push(`<figure class="shot"><img src="${pathToFileURL(f).href}" style="width:${Math.min(+pim[2] || 220, 300)}px"><figcaption>${inline(pim[3].trim())}</figcaption></figure>`);
      } else { figMissing++; out.push(`<p class="fig">${inline(`[รูป: ไม่พบไฟล์ ${pim[1]}]`)}</p>`); }
      i++; continue;
    }
    // raw html block line (เช่น <div style=...> ... </div>)
    if (/^\s*<\/?(div|center|span|p|img|hr|br|table|section)\b[^>]*>\s*$/i.test(line)) { out.push(line); i++; continue; }
    // heading
    const h = line.match(/^(#{1,6})\s+(.*?)\s*#*\s*$/);
    if (h) { const n = h[1].length; out.push(`<h${n}>${inline(h[2])}</h${n}>`); i++; continue; }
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
      !/^\s*<\/?(div|center|table|section)\b[^>]*>\s*$/i.test(lines[i])) buf.push(lines[i++]);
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
const css = `
@font-face { font-family: Sarabun; font-weight: 400; src: url("${fontUrl("Sarabun-Regular.ttf")}"); }
@font-face { font-family: Sarabun; font-weight: 700; src: url("${fontUrl("Sarabun-Bold.ttf")}"); }
@page { size: A4; margin: 25mm 20mm 25mm 30mm; }
html { font-family: Sarabun, sans-serif; font-size: 14pt; line-height: 1.55; color: #111; }
body { margin: 0; }
h1 { font-size: 22pt; text-align: center; page-break-before: always; margin: 0 0 14pt; }
h2 { font-size: 17pt; margin: 18pt 0 6pt; page-break-after: avoid; }
h3 { font-size: 15pt; margin: 14pt 0 4pt; page-break-after: avoid; }
h4, h5, h6 { font-size: 14pt; margin: 10pt 0 3pt; page-break-after: avoid; }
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
.pb { page-break-after: always; height: 0; }
.pb + h1 { page-break-before: auto; }
body > div:first-child { padding-top: 55mm; }
body > div:first-child h1 { page-break-before: auto; }
`;
const md = fs.readFileSync(inFile, "utf8");
const body = convert(md);
const html = `<!DOCTYPE html><html lang="th"><head><meta charset="utf-8"><title>รายงาน MIMI AI</title><style>${css}</style></head><body>${body}</body></html>`;

const htmlPath = path.resolve(outFile).replace(/\.pdf$/i, "") + ".html";
fs.mkdirSync(path.dirname(path.resolve(outFile)), { recursive: true });
fs.writeFileSync(htmlPath, html, "utf8");
if (flags.has("--html-only")) { console.log("HTML:", htmlPath); process.exit(0); }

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
try {
  const page = await browser.newPage();
  await page.goto(pathToFileURL(htmlPath).href, { waitUntil: "load", timeout: 120000 });
  await page.evaluate(() => document.fonts.ready);
  await page.pdf({
    path: path.resolve(outFile), format: "A4", printBackground: true, preferCSSPageSize: true,
    displayHeaderFooter: true, headerTemplate: "<span></span>",
    footerTemplate: `<div style="width:100%;font-size:10px;text-align:center;color:#555;font-family:sans-serif"><span class="pageNumber"></span></div>`,
  });
  console.log(`รูปที่แทรกจริง ${figFound} | ยังไม่มีไฟล์ภาพ ${figMissing}`);
  console.log("PDF:", path.resolve(outFile), (fs.statSync(path.resolve(outFile)).size / 1024 / 1024).toFixed(2) + " MB");
} finally { await browser.close(); }
