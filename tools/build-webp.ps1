# 将 paopao/*.png（非 @2x 的 60 张行内表情）批量转换为同名 WebP（保留透明通道）
$ErrorActionPreference = 'Stop'

$pluginDir = Split-Path -Parent $PSScriptRoot
$paopaoDir = Join-Path $pluginDir 'paopao'

$pngFiles = Get-ChildItem -Path $paopaoDir -Filter '*.png' | Where-Object { $_.Name -notlike '*@2x.png' } | Sort-Object Name
if ($pngFiles.Count -eq 0) {
    throw "No 1x PNG files found in $paopaoDir"
}

Add-Type -AssemblyName System.Drawing
$dims = @{}
$totalPng = 0L
$totalWebp = 0L

foreach ($f in $pngFiles) {
    $img = [System.Drawing.Image]::FromFile($f.FullName)
    $dimKey = "$($img.Width)x$($img.Height)"
    $dims[$dimKey] = ($dims[$dimKey] -as [int]) + 1
    $img.Dispose()

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($f.Name)
    $outWebp = Join-Path $paopaoDir ($baseName + '.webp')

    & ffmpeg -y -loglevel error -i $f.FullName -c:v libwebp -quality 90 -compression_level 6 $outWebp
    if ($LASTEXITCODE -ne 0) {
        throw "ffmpeg failed on $($f.FullName) with exit code $LASTEXITCODE"
    }

    $totalPng += $f.Length
    $totalWebp += (Get-Item $outWebp).Length
}

Write-Output "Converted $($pngFiles.Count) files:"
$dims.GetEnumerator() | ForEach-Object { Write-Output "  Dimension $($_.Key): $($_.Value) files" }
$diff = $totalWebp - $totalPng
$pct = [Math]::Round(($diff / $totalPng) * 100, 2)
Write-Output ("Total PNG : {0} B ({1:N1} KB)" -f $totalPng, ($totalPng / 1024))
Write-Output ("Total WebP: {0} B ({1:N1} KB)" -f $totalWebp, ($totalWebp / 1024))
Write-Output ("Diff      : {0:+0;-0;0} B ({1:+0.00;-0.00;0.00}%)" -f $diff, $pct)
