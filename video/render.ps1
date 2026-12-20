# เรนเดอร์ template วิดีโอ MIMI AI เป็น MP4 บน PC (ใช้ HyperFrames 0.9.95 ในเครื่อง, worker 1 ตัว)
# ตัวอย่าง: .\render.ps1 -Template trip-summary -Data ..\assets\video\templates\trip-summary.example.json
param(
    [Parameter(Mandatory = $true)][ValidateSet('trip-summary', 'food-menu', 'fortune-card')][string]$Template,
    [Parameter(Mandatory = $true)][string]$Data,
    [string]$Output,
    [switch]$ValidateOnly   # ตรวจข้อมูลอย่างเดียว ไม่เรนเดอร์
)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$tplDir = Join-Path $here '..\assets\video\templates'
$fontDir = Join-Path $here '..\assets\video\fonts'
$cli = Join-Path $here 'node_modules\hyperframes\bin\hyperframes.mjs'
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Fail([string]$m) { Write-Host "ผิดพลาด: $m" -ForegroundColor Red; exit 1 }

# 1) ตรวจเครื่องมือ
$nodeCmd = Get-Command node -ErrorAction SilentlyContinue
if (-not $nodeCmd) { Fail 'ไม่พบ Node.js (ต้องการเวอร์ชัน 22 ขึ้นไป)' }
$nodeVer = [version](((& node -v) -replace '^v', '') -replace '-.*$', '')
if ($nodeVer.Major -lt 22) { Fail "Node.js เวอร์ชัน $nodeVer ต่ำเกินไป (ต้องการ >= 22)" }
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) { Fail 'ไม่พบ FFmpeg ใน PATH' }
if (-not (Test-Path $cli)) { Fail "ยังไม่ได้ติดตั้ง HyperFrames: รัน 'npm install' ในโฟลเดอร์ video ก่อน" }

# 2) อ่านและตรวจข้อมูล JSON ตาม schema
if (-not (Test-Path $Data)) { Fail "ไม่พบไฟล์ข้อมูล: $Data" }
$schema = Get-Content (Join-Path $tplDir "$Template.schema.json") -Raw -Encoding UTF8 | ConvertFrom-Json
try { $json = Get-Content $Data -Raw -Encoding UTF8 | ConvertFrom-Json } catch { Fail "ไฟล์ JSON อ่านไม่ได้: $($_.Exception.Message)" }

$errors = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]
function Test-Node($value, $sch, [string]$path) {
    if ($sch.type -eq 'object') {
        if ($value -isnot [System.Management.Automation.PSCustomObject]) { $errors.Add("$path ต้องเป็น object"); return }
        foreach ($r in @($sch.required)) {
            $v = $value.PSObject.Properties[$r]
            if ($null -eq $v -or $null -eq $v.Value -or ($v.Value -is [string] -and $v.Value.Trim() -eq '')) { $errors.Add("ขาดช่อง '$path$r'") }
        }
        foreach ($p in $sch.properties.PSObject.Properties) {
            $v = $value.PSObject.Properties[$p.Name]
            if ($null -ne $v -and $null -ne $v.Value) { Test-Node $v.Value $p.Value "$path$($p.Name)." }
        }
    } elseif ($sch.type -eq 'array') {
        $items = @($value)
        $name = $path.TrimEnd('.')
        if ($sch.minItems -and $items.Count -lt $sch.minItems) { $errors.Add("'$name' ต้องมีอย่างน้อย $($sch.minItems) รายการ (พบ $($items.Count))") }
        if ($sch.maxItems -and $items.Count -gt $sch.maxItems) { $errors.Add("'$name' มีได้ไม่เกิน $($sch.maxItems) รายการ (พบ $($items.Count))") }
        $i = 0
        foreach ($it in $items) { Test-Node $it $sch.items "$name[$i]."; $i++ }
    } elseif ($sch.type -eq 'string') {
        $name = $path.TrimEnd('.')
        if ($value -isnot [string]) { $errors.Add("'$name' ต้องเป็นข้อความ (string)"); return }
        $len = $value.Length
        $hard = $sch.'x-hardMax'
        if ($hard -and $len -gt $hard) { $errors.Add("'$name' ยาว $len ตัวอักษร เกินที่ยอมรับ ($hard) กรุณาย่อข้อความ") }
        elseif ($sch.pattern -and $value -notmatch $sch.pattern) { $warnings.Add("'$name' รูปแบบไม่ถูกต้อง ('$value') จะใช้ค่าเริ่มต้นแทน") }
        elseif ($sch.maxLength -and $len -gt $sch.maxLength) { $warnings.Add("'$name' ยาว $len ตัวอักษร (แนะนำไม่เกิน $($sch.maxLength)) ตัวอักษรอาจถูกย่อขนาดหรือตัดท้ายด้วย ...") }
    }
}
Test-Node $json $schema ''
if ($errors.Count -gt 0) {
    Write-Host "ข้อมูลไม่ครบหรือไม่ถูกต้องสำหรับ template '$Template':" -ForegroundColor Red
    $errors | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    Write-Host "ดูช่องที่ต้องมีใน assets\video\templates\$Template.schema.json" -ForegroundColor Yellow
    exit 1
}

if ($warnings.Count -gt 0) {
    Write-Host 'คำเตือน: ข้อความบางช่องยาวเกินที่แนะนำ (ยังเรนเดอร์ต่อ):' -ForegroundColor Yellow
    $warnings | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
}

if ($ValidateOnly) { Write-Host 'ตรวจข้อมูลผ่าน (ไม่เรนเดอร์ เพราะใช้ -ValidateOnly)' -ForegroundColor Green; exit 0 }

# 3) สร้างโฟลเดอร์ชั่วคราว แทรกข้อมูลลง template
$work = Join-Path $here ".render-tmp\$Template"
if (Test-Path $work) { Remove-Item $work -Recurse -Force }
New-Item -ItemType Directory -Path (Join-Path $work 'fonts') -Force | Out-Null
Copy-Item (Join-Path $fontDir '*') (Join-Path $work 'fonts') -Include '*.ttf'
$compact = ($json | ConvertTo-Json -Depth 10 -Compress).Replace('<', '<')
# คำทับศัพท์ที่ตัวตัดคำของ Chrome ไม่รู้จัก (เช่น ชิลล์) จะถูกตัดกลางคำ -> ใส่ word-joiner (U+2060) คั่นตัวอักษรเพื่อห้ามตัด
foreach ($w in @('ชิลล์', 'คาเฟ่', 'ฟิวชั่น', 'บุฟเฟต์', 'ซีฟู้ด', 'สตรีทฟู้ด', 'ออนเซ็น', 'รีสอร์ท', 'โฮมสเตย์')) {
    $joined = (($w.ToCharArray() | ForEach-Object { [string]$_ }) -join '\u2060')
    $compact = $compact.Replace($w, $joined)
}
$html = [IO.File]::ReadAllText((Join-Path $tplDir "$Template.html"), $utf8)
$rx = [regex]::new('(<script id="mimi-data" type="application/json">)(.*?)(</script>)', 'Singleline')
if (-not $rx.IsMatch($html)) { Fail 'template ไม่มี <script id="mimi-data">' }
$html = $rx.Replace($html, { param($m) $m.Groups[1].Value + $compact + $m.Groups[3].Value }, 1)
$html = $html.Replace('../fonts/', 'fonts/')
if ($Template -eq 'trip-summary') {
    # ความยาวขึ้นกับจำนวนฉาก (สูตรเดียวกับใน template)
    $dur = [math]::Max(16, 7 + 2.2 * @($json.scenes).Count)
    $html = $html.Replace('data-duration="16"', ('data-duration="' + $dur.ToString([Globalization.CultureInfo]::InvariantCulture) + '"'))
}
[IO.File]::WriteAllText((Join-Path $work 'index.html'), $html, $utf8)

# 4) เรนเดอร์ (worker 1 ตัว ไม่ใช้ cloud)
if (-not $Output) {
    $outDir = Join-Path $here 'out'
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
    $Output = Join-Path $outDir ("$Template-" + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.mp4')
}
$Output = [IO.Path]::GetFullPath($Output)
$free = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB, 1)
Write-Host "RAM ว่าง: $free GB | เรนเดอร์ '$Template' -> $Output"
if ($free -lt 3) { Write-Host 'คำเตือน: RAM ว่างน้อยกว่า 3 GB การเรนเดอร์อาจล้มเหลว' -ForegroundColor Yellow }
$sw = [Diagnostics.Stopwatch]::StartNew()
Push-Location $work
$ErrorActionPreference = 'Continue'   # node เขียน log ลง stderr ไม่ถือเป็นข้อผิดพลาด
try { & node $cli render . -o $Output -w 1; $code = $LASTEXITCODE } finally { Pop-Location }
$sw.Stop()
if ($code -ne 0 -or -not (Test-Path $Output)) { Fail "เรนเดอร์ไม่สำเร็จ (exit code $code)" }
$mb = [math]::Round((Get-Item $Output).Length / 1MB, 2)
Write-Host ("เสร็จสิ้น: {0} ({1} MB) ใช้เวลา {2:N1} วินาที" -f $Output, $mb, $sw.Elapsed.TotalSeconds) -ForegroundColor Green
