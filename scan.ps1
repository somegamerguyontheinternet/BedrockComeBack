$ErrorActionPreference = "SilentlyContinue"

$windowsApps = "C:\Program Files\WindowsApps"

# 1. Scan WindowsApps for real installs
$realPackages = @()

if (Test-Path $windowsApps) {
    $realPackages = Get-ChildItem $windowsApps -Directory |
        Where-Object { $_.Name -like "Microsoft.Minecraft*" }
}

$realResults = @()

foreach ($pkg in $realPackages) {
    $manifest = Join-Path $pkg.FullName "AppxManifest.xml"
    if (Test-Path $manifest) {
        try {
            $xml = [xml](Get-Content $manifest -Raw)
            $identity = $xml.Package.Identity
            $realResults += [PSCustomObject]@{
                Name        = $identity.Name
                Version     = $identity.Version
                Architecture= $identity.ProcessorArchitecture
                Path        = $pkg.FullName
                Type        = "Real"
            }
        } catch {}
    }
}

# 2. Detect ghost installs (registered but missing from disk)
$ghostResults = @()

$registered = Get-AppxPackage -Name "Microsoft.Minecraft*" -AllUsers

foreach ($reg in $registered) {
    $expectedPath = $reg.InstallLocation

    if (-not (Test-Path $expectedPath)) {
        # Ghost install
        $ghostResults += [PSCustomObject]@{
            Name        = $reg.Name
            Version     = $reg.Version
            Architecture= $reg.Architecture
            Path        = "(Not Found)"
            Type        = "Ghost"
        }
    }
}

# Combine both
$all = $realResults + $ghostResults
$all | ConvertTo-Json -Depth 5