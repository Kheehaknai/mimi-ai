# เรนเดอร์ MP4 จากไฟล์ JSON ที่ agent สร้างให้ (ตรวจข้อมูลก่อน แล้วเรนเดอร์ แล้วสรุปผลเป็นภาษาไทย)
# ตัวอย่าง: .\render-from-json.ps1 C:\path\data.json
#           .\render-from-json.ps1 data.json -Template fortune-card -Output out\my.mp4
# เดาชนิด template จากช่องใน JSON: scenes=trip-summary / ingredients=food-menu / prediction=fortune-card
param(
    [Parameter(Mandatory = $true, Position = 0)][string]$Json,
    [ValidateSet('trip-summary', 'food-menu', 'fortune-card')][string]$Template,
    [string]$Output
)
$here = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
function Done([bool]$ok, [string]$msg) {
    if ($ok) { Write-Host "สำเร็จ: $msg" -ForegroundColor Green; exit 0 }
    Write-Host "ล้มเหลว: $msg" -ForegroundColor Red; exit 1
}

if (-not (Test-Path -LiteralPath $Json)) { Done $false "ไม่พบไฟล์ JSON: $Json" }
$Json = (Resolve-Path -LiteralPath $Json).Path
try { $obj = Get-Content -LiteralPath $Json -Raw -Encoding UTF8 | ConvertFrom-Json }
catch { Done $false "ไฟล์ JSON อ่านไม่ได้ (วงเล็บ/เครื่องหมายคำพูดผิด?): $($_.Exception.Message)" }

# ถ้า agent ใส่ชื่อ template มาในไฟล์ ("template": "...") ให้ใช้ แต่ -Template ที่พิมพ์เองมาก่อน
if (-not $Template) {
    $names = @($obj.PSObject.Properties.Name)
    if ($names -contains 'template' -and $obj.template -in @('trip-summary', 'food-menu', 'fortune-card')) { $Template = $obj.template }
    elseif ($names -contains 'scenes') { $Template = 'trip-summary' }
    elseif ($names -contains 'ingredients') { $Template = 'food-menu' }
    elseif ($names -contains 'prediction') { $Template = 'fortune-card' }
    else { Done $false "เดาชนิด template ไม่ได้ (ไม่มีช่อง scenes / ingredients / prediction) ระบุเองด้วย -Template trip-summary|food-menu|fortune-card" }
    Write-Host "เดา template จากข้อมูล: $Template"
}

# ตรวจข้อมูลก่อน (ข้อความจาก render.ps1 แสดงตามจริง)
$ps = (Get-Process -Id $PID).Path
& $ps -NoProfile -ExecutionPolicy Bypass -File (Join-Path $here 'render.ps1') -Template $Template -Data $Json -ValidateOnly
if ($LASTEXITCODE -ne 0) { Done $false "ข้อมูลไม่ผ่านการตรวจ (ดูข้อความสีแดงด้านบน แก้ JSON แล้วรันใหม่)" }

# เรนเดอร์
if (-not $Output) {
    New-Item -ItemType Directory -Force (Join-Path $here 'out') | Out-Null
    $base = [IO.Path]::GetFileNameWithoutExtension($Json)
    $Output = Join-Path $here ("out\{0}-{1}-{2}.mp4" -f $Template, $base, (Get-Date -Format 'HHmmss'))
}
$sw = [Diagnostics.Stopwatch]::StartNew()
& $ps -NoProfile -ExecutionPolicy Bypass -File (Join-Path $here 'render.ps1') -Template $Template -Data $Json -Output $Output
$code = $LASTEXITCODE
$sw.Stop()
if ($code -ne 0) { Done $false "เรนเดอร์ไม่สำเร็จ (รหัส $code) ดูข้อความด้านบน ปัญหาที่พบบ่อยดู DEMO-HOWTO.md" }
if (-not (Test-Path -LiteralPath $Output) -or (Get-Item -LiteralPath $Output).Length -lt 10000) { Done $false "คำสั่งจบแล้วแต่ไม่พบไฟล์ MP4 ที่สมบูรณ์: $Output" }
$mb = [math]::Round((Get-Item -LiteralPath $Output).Length / 1MB, 1)
Done $true ("{0} ({1} MB, ใช้เวลา {2} วินาที) -> {3}" -f $Template, $mb, [int]$sw.Elapsed.TotalSeconds, $Output)
