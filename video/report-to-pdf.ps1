# แปลงรายงาน Markdown เป็น PDF "รายงานขั้นตอนการพัฒนา_6601111.pdf" (Chrome headless + ฟอนต์ Sarabun ของโปรเจกต์)
# ตัวอย่าง: .\report-to-pdf.ps1
#           .\report-to-pdf.ps1 -Md "D:\...\report\MIMI_AI_report.md" -Output C:\out\รายงาน.pdf
# ไม่ต้องติดตั้งอะไรเพิ่ม: ใช้ Node.js + puppeteer-core ที่มากับ HyperFrames + Chrome (หรือ Edge) ที่มีในเครื่อง
param(
    [string]$Md,
    [string]$Output,
    [string]$Chrome,          # ระบุ path chrome.exe/msedge.exe เองถ้าหาไม่เจอ
    [switch]$Compact,         # จัดหน้าแน่นขึ้น (ฟอนต์ 12pt) เพื่อให้เล่มสั้นลง
    [string]$MinImageTime,    # ภาพ checkpoint1 ที่เก่ากว่าเวลานี้ (ISO) จะถูกคัดออก ค่าเริ่มต้น 2026-12-20T19:49+07:00
    [switch]$HtmlOnly,        # แค่สร้าง HTML ไว้ตรวจ ไม่พิมพ์ PDF
    [string]$LockFile,        # ถ้าระบุ จะรอ/ถือ heavy.lock ระหว่างพิมพ์
    [double]$MinFreeGB = 1.5
)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
function Fail([string]$m) { Write-Host "ล้มเหลว: $m" -ForegroundColor Red; exit 1 }
if (-not (Get-Command node -ErrorAction SilentlyContinue)) { Fail 'ไม่พบ Node.js' }
if (-not (Test-Path (Join-Path $here 'node_modules\puppeteer-core'))) { Fail "ไม่พบ puppeteer-core: รัน 'npm install' ในโฟลเดอร์ video ก่อน" }
if (-not $Md) {
    $cand = [IO.Path]::GetFullPath((Join-Path $here '..\..\..\Change Planning\report\MIMI_AI_report.md'))
    if (Test-Path -LiteralPath $cand) { $Md = $cand } else { Fail 'ระบุไฟล์รายงานด้วย -Md <path>\MIMI_AI_report.md' }
}
if (-not (Test-Path -LiteralPath $Md)) { Fail "ไม่พบไฟล์: $Md" }
if (-not $Output) { $Output = Join-Path $here ('out\report\' + 'รายงานขั้นตอนการพัฒนา_6601111.pdf') }
$Output = [IO.Path]::GetFullPath($Output)

$haveLock = $false
if ($LockFile -and -not $HtmlOnly) {
    $dl = (Get-Date).AddMinutes(30)
    while ((Test-Path $LockFile) -and (Get-Date) -lt $dl) { Write-Host 'รอ heavy.lock...'; Start-Sleep 20 }
    if (Test-Path $LockFile) { Fail 'heavy.lock ยังถูกถืออยู่' }
    Set-Content $LockFile ('lane F {0} report-to-pdf' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')) -Encoding UTF8
    $haveLock = $true
}
try {
    if (-not $HtmlOnly) {
        for ($i = 0; $i -lt 30 -and ((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB) -lt $MinFreeGB; $i++) {
            if ($i -eq 0) { Write-Host "RAM ว่างต่ำกว่า $MinFreeGB GB รอสักครู่..." -ForegroundColor Yellow }
            Start-Sleep 10
        }
    }
    $a = @((Join-Path $here 'tools\md-to-pdf.mjs'), $Md, $Output)
    if ($HtmlOnly) { $a += '--html-only' }
    if ($Chrome) { $a += @('--chrome', $Chrome) }
    if ($Compact) { $a += '--compact' }
    if ($MinImageTime) { $a += @('--min-image-time', $MinImageTime) }
    $sw = [Diagnostics.Stopwatch]::StartNew()
    Push-Location $here
    try { & node @a; $code = $LASTEXITCODE } finally { Pop-Location }
    if ($code -ne 0) { Fail "แปลงไม่สำเร็จ (exit $code)" }
    if (-not $HtmlOnly) {
        if (-not (Test-Path -LiteralPath $Output) -or (Get-Item -LiteralPath $Output).Length -lt 20000) { Fail 'ไม่พบไฟล์ PDF ที่สมบูรณ์' }
        Write-Host ("สำเร็จ: {0} ({1:N2} MB, {2:N1} วินาที)" -f $Output, ((Get-Item -LiteralPath $Output).Length / 1MB), $sw.Elapsed.TotalSeconds) -ForegroundColor Green
    }
} finally { if ($haveLock -and (Test-Path $LockFile)) { Remove-Item $LockFile -Force } }
