# Lerni Typist

Local voice dictation for Windows. Hold `Alt`, speak, release — text pastes at your cursor. Runs on your machine: Hex for the UI, TinyASR for transcription. No admin, no cloud, no account.

## Run

1. Download [`setup-hex-tinyasr.bat`](https://raw.githubusercontent.com/learnamuse/lerni-typist/main/setup-hex-tinyasr.bat) (right-click → Save link as).
2. Double-click it. If Windows SmartScreen warns, click **More info → Run anyway**.
3. Watch each step print `[OK]` or `[!]`. Press `y` when asked whether to disable Hex auto-updates.

The launcher downloads this repo's setup script if it is not already in the same folder.

## What it installs

- Hex dev build (portable) + TinyASR server + English/Russian/Ukrainian model to `%LOCALAPPDATA%\hex-tinyasr`
- Start Menu shortcuts: **Hex Dictation**, **TinyASR Server**
- TinyASR server auto-start at login (Startup folder, minimized)
- Hex settings merged and backed up to `%APPDATA%\hex\settings.json.bak`

## Options

```powershell
.\setup-hex-tinyasr.bat -DisableUpdates        # skip the auto-update prompt, answer yes
.\setup-hex-tinyasr.bat -InstallDir "D:\apps\hex-tinyasr"
.\setup-hex-tinyasr.bat -HexChannel stable     # default: dev (stable lacks Remote Dictation)
```

Run as Administrator if you want auto-updates disabled via the HKLM policy key. Without elevation the step warns and continues.

## Update / reinstall

Quit Hex from the tray, run the launcher again. Existing files that verify against their checksums are reused; settings are kept.

## Requirements

Windows 10/11 x64 with Windows PowerShell 5.1 or PowerShell 7. Internet access for the first download.
