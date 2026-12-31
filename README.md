# Lerni Typist

Local voice dictation for Windows. Hold `Alt`, speak, release — text pastes at your cursor. Runs on your machine: Hex for the UI, TinyASR for transcription. No admin, no cloud, no account.

## Run

1. Download [`SETUP.bat`](https://raw.githubusercontent.com/learnamuse/lerni-typist/main/SETUP.bat) (right-click → Save link as).
2. Double-click it. If Windows SmartScreen warns, click **More info → Run anyway**.
3. Choose **1 Install or update**, **2 Check installation**, or **3 Clean uninstall**.
4. For install: watch each step print `[OK]` or `[!]`. Pick your dictation language (code like `en`, `ru`, `de`; default `en`) after the TinyASR server downloads. Choose whether TinyASR Server starts automatically with Windows or only when you open it. Press `y` when asked whether to disable Hex auto-updates.

**Check installation** shows what is present, what is missing or misconfigured, whether server is running, and whether startup is automatic or manual. It changes nothing.

**Clean uninstall** removes Lerni Typist files, Start Menu/Startup shortcuts, background process, launcher log/backups, temp setup copy, Lerni Typist Hex setting keys, and the Hex auto-update policy if Lerni Typist created it. Official Hex and non-Lerni settings are preserved; `settings.json.bak` is restored when present.

The launcher runs `lib/lerni-typist.ps1` next to it, or downloads that script from this repo if you saved only `SETUP.bat`.

## What it installs

- Hex dev build (portable) + TinyASR server + VAD to `%LOCALAPPDATA%\lerni-typist`
- Start Menu folder **Lerni Typist** with **Hex Dictation** and **TinyASR Server** shortcuts
- TinyASR server runs hidden in the background (no terminal window to keep open); choose automatic start at login or manual start from the Start Menu
- Background launcher files and Startup entry named `lerni-typist-start-server`; the running server process is `tinyasr-server.exe`
- Hex settings merged and backed up to `%APPDATA%\hex\settings.json.bak`

## Options

```powershell
.\SETUP.bat -DisableUpdates        # skip the auto-update prompt, answer yes
.\SETUP.bat -InstallDir "D:\apps\lerni-typist"
```

`-HexChannel stable` is not supported because stable Hex lacks Remote Dictation.

If you are not running as Administrator, setup warns and continues; auto-updates may stay enabled. Ask an administrator to disable updates for this PC if needed. Avoid running the whole setup as a different Administrator account, because per-user files would install into that account's profile.

## Update / reinstall

Quit Hex from the tray, run the launcher again. Existing files that verify against their checksums are reused; settings are kept. Every step checks what is already there: older Hex (Lerni Typist or official `%APPDATA%\hex` install), TinyASR server, Silero VAD and model pack each show what was found and the download size, and ask whether to keep the existing copy (`K`) or download the new one (`D`, default). An older TinyASR launcher is backed up (`.bak`) and updated, changed Lerni Typist settings are listed before merging (backup in `settings.json.bak`), old shortcuts are shown and repointed, already-disabled auto-updates are detected, and final verification re-checks files, checksums, Hex version, settings, launcher and shortcuts.

## Requirements

Windows 10/11 x64 with Windows PowerShell 5.1 or PowerShell 7. Internet access for the first download.
