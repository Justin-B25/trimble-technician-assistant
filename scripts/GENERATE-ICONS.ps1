# Generate Android-safe PWA icons for Trimble Technician Assistant
# Run from repo root in PowerShell:
#   .\scripts\GENERATE-ICONS.ps1
#
# Master artwork lives in-repo at assets/brand/app-icon-source.png
# (512x512 "any" icon). Replace that file, then re-run this script.

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$iconSrc = Join-Path $root "assets\brand\app-icon-source.png"

if (-not (Test-Path $iconSrc)) {
  throw "Source icon not found: $iconSrc"
}

Add-Type -AssemblyName System.Drawing
$src = [System.Drawing.Image]::FromFile($iconSrc)

function Save-Resized($img, $path, $size) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::White)
  $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
  $g.DrawImage($img, 0, 0, $size, $size)
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
  Write-Host "Created $path"
}

# Maskable: icon in center 66% (Android adaptive safe zone = ~80% diameter)
function Save-Maskable($img, $path, $size) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::White)
  $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
  $pad = [int]($size * 0.17)
  $inner = $size - ($pad * 2)
  $g.DrawImage($img, $pad, $pad, $inner, $inner)
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
  Write-Host "Created $path (maskable, safe zone)"
}

Save-Resized $src (Join-Path $root "app-icon-512.png") 512
Save-Resized $src (Join-Path $root "app-icon-192.png") 192
Save-Resized $src (Join-Path $root "favicon-32.png") 32
Save-Resized $src (Join-Path $root "apple-touch-icon.png") 180
Save-Maskable $src (Join-Path $root "app-icon-512-maskable.png") 512
Save-Maskable $src (Join-Path $root "app-icon-192-maskable.png") 192
$src.Dispose()

Write-Host ""
Write-Host "Done. Root PWA icons refreshed from assets/brand/app-icon-source.png."
Write-Host "Commit the six PNGs + keep app.webmanifest paths in sync."
