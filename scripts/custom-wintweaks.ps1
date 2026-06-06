$msg = @"
WIN TWEAKS - All-in-One Apply/Revert Engine

Configures:
- Visual effects (thumbnails + smooth fonts only)
- 8 GB fixed page file (REBOOT needed)
- Mouse acceleration OFF
- Keyboard fast repeat
- Transparency OFF
- Lock screen disabled
- Ultimate Performance power plan (deletes others)
- Startup apps disabled
- Gaming tweaks (Game Mode, GPU sched, HPET)
- Explorer/Taskbar quality of life
- Optional services -> Manual

Choose action:
- YES = APPLY all tweaks
- NO  = REVERT all tweaks (back to Windows defaults)

(Cancel by closing this dialog)
"@
$result = [System.Windows.MessageBox]::Show($msg, "Win Tweaks - Apply or Revert?", "YesNoCancel", "Question")
if ($result -eq "Cancel" -or $result -eq "None") { return }

try {
    $LogBox.AppendText("`n// Loading Win-Tweaks engine...")
    # Dot-source the functions into THIS session
    $code = Invoke-RestMethod -Uri "$global:RepoBase/scripts/Win-Tweaks-AllInOne.ps1" -UseBasicParsing
    Invoke-Expression $code
    
    if ($result -eq "Yes") {
        $LogBox.AppendText("`n// APPLYING Win-Tweaks...")
        Apply-All
        $LogBox.AppendText("`n// Win-Tweaks applied")
        [System.Windows.MessageBox]::Show("Win-Tweaks APPLIED.`n`nReboot needed for: page file, GPU scheduling, HPET.", "Done", "OK", "Information")
    } elseif ($result -eq "No") {
        $LogBox.AppendText("`n// REVERTING Win-Tweaks...")
        Revert-All
        $LogBox.AppendText("`n// Win-Tweaks reverted")
        [System.Windows.MessageBox]::Show("Win-Tweaks REVERTED.`n`nNote: Deleted power plans cannot be restored.", "Done", "OK", "Information")
    }
} catch {
    $LogBox.AppendText("`n// Error: $($_.Exception.Message)")
    [System.Windows.MessageBox]::Show("Error: $($_.Exception.Message)", "Error", "OK", "Error")
}
