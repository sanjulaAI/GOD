<#
    Win-Tweaks-AllInOne.ps1   (Windows 10 / 11)
    -------------------------------------------------------------------
    One script. Run as Administrator. It shows a menu:
        1) APPLY all tweaks
        2) REVERT all tweaks (toward Windows defaults)
        3) Quit

    APPLY does, in order:
       visual effects (only thumbnails + smooth fonts) · 8 GB fixed page file ·
       mouse accel off · keyboard fast repeat · transparency off · lock screen ·
       Ultimate power plan (DELETES others - asks first) · startup apps disabled ·
       gaming tweaks · Explorer/taskbar QoL · optional services -> Manual

    HONEST LIMITS (read the README): deleted power plans can't be restored;
    lock-screen removal is unreliable on Win11; page file / GPU sched / HPET need a reboot.
    -------------------------------------------------------------------
#>

# ---- elevation check (GOD launcher already elevates) ----
# (skipped - parent already verified admin)

# ---- native call for live mouse/font apply ----
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Native {
    [DllImport("user32.dll")] public static extern bool SystemParametersInfo(uint a, uint b, int[] c, uint d);
    [DllImport("user32.dll")] public static extern bool SystemParametersInfoBool(uint a, uint b, IntPtr c, uint d);
}
"@ -ErrorAction SilentlyContinue
$SPIF = 0x03
$ok   = { param($m) Write-Host "  [ok] $m" -ForegroundColor Green }
$info = { param($m) Write-Host "  [info] $m" -ForegroundColor Yellow }

# =====================================================================
function Apply-All {

    Write-Host "`n=== APPLYING TWEAKS ===" -ForegroundColor Cyan

    # 1. Visual effects: only thumbnails + smooth fonts
    $desktop="HKCU:\Control Panel\Desktop"; $adv="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" VisualFXSetting 3 -Type DWord
    Set-ItemProperty $desktop UserPreferencesMask ([byte[]](0x90,0x12,0x03,0x80,0x10,0x00,0x00,0x00)) -Type Binary
    Set-ItemProperty $desktop DragFullWindows "0" -Type String
    Set-ItemProperty $adv ListviewAlphaSelect 0 -Type DWord
    Set-ItemProperty $adv ListviewShadow 0 -Type DWord
    Set-ItemProperty $adv TaskbarAnimations 0 -Type DWord
    Set-ItemProperty $adv IconsOnly 0 -Type DWord
    Set-ItemProperty $desktop FontSmoothing "2" -Type String
    Set-ItemProperty $desktop FontSmoothingType 2 -Type DWord
    [Native]::SystemParametersInfoBool(0x004B,1,[IntPtr]::Zero,$SPIF) | Out-Null
    & $ok "Visual effects: only thumbnails + smooth fonts."

    # 2. Page file: fixed 8192 MB (registry method)
    try {
        $cs = Get-CimInstance Win32_ComputerSystem
        if ($cs.AutomaticManagedPagefile) { Set-CimInstance -InputObject $cs -Property @{AutomaticManagedPagefile=$false} }
        Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" `
            PagingFiles @("$env:SystemDrive\pagefile.sys 8192 8192") -Type MultiString
        & $ok "Page file fixed 8192 MB (REBOOT to apply)."
    } catch { & $info "Page file: $($_.Exception.Message)" }

    # 3. Mouse: accel off (live)
    $m="HKCU:\Control Panel\Mouse"
    Set-ItemProperty $m MouseSensitivity "10" -Type String
    Set-ItemProperty $m MouseSpeed "0" -Type String
    Set-ItemProperty $m MouseThreshold1 "0" -Type String
    Set-ItemProperty $m MouseThreshold2 "0" -Type String
    [Native]::SystemParametersInfo(0x0004,0,[int[]]@(0,0,0),$SPIF) | Out-Null
    & $ok "Mouse acceleration OFF (notch 6)."

    # 4. Keyboard: fast repeat
    Set-ItemProperty "HKCU:\Control Panel\Keyboard" KeyboardDelay "0" -Type String
    Set-ItemProperty "HKCU:\Control Panel\Keyboard" KeyboardSpeed "31" -Type String
    & $ok "Keyboard repeat fastest."

    # 5. Transparency off
    $pz="HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"; New-Item $pz -Force | Out-Null
    Set-ItemProperty $pz EnableTransparency 0 -Type DWord
    & $ok "Transparency off."

    # 5b. Dark mode (apps + system/taskbar)
    Set-ItemProperty $pz AppsUseLightTheme 0 -Type DWord
    Set-ItemProperty $pz SystemUsesLightTheme 0 -Type DWord
    & $ok "Dark mode ON (apps + system). Open apps may need a restart."

    # 6. Lock screen (policy + LockApp rename attempt)
    $pol="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization"; New-Item $pol -Force | Out-Null
    Set-ItemProperty $pol NoLockScreen 1 -Type DWord
    $la = Get-ChildItem "$env:WinDir\SystemApps" -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like "Microsoft.LockApp*" -and $_.Name -notlike "*.bak" } | Select-Object -First 1
    if ($la) { try { Rename-Item $la.FullName "$($la.Name).bak" -ErrorAction Stop; & $ok "Lock screen app disabled." }
               catch { & $info "Lock screen: policy set, full removal blocked (normal on Win11)." } }
    else { & $info "Lock screen policy set (Win11 may ignore it)." }

    # 7. Ultimate power plan + delete others (prompt)
    try {
        $g="e9a42b02-d5df-448d-aa00-03f14749eb61"
        if (-not (powercfg /list | Select-String "Ultimate Performance")) { powercfg -duplicatescheme $g | Out-Null }
        $line=(powercfg /list | Select-String "Ultimate Performance" | Select-Object -First 1).ToString()
        $ug=([regex]::Match($line,'([0-9a-fA-F-]{36})')).Value
        powercfg /setactive $ug | Out-Null
        & $ok "Ultimate Performance active."
        Write-Warning "Delete ALL other power plans? This is irreversible."
        if ((Read-Host "Type DELETE to confirm, else skip") -eq "DELETE") {
            [regex]::Matches((powercfg /list),'([0-9a-fA-F-]{36})') | ForEach-Object { $_.Value } | Select-Object -Unique |
                Where-Object { $_ -ne $ug } | ForEach-Object { powercfg /delete $_ 2>$null }
            & $ok "Other power plans removed where allowed."
        } else { & $info "Kept other power plans." }
    } catch { & $info "Power plan: $($_.Exception.Message)" }

    # 8. Disable startup apps (reversible - stay listed)
    $keys=@("HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run",
            "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder",
            "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run")
    $c=0
    foreach($k in $keys){ if(Test-Path $k){ $p=Get-ItemProperty $k
        foreach($n in ($p.PSObject.Properties|?{$_.Name -notlike "PS*"}|Select -Expand Name)){
            $d=(Get-ItemProperty $k $n).$n
            if($d -is [byte[]] -and $d.Length -ge 1 -and $d[0] -ne 0x03){$d[0]=0x03;Set-ItemProperty $k $n $d -Type Binary;$c++}}}}
    & $ok "Disabled $c startup app(s) - still listed in Task Manager for one-click re-enable."

    # 9. Gaming
    cmd /c "bcdedit /deletevalue useplatformclock" 2>$null | Out-Null
    cmd /c "bcdedit /set disabledynamictick yes" 2>$null | Out-Null
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" HwSchMode 2 -Type DWord
    New-Item "HKCU:\System\GameConfigStore" -Force | Out-Null
    Set-ItemProperty "HKCU:\System\GameConfigStore" GameDVR_Enabled 0 -Type DWord
    New-Item "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Force | Out-Null
    Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" AllowGameDVR 0 -Type DWord
    New-Item "HKCU:\Software\Microsoft\GameBar" -Force | Out-Null
    Set-ItemProperty "HKCU:\Software\Microsoft\GameBar" AutoGameModeEnabled 1 -Type DWord
    & $ok "Gaming: HPET off, GPU scheduling on, Game DVR off, Game Mode on (REBOOT for some)."

    # 10. Explorer / taskbar QoL
    Set-ItemProperty $adv HideFileExt 0 -Type DWord
    Set-ItemProperty $adv Hidden 1 -Type DWord
    Set-ItemProperty $adv LaunchTo 1 -Type DWord
    $ser="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize"; New-Item $ser -Force | Out-Null
    Set-ItemProperty $ser StartupDelayInMSec 0 -Type DWord
    & $ok "Explorer: extensions + hidden files shown, opens to This PC, no startup delay."

    # 11. Optional services -> Manual (never Disabled)
    foreach($s in "Fax","RemoteRegistry","RetailDemo","MapsBroker","WMPNetworkSvc","XblAuthManager","XblGameSave","XboxNetApiSvc"){
        if(Get-Service $s -ErrorAction SilentlyContinue){ try{Set-Service $s -StartupType Manual -ErrorAction Stop}catch{} }
    }
    & $ok "Optional services set to Manual (start on demand)."

    # 12. Privacy: telemetry low, suggested content / ads off, web results off
    $dc="HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"; New-Item $dc -Force | Out-Null
    Set-ItemProperty $dc AllowTelemetry 0 -Type DWord
    $cdm="HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
    foreach($v in "SystemPaneSuggestionsEnabled","SubscribedContent-338388Enabled","SubscribedContent-338389Enabled","SubscribedContent-310093Enabled","SubscribedContent-353698Enabled"){
        Set-ItemProperty $cdm $v 0 -Type DWord -ErrorAction SilentlyContinue }
    $exp="HKCU:\Software\Policies\Microsoft\Windows\Explorer"; New-Item $exp -Force | Out-Null
    Set-ItemProperty $exp DisableSearchBoxSuggestions 1 -Type DWord
    & $ok "Telemetry minimized, suggested apps/tips off, Start web results off."

    # 13. UI / QoL: classic context menu, clock seconds, NumLock, End Task, faster shutdown, Widgets off
    $clsid="HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
    New-Item $clsid -Force | Out-Null
    Set-ItemProperty $clsid "(default)" "" -Type String
    Set-ItemProperty $adv ShowSecondsInSystemClock 1 -Type DWord
    Set-ItemProperty $adv TaskbarDa 0 -Type DWord
    $tbd="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings"; New-Item $tbd -Force | Out-Null
    Set-ItemProperty $tbd TaskbarEndTask 1 -Type DWord
    Set-ItemProperty "HKCU:\Control Panel\Keyboard" InitialKeyboardIndicators "2" -Type String
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control" WaitToKillServiceTimeout "2000" -Type String
    & $ok "Classic right-click menu, clock seconds, NumLock at boot, End Task, faster shutdown, Widgets off."

    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue; Start-Process explorer
    Write-Host "`nAPPLY complete. REBOOT to finish page file / GPU scheduling / HPET." -ForegroundColor Yellow
    Write-Host "For the visual-effects checkboxes to display right, sign out and back in." -ForegroundColor Yellow
}

# =====================================================================
function Revert-All {
    Write-Host "`n=== REVERTING TOWARD DEFAULTS ===" -ForegroundColor Cyan

    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" VisualFXSetting 0 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" EnableTransparency 1 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" AppsUseLightTheme 1 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" SystemUsesLightTheme 1 -Type DWord -ErrorAction SilentlyContinue
    & $ok "Visual effects -> let Windows choose; transparency on; light mode."

    try { $cs=Get-CimInstance Win32_ComputerSystem
          if(-not $cs.AutomaticManagedPagefile){Set-CimInstance -InputObject $cs -Property @{AutomaticManagedPagefile=$true}}
          & $ok "Page file -> system-managed (REBOOT)." } catch {}

    $m="HKCU:\Control Panel\Mouse"
    Set-ItemProperty $m MouseSpeed "1" -Type String; Set-ItemProperty $m MouseThreshold1 "6" -Type String; Set-ItemProperty $m MouseThreshold2 "10" -Type String
    [Native]::SystemParametersInfo(0x0004,0,[int[]]@(6,10,1),$SPIF) | Out-Null
    Set-ItemProperty "HKCU:\Control Panel\Keyboard" KeyboardDelay "1" -Type String
    & $ok "Mouse + keyboard -> defaults."

    Remove-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization" NoLockScreen -ErrorAction SilentlyContinue
    $bak=Get-ChildItem "$env:WinDir\SystemApps" -Directory -ErrorAction SilentlyContinue | Where-Object {$_.Name -like "Microsoft.LockApp*.bak"} | Select-Object -First 1
    if($bak){ try{Rename-Item $bak.FullName ($bak.Name -replace '\.bak$','') -ErrorAction Stop; & $ok "Lock screen app restored."}catch{} }

    try { powercfg -duplicatescheme 381b4222-f694-41f0-9685-ff5bb260df2e | Out-Null
          $bal=(powercfg /list|Select-String "Balanced"|Select-Object -First 1).ToString()
          $bg=([regex]::Match($bal,'([0-9a-fA-F-]{36})')).Value; if($bg){powercfg /setactive $bg|Out-Null}
          & $ok "Balanced power plan recreated + active (deleted customs can't return)." } catch {}

    $keys=@("HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run",
            "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder",
            "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run")
    foreach($k in $keys){ if(Test-Path $k){ $p=Get-ItemProperty $k
        foreach($n in ($p.PSObject.Properties|?{$_.Name -notlike "PS*"}|Select -Expand Name)){
            $d=(Get-ItemProperty $k $n).$n
            if($d -is [byte[]] -and $d.Length -ge 1 -and $d[0] -ne 0x02){$d[0]=0x02;Set-ItemProperty $k $n $d -Type Binary}}}}
    & $ok "Startup apps re-enabled."

    cmd /c "bcdedit /deletevalue useplatformclock" 2>$null | Out-Null
    cmd /c "bcdedit /set disabledynamictick no" 2>$null | Out-Null
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" HwSchMode 1 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty "HKCU:\System\GameConfigStore" GameDVR_Enabled 1 -Type DWord -ErrorAction SilentlyContinue
    & $ok "HPET / GPU scheduling / Game DVR -> defaults (REBOOT)."

    # Privacy revert
    Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" AllowTelemetry 1 -Type DWord -ErrorAction SilentlyContinue
    $cdm="HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
    foreach($v in "SystemPaneSuggestionsEnabled","SubscribedContent-338388Enabled","SubscribedContent-338389Enabled","SubscribedContent-310093Enabled","SubscribedContent-353698Enabled"){
        Set-ItemProperty $cdm $v 1 -Type DWord -ErrorAction SilentlyContinue }
    Remove-ItemProperty "HKCU:\Software\Policies\Microsoft\Windows\Explorer" DisableSearchBoxSuggestions -ErrorAction SilentlyContinue
    & $ok "Telemetry / suggested content / Start web results -> defaults."

    # UI / QoL revert
    Remove-Item "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" -Recurse -Force -ErrorAction SilentlyContinue
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" ShowSecondsInSystemClock 0 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" TaskbarDa 1 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" TaskbarEndTask 0 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty "HKCU:\Control Panel\Keyboard" InitialKeyboardIndicators "0" -Type String -ErrorAction SilentlyContinue
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control" WaitToKillServiceTimeout "5000" -Type String -ErrorAction SilentlyContinue
    & $ok "Context menu / clock / NumLock / End Task / shutdown timeout / Widgets -> defaults."

    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue; Start-Process explorer
    Write-Host "`nREVERT complete. REBOOT to finish. Deleted power plans cannot be restored." -ForegroundColor Yellow
}


# Menu removed - functions Apply-All and Revert-All exposed for GUI use
