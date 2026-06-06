$LogBox.AppendText("`n// FIX MIC - restoring microphone access...")
try {
    # 1. Remove the policy blocking mic access
    reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" /v "LetAppsAccessMicrophone" /f 2>&1 | Out-Null
    $LogBox.AppendText("`n//   [1/3] Removed AppPrivacy mic policy")
    
    # 2. Allow user-level mic access
    reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone" /v "Value" /t REG_SZ /d "Allow" /f 2>&1 | Out-Null
    $LogBox.AppendText("`n//   [2/3] Set HKCU mic ConsentStore = Allow")
    
    # 3. Allow machine-level mic access
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone" /v "Value" /t REG_SZ /d "Allow" /f 2>&1 | Out-Null
    $LogBox.AppendText("`n//   [3/3] Set HKLM mic ConsentStore = Allow")
    
    $LogBox.AppendText("`n// Microphone access restored")
    [System.Windows.MessageBox]::Show("Microphone access restored.`n`nIf still not working:`n1. Open Settings > Privacy > Microphone`n2. Toggle 'Microphone access' ON`n3. Reboot if needed", "Mic Fixed", "OK", "Information")
} catch {
    $LogBox.AppendText("`n// Error: $($_.Exception.Message)")
    [System.Windows.MessageBox]::Show("Error: $($_.Exception.Message)", "Error", "OK", "Error")
}
