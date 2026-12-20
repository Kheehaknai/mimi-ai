# ประกอบคลิปนำเสนอ: ไตเติ้ลเปิด + คลิปอัดหน้าจอ (+ซับ .srt, +เสียงบรรยาย) + ไตเติ้ลปิด -> MP4 1080p
# ใช้ FFmpeg ที่มีในเครื่องเท่านั้น (ไม่ติดตั้งอะไรเพิ่ม) ฟอนต์ไทย: Sarabun ใน assets\video\fonts
# ตัวอย่าง:
#   .\compose-presentation.ps1 -Screen C:\rec\demo.mp4 -Srt C:\rec\demo.srt -Narration C:\rec\voice.m4a `
#       -Title "MIMI AI" -Subtitle "ผู้ช่วยส่วนตัวหลาย agent" -ClosingTitle "ขอบคุณครับ" -ClosingSubtitle "วิชา Flutter"
# ถ้ามีไตเติ้ลที่ HyperFrames เรนเดอร์แล้ว ใช้ -OpeningClip x.mp4 / -ClosingClip y.mp4 แทนการสร้างการ์ดข้อความ
# เวลาในไฟล์ .srt นับจากวินาทีที่ 0 ของ "คลิปอัดหน้าจอ" (ไม่รวมไตเติ้ลเปิด) สคริปต์จะเลื่อนให้เอง
param(
    [Parameter(Mandatory = $true)][string]$Screen,
    [string]$Output,
    [string]$Srt,
    [string]$Narration,          # ไฟล์เสียงแยก (mp3/m4a/wav) ถ้าไม่ใส่ ใช้เสียงในคลิปอัดหน้าจอ (ถ้ามี)
    [string]$Title = 'MIMI AI', [string]$Subtitle = '',
    [string]$ClosingTitle = 'ขอบคุณครับ', [string]$ClosingSubtitle = '',
    [string]$OpeningClip, [string]$ClosingClip,
    [double]$TitleSec = 4,
    [int]$Width = 1920, [int]$Height = 1080,
    [double]$TrimStart = 0,      # ตัดหัวคลิปอัดหน้าจอออกกี่วินาที (เวลาในไฟล์ .srt นับจากจุดที่ตัดแล้ว)
    [double]$TrimEnd = 0,        # ตัดคลิปให้จบที่วินาทีนี้ของไฟล์ต้นฉบับ (0 = ถึงท้ายคลิป)
    [switch]$NoTitles
)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$fontSrc = Join-Path $here '..\assets\video\fonts'
function Fail([string]$m) { Write-Host "ล้มเหลว: $m" -ForegroundColor Red; exit 1 }
foreach ($t in 'ffmpeg', 'ffprobe') { if (-not (Get-Command $t -ErrorAction SilentlyContinue)) { Fail "ไม่พบ $t ใน PATH" } }
if (-not (Test-Path -LiteralPath $Screen)) { Fail "ไม่พบคลิปอัดหน้าจอ: $Screen" }
foreach ($f in $Srt, $Narration, $OpeningClip, $ClosingClip) { if ($f -and -not (Test-Path -LiteralPath $f)) { Fail "ไม่พบไฟล์: $f" } }
if (-not (Test-Path (Join-Path $fontSrc 'Sarabun-Bold.ttf'))) { Fail 'ไม่พบฟอนต์ Sarabun ใน assets\video\fonts' }
$Screen = (Resolve-Path -LiteralPath $Screen).Path
if (-not $Output) { New-Item -ItemType Directory -Force (Join-Path $here 'out') | Out-Null; $Output = Join-Path $here ('out\presentation-{0}.mp4' -f (Get-Date -Format 'HHmmss')) }
$Output = [IO.Path]::GetFullPath($Output)
New-Item -ItemType Directory -Force (Split-Path $Output) | Out-Null

# โฟลเดอร์ทำงานชั่วคราว (ใช้ชื่อไฟล์สั้น เลี่ยงปัญหาเครื่องหมาย : \ ในตัวกรอง subtitles ของ ffmpeg)
$work = Join-Path $env:TEMP ('mimi-compose-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force "$work\fonts" | Out-Null
Copy-Item "$fontSrc\*.ttf" "$work\fonts\"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$vf0 = "scale=${Width}:${Height}:force_original_aspect_ratio=decrease,pad=${Width}:${Height}:(ow-iw)/2:(oh-ih)/2:color=0x373D20,setsar=1,fps=30,format=yuv420p"
$enc = @('-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20', '-threads', '2', '-c:a', 'aac', '-b:a', '160k', '-ar', '48000', '-ac', '2')

function Run-FF([string[]]$a, [string]$what) {
    Push-Location $work
    try {
        $ErrorActionPreference = 'Continue'
        $out = & ffmpeg -hide_banner -loglevel error -y @a 2>&1 | Out-String
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = 'Stop'; Pop-Location }
    if ($code -ne 0) { Fail "ffmpeg ล้มเหลวตอน$what (รหัส $code): $out" }
}
function Sec2Ass([double]$s) { $t = [TimeSpan]::FromSeconds($s); '{0}:{1:00}:{2:00}.{3:00}' -f [int]$t.TotalHours, $t.Minutes, $t.Seconds, [int]($t.Milliseconds / 10) }
function Esc([string]$x) { $x -replace '\\', '/' -replace '[{}]', '' }

# การ์ดข้อความ = พื้นเขียวเข้ม + ซับ ASS (libass จัดรูปตัวอักษรไทยได้ถูกต้อง)
function Make-Card([string]$name, [string]$t1, [string]$t2) {
    $end = Sec2Ass $TitleSec
    $ass = @"
[Script Info]
ScriptType: v4.00+
PlayResX: $Width
PlayResY: $Height
[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: T,Sarabun,100,&H00F1F6F6,&H00F1F6F6,&H00000000,&H00000000,1,0,0,0,100,100,0,0,1,0,0,5,120,120,0,1
Style: S,Sarabun,56,&H0078C1AD,&H0078C1AD,&H00000000,&H00000000,0,0,0,0,100,100,0,0,1,0,0,5,120,120,0,1
[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
Dialogue: 0,0:00:00.00,$end,T,,0,0,0,,{\pos($($Width/2),$($Height/2 - 40))\fad(400,400)}$(Esc $t1)
Dialogue: 0,0:00:00.00,$end,S,,0,0,0,,{\pos($($Width/2),$($Height/2 + 90))\fad(700,400)}$(Esc $t2)
"@
    [IO.File]::WriteAllText("$work\$name.ass", $ass, $utf8)
    Run-FF (@('-f', 'lavfi', '-i', "color=c=0x373D20:s=${Width}x${Height}:r=30:d=$TitleSec",
        '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo', '-t', "$TitleSec", '-shortest',
        '-vf', "ass=$name.ass:fontsdir=fonts,format=yuv420p") + $enc + @("$name.mp4")) "สร้างการ์ด $name"
}
$parts = @()
$offset = 0.0
if (-not $NoTitles) {
    if ($OpeningClip) {
        Copy-Item -LiteralPath $OpeningClip "$work\open_src.mp4"
        Run-FF (@('-i', 'open_src.mp4', '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo', '-map', '0:v:0', '-map', '1:a', '-shortest', '-vf', $vf0) + $enc + @('open.mp4')) 'แปลงไตเติ้ลเปิด'
    } else { Make-Card 'open' $Title $Subtitle }
    $parts += 'open.mp4'
    $offset = [double](& ffprobe -v error -show_entries format=duration -of csv=p=0 "$work\open.mp4")
}

# คลิปหลัก: ปรับ 1080p, เบิร์นซับ, ใส่เสียงบรรยาย
Copy-Item -LiteralPath $Screen "$work\screen_src.mp4"
$vf = $vf0
if ($Srt) {
    Copy-Item -LiteralPath $Srt "$work\sub.srt"
    $style = "FontName=Sarabun,FontSize=22,PrimaryColour=&H00FFFFFF,OutlineColour=&H00202010,BorderStyle=1,Outline=2,Shadow=0,MarginV=48"
    $vf = "$vf0,subtitles=sub.srt:fontsdir=fonts:force_style='$style'"
}
$trim = @()
if ($TrimStart -gt 0) { $trim += @('-ss', $TrimStart.ToString([Globalization.CultureInfo]::InvariantCulture)) }
if ($TrimEnd -gt 0) {
    if ($TrimEnd -le $TrimStart) { Fail '-TrimEnd ต้องมากกว่า -TrimStart' }
    $trim += @('-to', $TrimEnd.ToString([Globalization.CultureInfo]::InvariantCulture))
}
$args = $trim + @('-i', 'screen_src.mp4')
if ($Narration) {
    Copy-Item -LiteralPath $Narration "$work\narr_src$([IO.Path]::GetExtension($Narration))"
    $args += @('-i', (Get-ChildItem $work -Filter 'narr_src.*').Name)
    $args += @('-map', '0:v:0', '-map', '1:a:0', '-shortest')
} else {
    $hasAudio = (& ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$work\screen_src.mp4")
    if ($hasAudio) { $args += @('-map', '0:v:0', '-map', '0:a:0') }
    else { $args += @('-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo', '-map', '0:v:0', '-map', '1:a', '-shortest') }
}
Run-FF ($args + @('-vf', $vf) + $enc + @('main.mp4')) 'ประกอบคลิปหลัก'
$parts += 'main.mp4'

if (-not $NoTitles) {
    if ($ClosingClip) {
        Copy-Item -LiteralPath $ClosingClip "$work\close_src.mp4"
        Run-FF (@('-i', 'close_src.mp4', '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo', '-map', '0:v:0', '-map', '1:a', '-shortest', '-vf', $vf0) + $enc + @('close.mp4')) 'แปลงไตเติ้ลปิด'
    } else { Make-Card 'close' $ClosingTitle $ClosingSubtitle }
    $parts += 'close.mp4'
}

# ต่อไฟล์ (ทุกชิ้นเข้ารหัสสเปกเดียวกันแล้ว จึงใช้ concat แบบ copy ได้)
[IO.File]::WriteAllText("$work\list.txt", (($parts | ForEach-Object { "file '$_'" }) -join "`n"), $utf8)
Run-FF @('-f', 'concat', '-safe', '0', '-i', 'list.txt', '-c', 'copy', '-movflags', '+faststart', 'final.mp4') 'ต่อคลิป'
Copy-Item "$work\final.mp4" $Output -Force
$dur = [double](& ffprobe -v error -show_entries format=duration -of csv=p=0 $Output)
$mb = [math]::Round((Get-Item $Output).Length / 1MB, 1)
Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
Write-Host ("สำเร็จ: {0} ({1}x{2}, ยาว {3:N1} วินาที, {4} MB)" -f $Output, $Width, $Height, $dur, $mb) -ForegroundColor Green
