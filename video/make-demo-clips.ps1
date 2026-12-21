# เรนเดอร์ template ทั้ง 3 แบบจากไฟล์ตัวอย่าง JSON ในคำสั่งเดียว (ทีละคลิป worker 1 ตัว ตรวจ RAM ระหว่างทาง)
# ตัวอย่าง: .\make-demo-clips.ps1            (ผลลัพธ์ใน video\out\demo\)
param(
    [string]$OutDir,
    [string]$DataDir,             # ถ้าระบุ: เรนเดอร์ทุกไฟล์ <template>.<ชื่อ>.json ในโฟลเดอร์นี้ (แทนไฟล์ example)
    [double]$MinFreeGB = 2.5,     # RAM ว่างขั้นต่ำก่อนเริ่มแต่ละคลิป (รอสูงสุด ~2 นาที)
    [int]$WaitRamMin = 10,       # รอ RAM ว่างถึงเกณฑ์ได้นานสุดกี่นาทีต่อคลิป
    [double]$AbortBelowGB = 0.8,  # หยุดเรนเดอร์ทันทีถ้า RAM ว่างต่ำกว่านี้ระหว่างรัน
    [string]$LockFile,            # (ทางเลือก) ไฟล์ล็อกงานหนักของทีม เช่น ...\locks\heavy.lock: ถ้ามีคนถืออยู่จะรอ ไม่มีจะสร้างและลบเมื่อจบ
    [int]$LockWaitMin = 40
)
$here = $PSScriptRoot
if (-not $OutDir) { $OutDir = Join-Path $here 'out\demo' }
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$tplDir = Join-Path $here '..\assets\video\templates'
$jobs = @()
if ($DataDir) {
    foreach ($f in (Get-ChildItem (Join-Path $DataDir '*.json') | Sort-Object Name)) {
        $jobs += [pscustomobject]@{ Label = $f.BaseName; Template = $f.BaseName.Split('.')[0]; Data = $f.FullName }
    }
} else {
    foreach ($n in 'trip-summary', 'food-menu', 'fortune-card') {
        $jobs += [pscustomobject]@{ Label = "$n-demo"; Template = $n; Data = (Join-Path $tplDir "$n.example.json") }
    }
}
$results = @()
$all = [Diagnostics.Stopwatch]::StartNew()

function Get-FreeGB { (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB }

$haveLock = $false
if ($LockFile) {
    $deadline = (Get-Date).AddMinutes($LockWaitMin)
    while ((Test-Path $LockFile) -and (Get-Date) -lt $deadline) {
        $age = ((Get-Date) - (Get-Item $LockFile).LastWriteTime).TotalMinutes
        if ($age -gt 45) { Write-Host "ล็อกเก่า $([int]$age) นาที (น่าจะค้าง) — เลน A เท่านั้นที่ลบได้ ยังรอ..." -ForegroundColor Yellow }
        else { Write-Host ('มีงานหนักอื่นถือล็อกอยู่ ({0}) รอ...' -f (Get-Content $LockFile -ErrorAction SilentlyContinue | Select-Object -First 1)) -ForegroundColor Yellow }
        Start-Sleep 30
    }
    if (Test-Path $LockFile) { Write-Host 'รอล็อกไม่ได้ ยกเลิก' -ForegroundColor Red; exit 2 }
    Set-Content $LockFile ('lane F {0} render demo clips' -f (Get-Date -Format 'HH:mm')) -Encoding UTF8
    $haveLock = $true
}
try {
foreach ($job in $jobs) {
    $n = $job.Label
    $out = Join-Path $OutDir "$n.mp4"
    for ($w = 0; $w -lt ($WaitRamMin * 7) -and (Get-FreeGB) -lt $MinFreeGB; $w++) {
        if ($w -eq 0) { Write-Host ("RAM ว่าง {0:N1} GB ต่ำกว่า {1} GB รอสักครู่ (ปิด emulator/build จะช่วยได้)..." -f (Get-FreeGB), $MinFreeGB) -ForegroundColor Yellow }
        Start-Sleep 8
    }
    if ((Get-FreeGB) -lt $MinFreeGB) { $results += [pscustomobject]@{ Template = $n; Result = 'ข้าม (RAM ไม่พอ)'; Seconds = '-'; Size = '-'; FreeStartGB = '-'; MinFreeGB = '-' }; continue }

    if (Test-Path $out) { Remove-Item $out -Force }   # กันไฟล์เก่าถูกนับว่าเป็นผลรอบนี้
    $log = Join-Path $env:TEMP "mimi-render-$n.log"
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $p = Start-Process powershell -PassThru -WindowStyle Hidden -RedirectStandardOutput $log -RedirectStandardError "$log.err" -ArgumentList @(
        '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $here 'render.ps1'),
        '-Template', $job.Template, '-Data', $job.Data, '-Output', $out)
    $null = $p.Handle   # ต้องจับ handle ไว้ ไม่งั้น ExitCode ว่างเมื่อใช้ -PassThru
    $aborted = $false
    $freeStart = Get-FreeGB; $minFree = $freeStart
    while (-not $p.HasExited) {
        $fg = Get-FreeGB; if ($fg -lt $minFree) { $minFree = $fg }
        if ($fg -lt $AbortBelowGB) { taskkill /T /F /PID $p.Id | Out-Null; $aborted = $true; break }
        Start-Sleep -Milliseconds 1500
    }
    if (-not $aborted) { $p.WaitForExit() }
    $sw.Stop()
    if ($aborted) { $res = 'หยุด (RAM ต่ำกว่า ' + $AbortBelowGB + ' GB)' }
    elseif ($p.ExitCode -eq 0 -and (Test-Path $out)) { $res = 'สำเร็จ' }
    else { $res = "ล้มเหลว (exit $($p.ExitCode)) ดู $log" }
    $mb = if (Test-Path $out) { '{0:N2} MB' -f ((Get-Item $out).Length / 1MB) } else { '-' }
    Write-Host ("{0}: {1} ({2:N1} วินาที, {3})" -f $n, $res, $sw.Elapsed.TotalSeconds, $mb)
    $results += [pscustomobject]@{ Template = $n; Result = $res; Seconds = [math]::Round($sw.Elapsed.TotalSeconds, 1); Size = $mb; FreeStartGB = [math]::Round($freeStart, 2); MinFreeGB = [math]::Round($minFree, 2) }
}
} finally {
    if ($haveLock -and (Test-Path $LockFile)) { Remove-Item $LockFile -Force }
}
$all.Stop()
Write-Host ''
$results | Format-Table -AutoSize
Write-Host ("รวมเวลา {0:N1} วินาที | ผลลัพธ์: {1}" -f $all.Elapsed.TotalSeconds, $OutDir)
if (@($results | Where-Object { $_.Result -ne 'สำเร็จ' }).Count -gt 0) { exit 1 }
