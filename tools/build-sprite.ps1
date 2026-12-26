# 离线合成 Smilies 10x6 高清 CSS 雪碧图（严格按 Plugin.php 中 $smiliestrans 顺序）
$ErrorActionPreference = 'Stop'

$pluginDir = Split-Path -Parent $PSScriptRoot
$pluginPhp = Join-Path $pluginDir 'Plugin.php'
$paopaoDir = Join-Path $pluginDir 'paopao'
$tmpPng = Join-Path $env:TEMP 'smilies-sprite-2x.png'
$outWebp = Join-Path $paopaoDir 'sprite@2x.webp'

$phpContent = [System.IO.File]::ReadAllText($pluginPhp, [System.Text.Encoding]::UTF8)
$blockMatch = [regex]::Match($phpContent, '\$smiliestrans\s*=\s*array\(([\s\S]*?)\);')
if (-not $blockMatch.Success) {
    throw 'Could not find $smiliestrans in Plugin.php'
}

$matches = [regex]::Matches($blockMatch.Groups[1].Value, '''[^'']+''\s*=>\s*''([^'']+)''')
$files = New-Object System.Collections.Generic.List[string]
foreach ($m in $matches) {
    $name = $m.Groups[1].Value
    if (-not $files.Contains($name)) {
        $files.Add($name)
    }
}

if ($files.Count -eq 0) {
    throw 'No smilies entries parsed from Plugin.php'
}

$cols = 10
$rows = [int][Math]::Ceiling($files.Count / $cols)
$cell = 60
$width = $cols * $cell
$height = $rows * $cell

Add-Type -AssemblyName System.Drawing
$canvas = New-Object System.Drawing.Bitmap($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($canvas)
$g.Clear([System.Drawing.Color]::Transparent)
$g.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceOver
$g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality

try {
    for ($i = 0; $i -lt $files.Count; $i++) {
        $filePath = Join-Path $paopaoDir $files[$i]
        if (-not (Test-Path $filePath)) {
            throw "Missing smilie image: $filePath"
        }
        $img = [System.Drawing.Image]::FromFile($filePath)
        try {
            $col = $i % $cols
            $row = [int][Math]::Floor($i / $cols)
            $g.DrawImage($img, $col * $cell, $row * $cell, $cell, $cell)
        } finally {
            $img.Dispose()
        }
    }
    $canvas.Save($tmpPng, [System.Drawing.Imaging.ImageFormat]::Png)
} finally {
    $g.Dispose()
    $canvas.Dispose()
}

& ffmpeg -y -loglevel error -i $tmpPng -c:v libwebp -quality 90 -compression_level 6 $outWebp
if ($LASTEXITCODE -ne 0) {
    throw "ffmpeg failed with exit code $LASTEXITCODE"
}

$pngLen = (Get-Item $tmpPng).Length
$webpLen = (Get-Item $outWebp).Length
Remove-Item $tmpPng -Force -ErrorAction SilentlyContinue

Write-Output "Generated $outWebp ($($files.Count) icons, ${cols}x${rows}, ${width}x${height}px): PNG=$pngLen B -> WebP=$webpLen B ($([Math]::Round($webpLen/1024,1)) KB)"
