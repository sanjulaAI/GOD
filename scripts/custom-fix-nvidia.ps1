$msg = @"
FIX NVIDIA CONTROL PANEL

This will:
- Re-enable 6 NVIDIA services (Container, Display, etc.)
- Re-enable 7 NVIDIA scheduled tasks
- Restore TDR (GPU recovery) registry to defaults
- Clear PowerMizer overrides
- Re-register NVIDIA Control Panel UWP app
- Restart NVIDIA Container service

Proceed?
"@
if ([System.Windows.MessageBox]::Show($msg, "Fix NVIDIA", "YesNo", "Question") -ne "Yes") { return }

$LogBox.AppendText("`n// ========== FIX NVIDIA CONTROL PANEL ==========")

$LogBox.AppendText("`n// [1/6] Re-enabling NVIDIA services...")
$nvidiaServices = @{
    'NVDisplay.ContainerLocalSystem'='Auto';'NvContainerLocalSystem'='Auto';
    'NvContainerNetworkService'='Manual';'nvlddmkm'='Manual';
    'nvagent'='Auto';'NVWMI'='Manual'
}
foreach ($svc in $nvidiaServices.Keys) {
    try {
        $exists = Get-Service -Name $svc -ErrorAction SilentlyContinue
        if ($exists) {
            Set-Service -Name $svc -StartupType $nvidiaServices[$svc] -ErrorAction SilentlyContinue
            Start-Service -Name $svc -ErrorAction SilentlyContinue
            $LogBox.AppendText("`n//   [OK] $svc")
        } else { $LogBox.AppendText("`n//   [MISSING] $svc") }
    } catch { $LogBox.AppendText("`n//   [SKIP] $svc") }
}

$LogBox.AppendText("`n// [2/6] Re-enabling NVIDIA scheduled tasks...")
$nvTasks = @(
    "NvTmRepCrashReport1B2FE1952-0186-46C3-BAEC-A80AA35AC5B8",
    "NvTmRepCrashReport2B2FE1952-0186-46C3-BAEC-A80AA35AC5B8",
    "NvTmRepCrashReport3B2FE1952-0186-46C3-BAEC-A80AA35AC5B8",
    "NvTmRepCrashReport4B2FE1952-0186-46C3-BAEC-A80AA35AC5B8",
    "NvDriverUpdateCheckDailyB2FE1952-0186-46C3-BAEC-A80AA35AC5B8",
    "NVIDIA GeForce Experience SelfUpdateB2FE1952-0186-46C3-BAEC-A80AA35AC5B8",
    "NvTmMonB2FE1952-0186-46C3-BAEC-A80AA35AC5B8"
)
foreach ($t in $nvTasks) {
    try { schtasks /Change /TN "$t" /Enable 2>&1 | Out-Null } catch {}
}
$LogBox.AppendText("`n//   [OK] tasks re-enabled")

$LogBox.AppendText("`n// [3/6] Restoring GPU TDR defaults...")
$gfx = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
try {
    Remove-ItemProperty -Path $gfx -Name "TdrLevel" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $gfx -Name "TdrDelay" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $gfx -Name "TdrDdiDelay" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $gfx -Name "TdrDebugMode" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $gfx -Name "TdrLimitCount" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $gfx -Name "TdrLimitTime" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $gfx -Name "TdrTestMode" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $gfx -Name "RmGpsPsEnablePerCpuCoreDpc" -ErrorAction SilentlyContinue
    $LogBox.AppendText("`n//   [OK] TDR restored to defaults")
} catch {}

$LogBox.AppendText("`n// [4/6] Clearing PowerMizer overrides...")
$nvClass = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000"
if (Test-Path $nvClass) {
    try {
        Remove-ItemProperty -Path $nvClass -Name "PowerMizerEnable" -ErrorAction SilentlyContinue
        Remove-ItemProperty -Path $nvClass -Name "PowerMizerLevel" -ErrorAction SilentlyContinue
        Remove-ItemProperty -Path $nvClass -Name "PowerMizerLevelAC" -ErrorAction SilentlyContinue
        Remove-ItemProperty -Path $nvClass -Name "PerfLevelSrc" -ErrorAction SilentlyContinue
        Remove-ItemProperty -Path $nvClass -Name "DisableWriteCombining" -ErrorAction SilentlyContinue
        Remove-ItemProperty -Path $nvClass -Name "PreferSystemMemoryContiguous" -ErrorAction SilentlyContinue
        Remove-ItemProperty -Path $nvClass -Name "Acceleration.Level" -ErrorAction SilentlyContinue
        $LogBox.AppendText("`n//   [OK] PowerMizer cleared")
    } catch {}
}

$LogBox.AppendText("`n// [5/6] Re-registering NVIDIA Control Panel...")
$nvcpFound = $false
Get-AppxPackage -AllUsers *NVIDIACorp.NVIDIAControlPanel* -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppXManifest.xml" -ErrorAction SilentlyContinue
        $LogBox.AppendText("`n//   [OK] NVIDIA Control Panel re-registered")
        $nvcpFound = $true
    } catch {}
}
if (-not $nvcpFound) {
    $LogBox.AppendText("`n//   [MISSING] UWP package not found - install from Store")
}

$LogBox.AppendText("`n// [6/6] Restarting NVIDIA Container...")
try {
    Restart-Service -Name "NvContainerLocalSystem" -Force -ErrorAction SilentlyContinue
    Restart-Service -Name "NVDisplay.ContainerLocalSystem" -Force -ErrorAction SilentlyContinue
    $LogBox.AppendText("`n//   [OK] services restarted")
} catch {}

$nvDriver = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name -like "*NVIDIA*" } | Select-Object -First 1
$nvcpInstalled = Get-AppxPackage -AllUsers *NVIDIACorp.NVIDIAControlPanel* -ErrorAction SilentlyContinue

$LogBox.AppendText("`n// ========== COMPLETE ==========")

$summary = "NVIDIA Fix Complete!`n`n"
if ($nvDriver) { $summary += "GPU: $($nvDriver.Name)`nDriver: $($nvDriver.DriverVersion)`n`n" }
if ($nvcpInstalled) {
    $summary += "[OK] NVIDIA Control Panel registered`nTry: Start Menu > NVIDIA Control Panel`n`n"
} else {
    $summary += "[MISSING] UWP app not found.`nInstall from:`nhttps://apps.microsoft.com/detail/9NF8H0H7WMLT`n`n"
}
$summary += "REBOOT NOW.`n`nIf still missing after reboot:`n1. Download driver from nvidia.com`n2. Custom Install > 'Perform clean installation'"

[System.Windows.MessageBox]::Show($summary, "NVIDIA Fix Done", "OK", "Information")
