param([string]$Path)

$manifest = Join-Path $Path "AppxManifest.xml"

if (-not (Test-Path $manifest)) {
    Write-Host "ERROR: Manifest not found at $manifest"
    exit
}

Write-Host "Registering package..."
Add-AppxPackage -Register $manifest -DisableDevelopmentMode
Write-Host "Done."