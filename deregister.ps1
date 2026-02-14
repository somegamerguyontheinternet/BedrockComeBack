param([string]$Selection)

Write-Host "De-registering selected package..."

# Extract package name from selection
if ($Selection -like "*Ghost Install*") {
    # Ghost install: remove by name only
    $pkgName = ($Selection -split " - ")[1]
    Get-AppxPackage -Name $pkgName -AllUsers |
        Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
} else {
    # Real install: remove only main Bedrock
    Get-AppxPackage -Name "Microsoft.MinecraftUWP" -AllUsers |
        Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
}

Write-Host "Done."