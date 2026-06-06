$msg = @"
FIX NETWORK + PRINTERS

This will:
- Re-enable 15 network services (WLAN, DHCP, DNS, NLA, etc.)
- Re-enable 15 device services (PnP, Print Spooler, Bluetooth, etc.)
- Reset network stack (winsock, IP)
- Re-register Settings app
- Restart all affected services

Takes 1-2 minutes. Reboot needed at end.

Proceed?
"@
if ([System.Windows.MessageBox]::Show($msg, "Fix Settings", "YesNo", "Question") -ne "Yes") { return }

$LogBox.AppendText("`n// ========== FIX NETWORK + PRINTERS ==========")

$LogBox.AppendText("`n// [1/5] Re-enabling network services...")
$netServices = @{
    'WlanSvc'='Manual';'Netman'='Manual';'NlaSvc'='Auto';'Dhcp'='Auto';'Dnscache'='Auto';
    'nsi'='Auto';'iphlpsvc'='Auto';'EventLog'='Auto';'EventSystem'='Auto';'RpcSs'='Auto';
    'RpcEptMapper'='Auto';'DcomLaunch'='Auto';'CoreMessagingRegistrar'='Auto';
    'WdiServiceHost'='Manual';'WdiSystemHost'='Manual'
}
foreach ($svc in $netServices.Keys) {
    try {
        Set-Service -Name $svc -StartupType $netServices[$svc] -ErrorAction SilentlyContinue
        Start-Service -Name $svc -ErrorAction SilentlyContinue
        $LogBox.AppendText("`n//   [OK] $svc")
    } catch { $LogBox.AppendText("`n//   [SKIP] $svc") }
}

$LogBox.AppendText("`n// [2/5] Re-enabling device + printer services...")
$devServices = @{
    'PlugPlay'='Auto';'DeviceAssociationService'='Manual';'DeviceInstall'='Manual';
    'DsmSvc'='Manual';'Spooler'='Auto';'PrintNotify'='Manual';'bthserv'='Manual';
    'BluetoothUserService'='Manual';'PNRPsvc'='Manual';'UmRdpService'='Manual';
    'PolicyAgent'='Manual';'UserManager'='Auto';'StateRepository'='Auto';
    'TokenBroker'='Manual';'TextInputManagementService'='Manual'
}
foreach ($svc in $devServices.Keys) {
    try {
        Set-Service -Name $svc -StartupType $devServices[$svc] -ErrorAction SilentlyContinue
        Start-Service -Name $svc -ErrorAction SilentlyContinue
        $LogBox.AppendText("`n//   [OK] $svc")
    } catch { $LogBox.AppendText("`n//   [SKIP] $svc") }
}

$LogBox.AppendText("`n// [3/5] Removing blocking policies...")
$policies = @(
    @{Path="HKLM:\SOFTWARE\Microsoft\PolicyManager\default\Settings"; Name="AllowOnlineTips"},
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer"; Name="NoControlPanel"},
    @{Path="HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer"; Name="NoControlPanel"},
    @{Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"; Name="NoControlPanel"},
    @{Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Network Connections"; Name="NC_ShowSharedAccessUI"}
)
foreach ($p in $policies) {
    try { Remove-ItemProperty -Path $p.Path -Name $p.Name -ErrorAction SilentlyContinue } catch {}
}
$LogBox.AppendText("`n//   [OK] policies cleared")

$LogBox.AppendText("`n// [4/5] Resetting network stack...")
try {
    netsh winsock reset 2>&1 | Out-Null
    netsh int ip reset 2>&1 | Out-Null
    netsh interface ipv4 reset 2>&1 | Out-Null
    netsh interface ipv6 reset 2>&1 | Out-Null
    ipconfig /flushdns 2>&1 | Out-Null
    $LogBox.AppendText("`n//   [OK] network stack reset")
} catch { $LogBox.AppendText("`n//   [WARN] $($_.Exception.Message)") }

$LogBox.AppendText("`n// [5/5] Re-registering Settings app...")
try {
    Get-AppxPackage -AllUsers *immersivecontrolpanel* | ForEach-Object {
        Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppXManifest.xml" -ErrorAction SilentlyContinue
    }
    Get-AppxPackage -AllUsers *SystemSettings* | ForEach-Object {
        Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppXManifest.xml" -ErrorAction SilentlyContinue
    }
    $settingsCache = "$env:LOCALAPPDATA\Packages\windows.immersivecontrolpanel_cw5n1h2txyewy\LocalState"
    if (Test-Path $settingsCache) {
        Remove-Item "$settingsCache\*" -Recurse -Force -ErrorAction SilentlyContinue
    }
    $LogBox.AppendText("`n//   [OK] Settings app re-registered")
} catch { $LogBox.AppendText("`n//   [WARN] $($_.Exception.Message)") }

try {
    Restart-Service -Name "DeviceAssociationService" -Force -ErrorAction SilentlyContinue
    Restart-Service -Name "Spooler" -Force -ErrorAction SilentlyContinue
} catch {}

$LogBox.AppendText("`n// ========== COMPLETE ==========")
$LogBox.AppendText("`n// REBOOT REQUIRED")

[System.Windows.MessageBox]::Show(
    "Fix complete!`n`n30 services re-enabled`nNetwork stack reset`nSettings app re-registered`n`nREBOOT NOW for changes to take effect.",
    "Fix Done", "OK", "Information"
)
