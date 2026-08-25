# Generates the MSIX package logo assets from the 7-Zip application icon.
# The fork deliberately keeps 7-Zip's original icon and branding artwork.
[CmdletBinding()]
param(
    [string]$IconPath,
    [string]$OutputDir
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $IconPath)  { $IconPath  = Join-Path $root '..\CPP\7zip\UI\FileManager\7zipLogo.ico' }
if (-not $OutputDir) { $OutputDir = Join-Path $root 'msix\Assets' }

if (-not (Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

# Largest frame in the .ico, so downscaling stays sharp.
$icon = New-Object System.Drawing.Icon($IconPath, 256, 256)
$source = $icon.ToBitmap()

# Names and sizes required by the manifest's VisualElements.
$targets = [ordered]@{
    'Square44x44Logo.png'   = 44
    'Square150x150Logo.png' = 150
    'StoreLogo.png'         = 50
}

foreach ($name in $targets.Keys) {
    $size = $targets[$name]
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    try {
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $g.Clear([System.Drawing.Color]::Transparent)
        $g.DrawImage($source, 0, 0, $size, $size)
    } finally {
        $g.Dispose()
    }

    $out = Join-Path $OutputDir $name
    $bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Host ("  {0}  ({1}x{1})" -f $name, $size)
}

$source.Dispose()
$icon.Dispose()
Write-Host "Assets written to $OutputDir"
