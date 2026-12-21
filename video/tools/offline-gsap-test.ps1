# ทดสอบว่าเรนเดอร์ใช้ GSAP ที่มากับแพ็กเกจโดยไม่ออกอินเทอร์เน็ต (ไม่ปิด Wi-Fi)
#  A) trip-summary ปกติ (ใช้ URL gsap@3.15.0) ภายใต้การบล็อก CDN  -> ควรเรนเดอร์สำเร็จ
#  B) ตัวควบคุม: เติม ?nocache=<สุ่ม> ท้าย URL (ชื่อไฟล์ไม่ตรงรายการที่ดัก คำขอจึงต้องออกเครือข่ายและไม่เคยอยู่ในแคช) ภายใต้การบล็อกเดียวกัน -> ควรล้มเหลว (พิสูจน์ว่าการบล็อกได้ผลจริง)
param([string]$OutDir)
$ErrorActionPreference = 'Stop'
$here = Split-Path $PSScriptRoot -Parent
if (-not $OutDir) { $OutDir = Join-Path $here 'out\offline-test' }
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$preload = 'file:///' + ((Join-Path $PSScriptRoot 'block-cdn-preload.mjs') -replace '\\', '/')
$cli = Join-Path $here 'node_modules\hyperframes\bin\hyperframes.mjs'
$env:NODE_OPTIONS = "--import $preload"
try {
    Write-Host '=== A) gsap@3.15.0 + บล็อก cdn.jsdelivr.net ===' -ForegroundColor Cyan
    $a = Join-Path $OutDir 'A-pinned-offline.mp4'
    if (Test-Path $a) { Remove-Item $a -Force }
    & (Join-Path $here 'render.ps1') -Template trip-summary -Data (Join-Path $here '..\assets\video\templates\trip-summary.example.json') -Output $a
    $okA = (Test-Path $a)
    Write-Host ("A: {0}" -f $(if ($okA) { 'เรนเดอร์สำเร็จ' } else { 'ล้มเหลว' }))

    Write-Host '=== B) ตัวควบคุม gsap.min.js?nocache=... + บล็อก cdn.jsdelivr.net ===' -ForegroundColor Cyan
    $work = Join-Path $here '.render-tmp\control'
    if (Test-Path $work) { Remove-Item $work -Recurse -Force }
    Copy-Item (Join-Path $here '.render-tmp\trip-summary') $work -Recurse
    $idx = Join-Path $work 'index.html'
    $h = [IO.File]::ReadAllText($idx)
    if (-not $h.Contains('gsap@3.15.0/dist/gsap.min.js')) { throw 'ไม่พบ URL gsap@3.15.0 ใน index.html' }
    [IO.File]::WriteAllText($idx, $h.Replace('gsap@3.15.0/dist/gsap.min.js', ('gsap@3.15.0/dist/gsap.min.js?nocache=' + [guid]::NewGuid().ToString('N'))), (New-Object Text.UTF8Encoding($false)))
    $b = Join-Path $OutDir 'B-control-offline.mp4'
    if (Test-Path $b) { Remove-Item $b -Force }
    $ErrorActionPreference = 'Continue'
    Push-Location $work
    try { & node $cli render . -o $b -w 1 2>&1 | Select-Object -Last 8; $codeB = $LASTEXITCODE } finally { Pop-Location }
    Write-Host ("B: exit={0} ไฟล์={1}" -f $codeB, (Test-Path $b))
    if (Test-Path $b) { Write-Host ('ขนาดไฟล์ A={0} B={1} ไบต์ (เท่ากันแปลว่าเนื้อหาเหมือนกัน ควรเทียบเฟรมด้วย)' -f (Get-Item $a).Length, (Get-Item $b).Length) }
    Write-Host ''
    Write-Host ("สรุป: A={0}  B(ควบคุม, ควรล้มเหลว)={1}" -f $(if ($okA) { 'ผ่าน' } else { 'ไม่ผ่าน' }), $(if ($codeB -ne 0 -or -not (Test-Path $b)) { 'ล้มเหลวตามคาด' } else { 'สำเร็จ (การบล็อกอาจไม่ได้ผล!)' }))
} finally { Remove-Item Env:NODE_OPTIONS -ErrorAction SilentlyContinue }
