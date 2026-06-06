# GOD v1.2

Black Panther themed Windows toolkit. Five buttons. Maximum power + recovery.

## Launch

```powershell
irm https://raw.githubusercontent.com/sanjulaAI/GOD/main/launcher.ps1 | iex
```

Auto-elevates to admin. Opens the GUI.

## The 5 Buttons

### MAIN ACTIONS

**⚡ MEGA BATCH** (purple, HIGH RISK)
Smart-merged 1341-command beast from 6 source batches. Disables Defender, WinUpdate, UAC. Removes Edge/OneDrive/Store. Modifies BCD, CPU power, BIOS. MOSTLY IRREVERSIBLE.

**⚙ WIN TWEAKS** (blue, reversible)
All-in-one performance tweaker. Choose APPLY or REVERT.

### RECOVERY

**🔧 FIX SETTINGS** (orange)
Re-enables 30 services + resets network stack + re-registers Settings app. Use this if Settings/Network/Printers broke after MEGA BATCH.

**🎮 FIX NVIDIA** (lime green)
Re-enables NVIDIA services + tasks, restores TDR defaults, re-registers Control Panel UWP. Use this if NVIDIA Control Panel missing after MEGA BATCH.

**🎤 FIX MIC** (green)
Restores microphone access via AppPrivacy + ConsentStore registry fixes.

## Structure

```
GOD/
├── launcher.ps1
├── BLACK_PANTHER.jpg
├── batch/
│   └── megakit.bat
├── scripts/
│   ├── Win-Tweaks-AllInOne.ps1
│   ├── custom-megakit.ps1
│   ├── custom-wintweaks.ps1
│   ├── custom-fixmic.ps1
│   ├── custom-fix-network-printers.ps1
│   └── custom-fix-nvidia.ps1
└── README.md
```
