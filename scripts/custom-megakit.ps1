$msg = @"
MEGA BATCH v2 - SAFER ALL-IN-ONE
~1000 unique commands (BCD+BIOS removed)

This combines:
- GODMODE MERGED 2026 (registry/services portion)
- Nuclear Process Killer
- Godmode Win10/11
- Permanent Debloater
- EXM Premium Tweaks (registry portion)

v2 REMOVED FOR SAFETY:
- All bcdedit commands (caused BSOD on some PCs)
- All BIOS/SCEWIN modifications (could brick BIOS)

Still will:
- Disable WinUpdate, Defender, UAC
- Remove Edge/OneDrive/Store/Maps
- Permanently remove Win11 bloat
- Modify CPU/GPU power mgmt (via registry only)
- Disable 100+ services

Backup at: C:\MegaKitBackup
Auto-runs ALL commands. No prompts.
Most changes still IRREVERSIBLE.

Note: Microphone may need fixing after.
Use the FIX MIC button if it breaks.

Proceed?
"@
if ([System.Windows.MessageBox]::Show($msg, "MEGA BATCH v2 - HIGH RISK", "YesNo", "Warning") -ne "Yes") { return }
if ([System.Windows.MessageBox]::Show("LAST WARNING.`n~1000 commands about to run.`n`nReally proceed?", "Final Confirm", "YesNo", "Warning") -ne "Yes") { return }

$tmp = "$env:TEMP\megakit.bat"
try {
    $LogBox.AppendText("`n// Downloading mega batch v2...")
    Invoke-WebRequest -Uri "$global:RepoBase/batch/megakit.bat" -OutFile $tmp -UseBasicParsing
    $LogBox.AppendText("`n// Running ~1000 commands - console will stay open")
    Start-Process cmd.exe -ArgumentList "/c `"$tmp`"" -Wait
    $LogBox.AppendText("`n// Mega batch v2 complete")
    [System.Windows.MessageBox]::Show("Mega batch v2 complete.`nLog: C:\MegaKitBackup\megakit.log`n`nIf microphone, settings, or NVIDIA stopped working,`nuse the FIX buttons in GOD.`n`nReboot recommended.", "Done", "OK", "Information")
} catch {
    $LogBox.AppendText("`n// Error: $($_.Exception.Message)")
} finally {
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
}
