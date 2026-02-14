Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function Load-Versions {
    $scanScript = Join-Path $PSScriptRoot "scan.ps1"
    $json = powershell -NoProfile -ExecutionPolicy Bypass -File $scanScript
    if ($json -eq $null -or $json -eq "") { return @() }
    return $json | ConvertFrom-Json
}

# Initial scan
$versions = Load-Versions

$form = New-Object System.Windows.Forms.Form
$form.Text = "BedrockComeBack!"
$form.Size = New-Object System.Drawing.Size(550, 430)
$form.StartPosition = "CenterScreen"

$list = New-Object System.Windows.Forms.ListBox
$list.Location = New-Object System.Drawing.Point(20,20)
$list.Size = New-Object System.Drawing.Size(500,260)
$form.Controls.Add($list)

# Function to populate the list
function Populate-List {
    $list.Items.Clear()
    foreach ($v in $versions) {
        if ($v.Type -eq "Ghost") {
            $list.Items.Add("$($v.Version) (Bedrock Launcher Ghost Install) - $($v.Name)")
        } else {
            $list.Items.Add("$($v.Version) [$($v.Architecture)] - $($v.Path)")
        }
    }
}

Populate-List

# Register button
$btnRegister = New-Object System.Windows.Forms.Button
$btnRegister.Text = "Register Selected"
$btnRegister.Location = New-Object System.Drawing.Point(20,300)
$btnRegister.Size = New-Object System.Drawing.Size(160,40)
$btnRegister.Add_Click({
    if ($list.SelectedItem) {
        $selected = $list.SelectedItem
        if ($selected -like "*Ghost Install*") {
            [System.Windows.Forms.MessageBox]::Show("Ghost installs cannot be registered because the files are missing.")
        } else {
            $path = ($selected -split " - ")[1]
            powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "register.ps1") -Path $path
        }
    }
})
$form.Controls.Add($btnRegister)

# Deregister button
$btnDeregister = New-Object System.Windows.Forms.Button
$btnDeregister.Text = "De-Register Selected"
$btnDeregister.Location = New-Object System.Drawing.Point(200,300)
$btnDeregister.Size = New-Object System.Drawing.Size(160,40)
$btnDeregister.Add_Click({
    if ($list.SelectedItem) {
        $selected = $list.SelectedItem
        powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "deregister.ps1") -Selection $selected
    }
})
$form.Controls.Add($btnDeregister)

$btnRefresh = New-Object System.Windows.Forms.Button
$btnRefresh.Text = "Refresh"
$btnRefresh.Location = New-Object System.Drawing.Point(380,300)
$btnRefresh.Size = New-Object System.Drawing.Size(140,40)
$btnRefresh.Add_Click({
    $global:versions = Load-Versions
    Populate-List
})
$form.Controls.Add($btnRefresh)

$form.ShowDialog()