<p align="center">
  <img src="assets/banner.jpeg" alt="Lerni Typist - Easy Voice Typing and Dictation Setup" width="100%">
</p>

<p align="center">
  <a href="https://github.com/learnamuse/lerni-typist"><img src="https://img.shields.io/badge/GitHub-learnamuse%2Flerni--typist-181717?logo=github&logoColor=white" alt="GitHub repository"></a>
  <img src="https://img.shields.io/badge/platform-Windows%2010%2F11%20x64-0078D4?logo=windows&logoColor=white" alt="Windows 10/11 x64">
  <img src="https://img.shields.io/badge/PowerShell-5.1%20%7C%207-5391FE?logo=powershell&logoColor=white" alt="PowerShell 5.1 or 7">
  <img src="https://img.shields.io/badge/version-1.0.0-brightgreen" alt="Version 1.0.0">
  <img src="https://img.shields.io/badge/local%20%26%20offline-after%20setup-brightgreen" alt="Local and offline after setup">
  <img src="https://img.shields.io/badge/languages-8-blue" alt="8 languages">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT License"></a>
</p>

<p align="center">
  <a href="#en">English</a> · <a href="#fr">Français</a> · <a href="#de">Deutsch</a> · <a href="#es">Español</a> ·
  <a href="#ru">Русский</a> · <a href="#zh">中文</a> · <a href="#fa">فارسی</a> · <a href="#ar">العربية</a>
</p>

---

## <a id="en"></a>English

### What is Lerni Typist?

**Lerni Typist** is a one-click Windows setup for local voice typing and dictation. It installs and connects two tools for you:

- **Hex** — the dictation app and tray interface.
- **TinyASR** — the speech-to-text server running on your own computer.

Hold **left Alt**, speak, and release. Your speech is transcribed locally and pasted at your cursor.

> **Your voice stays on your computer.** After the first download, dictation works offline. No account, no cloud transcription, no subscription. Internet is needed only to download the tools and model packs.

### Why use it?

- **Easy for non-technical users:** no commands, no manual settings files, no developer setup.
- **Local and private:** audio is sent to `127.0.0.1` on your own PC, not to a cloud service.
- **Guided checks:** the menu can check the installation, check the TinyASR server status, and stop the server.
- **Safe updates:** downloads show their size and ask for confirmation; files are verified with checksums.
- **Clean removal:** uninstall removes Lerni Typist files and settings, and can optionally remove an official Hex install too.

### Requirements

- Windows 10 or Windows 11, 64-bit.
- Windows PowerShell 5.1 (built into Windows) or PowerShell 7.
- Windows Script Host / VBScript enabled (standard on Windows 10/11).
- Internet connection for the first install and for downloading language models.
- About 300–600 MB of disk space depending on Hex and the language model pack.
- Administrator access is **optional**; it is needed only to disable Hex auto-updates for all users of the PC.

### Quick start (non-technical guide)

1. Go to the [GitHub repository](https://github.com/learnamuse/lerni-typist), click **Code → Download ZIP**, and extract the ZIP to a normal folder.
2. Keep `SETUP.bat` next to the `lib` folder. Do not move only `SETUP.bat`; both are required.
3. Double-click `SETUP.bat`.
   - If Windows SmartScreen shows a warning, click **More info → Run anyway**.
4. Choose **1 Install or update** and press Enter.
5. Quit Hex first if it is running. The setup checks this for you.
6. When asked to download a file, check the file name and size, then type **Y** to download or **N** to cancel.
7. Choose your dictation language by typing its short code (for example `en`, `fr`, `de`, `fa`, `ar`) and pressing Enter, or press Enter for `en`.
8. Choose whether TinyASR Server starts automatically with Windows or only when you open it from the Start Menu.
9. Decide whether to disable Hex auto-updates. This is recommended for a stable setup; Administrator permission is required to apply the machine-wide policy.
10. Wait for the final check. When it says setup is complete, use **Hex Dictation** from the Start Menu, then hold **left Alt**, speak, and release.

### Main menu

Run `SETUP.bat` again at any time. The menu has five choices:

| Choice | What it does |
| --- | --- |
| **1 Install or update** | Installs or repairs Lerni Typist. Reuses verified existing files and offers to update older ones. |
| **2 Check installation** | Read-only check: files, shortcuts, Hex settings, model pack, server status, startup mode. |
| **3 Clean uninstall** | Removes Lerni Typist files, shortcuts, startup entry, server process, and settings. If an official Hex install is also found, it asks separately whether to remove it too (default: keep). |
| **4 Check TinyASR server status** | Shows health, which process uses port 8092, and any running `tinyasr-server.exe` processes. |
| **5 Stop TinyASR server** | Stops Lerni Typist's own server process without touching other programs. |

After every flow: type **0** to return to the main menu, or press **Enter** to exit.

### Install options

```powershell
.\SETUP.bat -DisableUpdates
.\SETUP.bat -InstallDir "D:\apps\lerni-typist"
```

- `-DisableUpdates` skips the auto-update question and answers yes.
- `-InstallDir` installs to a custom folder.
- `-HexChannel stable` is not supported because the stable Hex channel does not include Remote Dictation.

### What gets installed and where

| Item | Default location |
| --- | --- |
| Lerni Typist files | `%LOCALAPPDATA%\lerni-typist` |
| TinyASR server + model packs | `%LOCALAPPDATA%\lerni-typist\tinyasr` |
| Hex settings | `%APPDATA%\hex\settings.json` |
| Hex settings backup | `%APPDATA%\hex\settings.json.bak` |
| Start Menu shortcuts | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Lerni Typist` |
| Optional auto-start shortcut | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\lerni-typist-start-server.lnk` |
| Saved file checksums | `%LOCALAPPDATA%\lerni-typist\lerni-typist-checksums.json` |
| Install folder pointer | `%LOCALAPPDATA%\lerni-typist-install-root.txt` |
| Server log | `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` |

If an existing official Hex install is found at `%APPDATA%\hex` and its version matches, setup reuses it instead of downloading a second copy.

### Updating or reinstalling

1. Quit Hex from the tray.
2. Run `SETUP.bat` and choose **1 Install or update**.
3. Existing files that pass checksum verification are reused.
4. Older or different Hex, TinyASR server, VAD, and language model files show their sizes and ask **K** to keep or **D** to download.
5. Your existing Hex settings are merged, not wiped. A backup is kept at `settings.json.bak`.
6. The final check verifies files, checksums, Hex version, settings, launcher files, shortcuts, and server startup.

### Clean uninstall

Choose **3 Clean uninstall** from the menu.

- Lerni Typist files, shortcuts, startup entry, background server, temp setup file, Lerni-owned Hex keys, and policy entries created by Lerni Typist are removed.
- `%APPDATA%\hex\settings.json.bak` is kept as a manual fallback; current settings are cleaned in place.
- If an official Hex install is present (`%APPDATA%\hex` or `Hex.lnk`), the uninstall asks separately: **Y** removes official Hex app files, shortcuts pointing inside Hex, settings/backup, Hex policy registry keys, matching uninstall entries, and Hex startup values; **N** (or Enter) keeps it.
- `HKLM` policy removal requires Administrator; without it, uninstall warns and lists the remaining key as a leftover.

### Troubleshooting

| Problem | What to do |
| --- | --- |
| SmartScreen warning when opening `SETUP.bat` | Click **More info → Run anyway**. The script is plain PowerShell in this repository. |
| “Setup script not found next to this launcher” | You downloaded only `SETUP.bat`. Extract the full repository and keep `SETUP.bat` beside `lib`. |
| “Hex is running” | Right-click the Hex tray icon, quit it, then run the launcher again. |
| “Port 8092 is already in use” | Another program, or an old TinyASR server, owns the port. Use menu **5 Stop TinyASR server**, or close the other program. |
| TinyASR server did not start | Check `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log`, then try the **TinyASR Server** Start Menu shortcut. |
| Shortcut does nothing | Run **2 Check installation**. It checks the shortcut target and arguments. |
| Windows Script Host is disabled | Ask your administrator to enable Windows Script Host/VBScript, or use the visible `lerni-typist-start-server.bat` manually from the `tinyasr` folder. |
| Auto-update setting could not be saved | Run setup as Administrator, or ask an administrator to set `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1`. |
| Download fails or times out | Check your internet connection and retry. Setup never replaces a working file until the new download passes verification. |
| Model or server download blocked when GitHub API is rate-limited | Reuse works if a previous install saved checksum metadata; otherwise wait and retry later. |

### Advanced guide (for technical users)

#### Architecture and files

- `SETUP.bat` — ASCII/CRLF bootstrap. It clears `PSModulePath`, checks that `lib\lerni-typist.ps1` exists next to it, and starts Windows PowerShell with `-NoProfile -ExecutionPolicy Bypass`. There is no remote-script fallback.
- `lib\lerni-typist.ps1` — main PowerShell script (UTF-8 with BOM for Windows PowerShell 5.1 Braille art). It contains the menu loop, install/check/uninstall/server flows, checksum helpers, and embedded VBS launcher template.
- `tests\lerni-typist.tests.ps1` — self-contained assertion tests. Run with `pwsh -File tests\lerni-typist.tests.ps1` or `powershell.exe -File tests\lerni-typist.tests.ps1`. It extracts helper functions from the main script and uses temporary folders plus temporary `HKCU` test keys only.
- `assets/banner.jpeg` — README banner.
- `LICENSE` — MIT license text.

#### Install flow (10 steps)

1. Pre-flight: refuse if `hex` is running; stop Lerni-owned `tinyasr-server.exe` processes in current/default/legacy folders; verify port 8092 is free; create folders and save install root pointer.
2. Fetch the Hex desktop manifest from `https://anoma.ly/release/hex/desktop/dev.json`; validate schema, version, and SHA-256 targets for `windows-x64` and `windows-x64-cli`.
3. Reuse/verify existing Lerni Hex or matching official `%APPDATA%\hex`; otherwise ask keep/download and verify downloaded Hex.
4. Fetch the latest TinyASR server release from GitHub; require a SHA-256 asset digest (or validate existing file against saved sidecar checksum). Download and verify server + Silero VAD; save SHA-256 sidecar metadata.
5. Choose language from the built-in pack table; require model metadata/hash (or saved sidecar checksum); download and verify model pack.
6. Generate the visible `.bat` launcher and hidden `.vbs` launcher; back up changed launchers; run `cscript --selftest`; assert launcher contents.
7. Merge nested Lerni keys into Hex `settings.json` without BOM, preserve other settings, and back up first.
8. Create/update Start Menu and optional Startup shortcuts targeting `wscript.exe //nologo "<vbs>"`; verify target/arguments; remove recognized legacy shortcuts.
9. Detect existing Hex auto-update policy; optionally write `DisableUpdates=1` to `HKLM` (admin) or `HKCU` (non-admin, usually protected) and record marker file `lerni-typist-policy.txt`.
10. Re-verify files, checksums, Hex CLI version, nested settings keys, launchers, shortcuts; start server when auto-start or previously running; fail on server health failure; offer return-to-menu or exit.

#### Server design

- Port: `8092`, bound locally.
- Health: `http://127.0.0.1:8092/health`; the script only considers it healthy when the port owner process is `tinyasr-server`. The VBS launcher additionally requires a `tinyasr-server.exe` WMI process.
- Env vars set by launcher: `TINYASR_MODEL_DIR`, `TINYASR_ASR_FILE`, `TINYASR_LANG`, `PORT`.
- Hidden launcher: `tinyasr\lerni-typist-start-server.vbs`; visible legacy-compatible launcher: `tinyasr\lerni-typist-start-server.bat`.
- Supports `--quiet` (suppress failure popup) and `--selftest` (exit 0).
- Runs hidden in background; auto-start at user logon uses `Startup\lerni-typist-start-server.lnk`.

#### Checksum and offline reuse model

- Downloads use HTTPS and SHA-256 (Hex, TinyASR server) or Git blob SHA-1 (TinyASR models/VAD) metadata from upstream APIs.
- TinyASR server/VAD/model actual SHA-256 hashes are stored in `lerni-typist-checksums.json`. If GitHub metadata is unavailable or rate-limited, existing files that match saved hashes are reused; otherwise setup stops with a clear error instead of installing unverified content.
- `.partial` files are removed on failure; existing working files are not replaced until the new download passes verification.
- Model and VAD downloads require metadata or saved hashes; there is no silent unverified download path.

#### Hex settings written

Nested JSON paths in `%APPDATA%\hex\settings.json`:

- `labs.remote_dictation = true`
- `remote_transcription.backend = "custom"`
- `remote_transcription.use_for.dictation = true`
- `remote_transcription.custom.provider_id = ""`
- `remote_transcription.custom.protocol = "openai-transcriptions"`
- `remote_transcription.custom.base_url = "http://127.0.0.1:8092/v1"`
- `remote_transcription.custom.model_id = "tinyasr"`

The script does not write `transcription.language`; language is set server-side through `TINYASR_LANG`.

#### Registry keys touched

- `HKLM:\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates` (DWORD 1) when setup as Administrator chooses to disable updates.
- `HKCU:\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates` fallback when permitted.
- Uninstall removes only policy keys it recorded (or, when official Hex removal is confirmed, the known Hex policy keys). Official Hex cleanup also removes matching Hex uninstall entries and Run values pointing into `%APPDATA%\hex`.

#### Security notes

- No remote script execution; the full repo must be extracted.
- Downloads are verified before replacement; server binaries are never run from unverified downloads.
- `-ExecutionPolicy Bypass` is used for this local script; review `lib\lerni-typist.ps1` before running if you require stricter policy.
- The TinyASR server binds locally; do not expose port 8092 to untrusted networks.
- Hex and TinyASR are separate projects downloaded at setup time and keep their own licenses; this repository does not redistribute their binaries.

#### Development and tests

```powershell
# Parse check on both PowerShell versions
pwsh -NoProfile -Command "[void][System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path 'lib\lerni-typist.ps1'), [ref]$null, [ref]$null)"
powershell.exe -NoProfile -Command "[void][System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path 'lib\lerni-typist.ps1'), [ref]$null, [ref]$null)"

# Run tests
pwsh -NoProfile -ExecutionPolicy Bypass -File tests\lerni-typist.tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\lerni-typist.tests.ps1
```

Keep `lib\lerni-typist.ps1` saved as **UTF-8 with BOM** (required for the Braille banner on Windows PowerShell 5.1) and keep `SETUP.bat` ASCII with CRLF line endings.

### License

This project uses the **MIT License** (see [LICENSE](LICENSE)). MIT was chosen because Lerni Typist is small Windows setup tooling meant to be easy to inspect, run, modify, and share; it is short, permissive, allows commercial and private use, and only requires preserving the copyright/license notice. It comes with no warranty. Third-party tools downloaded by the setup (Hex, TinyASR, models) remain under their own licenses.

---

## <a id="fr"></a>Français

### Qu’est-ce que Lerni Typist ?

**Lerni Typist** est un installateur Windows en un clic pour la dictée vocale locale. Il installe et connecte **Hex** (l’application de dictée) et **TinyASR** (le serveur de transcription) sur votre ordinateur. Maintenez **Alt gauche**, parlez, relâchez : le texte est collé à votre curseur. Après le premier téléchargement, la dictée fonctionne hors ligne ; votre voix reste sur votre PC.

### Prérequis

- Windows 10 ou 11 64 bits.
- Windows PowerShell 5.1 (inclus) ou PowerShell 7.
- Windows Script Host / VBScript activé (par défaut sous Windows 10/11).
- Connexion Internet pour le premier téléchargement et les modèles de langue.
- Environ 300–600 Mo d’espace disque.
- Les droits Administrateur sont **facultatifs** (nécessaires seulement pour désactiver les mises à jour Hex pour tous les utilisateurs).

### Démarrage rapide

1. Téléchargez le dépôt GitHub (**Code → Download ZIP**), puis extrayez-le dans un dossier normal.
2. Gardez `SETUP.bat` à côté du dossier `lib`.
3. Double-cliquez sur `SETUP.bat`. Si SmartScreen prévient, cliquez sur **More info → Run anyway**.
4. Choisissez **1 Install or update** puis appuyez sur Entrée.
5. Fermez Hex s’il est ouvert. Le setup le vérifie.
6. Quand un téléchargement est proposé, vérifiez le nom et la taille, puis tapez **Y** pour télécharger ou **N** pour annuler.
7. Tapez le code de votre langue (`en`, `fr`, `de`, `es`, `ru`, `zh`, `fa`, `ar`, etc.) puis Entrée, ou Entrée pour `en`.
8. Choisissez si TinyASR Server démarre automatiquement avec Windows ou manuellement depuis le menu Démarrer.
9. Choisissez si vous désactivez les mises à jour automatiques de Hex (recommandé ; nécessite Administrateur pour la politique machine).
10. À la fin, lancez **Hex Dictation** depuis le menu Démarrer, maintenez **Alt gauche**, parlez et relâchez.

### Menu principal

- **1 Install or update** : installer, mettre à jour ou réparer. Réutilise les fichiers vérifiés.
- **2 Check installation** : vérification en lecture seule (fichiers, raccourcis, réglages Hex, modèle, serveur, démarrage).
- **3 Clean uninstall** : supprime Lerni Typist. Propose séparément de supprimer aussi une installation officielle de Hex (par défaut : la conserver).
- **4 Check TinyASR server status** : état du serveur, port 8092 et processus `tinyasr-server.exe`.
- **5 Stop TinyASR server** : arrête uniquement le serveur de Lerni Typist.
- Après chaque action : tapez **0** pour revenir au menu, ou **Entrée** pour quitter.

### Options et emplacements

```powershell
.\SETUP.bat -DisableUpdates
.\SETUP.bat -InstallDir "D:\apps\lerni-typist"
```

`-HexChannel stable` n’est pas pris en charge (pas de Remote Dictation dans Hex stable). Fichiers par défaut : `%LOCALAPPDATA%\lerni-typist`, réglages `%APPDATA%\hex\settings.json`, sauvegarde `settings.json.bak`, raccourcis dans le menu Démarrer **Lerni Typist**. Les empreintes SHA-256 sont enregistrées dans `lerni-typist-checksums.json` pour permettre la réutilisation hors ligne. Les téléchargements sont vérifiés avant remplacement et les téléchargements de modèles/VAD nécessitent des métadonnées ou des empreintes enregistrées.

### Mise à jour et désinstallation

- Quittez Hex depuis la barre d’état système avant toute mise à jour ou désinstallation.
- Les fichiers valides sont conservés ; les versions différentes demandent **K** (garder) ou **D** (télécharger), avec la taille affichée.
- La désinstallation supprime les fichiers Lerni Typist, raccourcis, démarrage automatique, processus serveur, clés Hex propres à Lerni et politique créée par Lerni. `settings.json.bak` est conservé comme secours manuel.
- Si Hex officiel est présent, répondez **Y** pour tout supprimer (dossier, raccourcis pointant dans Hex, réglages/sauvegarde, clés de politique Hex, entrées de désinstallation correspondantes, valeurs Run), ou **N** pour le garder. Supprimer une clé HKLM demande Administrateur.

### Dépannage

- **SmartScreen** : More info → Run anyway.
- **Script introuvable** : extrayez tout le dépôt, gardez `SETUP.bat` près de `lib`.
- **Hex est en cours d’exécution** : quittez Hex depuis la barre système.
- **Port 8092 occupé** : utilisez l’option **5** ou fermez l’autre programme.
- **Serveur ne démarre pas** : consultez `...\tinyasr\lerni-typist-server.log`, essayez le raccourci **TinyASR Server**.
- **Raccourci inactif** : option **2** vérifie la cible et les arguments du raccourci.
- **Windows Script Host désactivé** : demandez sa réactivation à l’administrateur, ou lancez `lerni-typist-start-server.bat` manuellement.
- **Mise à jour Hex impossible** : relancez en Administrateur ou demandez à un administrateur de définir `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1`.

### Avancé et licence

Le script principal est `lib\lerni-typist.ps1` (UTF-8 avec BOM), lancé par `SETUP.bat`. Le serveur écoute sur `127.0.0.1:8092` ; le lanceur caché est `tinyasr\lerni-typist-start-server.vbs` (commande `wscript.exe //nologo`) et un lanceur visible `.bat` reste disponible. Les réglages Hex sont imbriqués dans `settings.json`, sans BOM. Les tests sont dans `tests\lerni-typist.tests.ps1` et s’exécutent avec `pwsh -File tests\lerni-typist.tests.ps1` ou `powershell.exe -File ...`. Le projet utilise la **licence MIT** : courte, permissive, adaptée à un petit outil d’installation open source, sans garantie ; Hex, TinyASR et les modèles gardent leurs propres licences.

---

## <a id="de"></a>Deutsch

### Was ist Lerni Typist?

**Lerni Typist** ist eine Ein-Klick-Windows-Installation für lokales Diktieren per Sprache. Sie installiert und verbindet **Hex** (Diktier-App) und **TinyASR** (lokaler Speech-to-Text-Server). **Linke Alt** gedrückt halten, sprechen, loslassen – der Text wird an der Cursorposition eingefügt. Nach dem ersten Download funktioniert das Diktieren offline; die Sprache bleibt auf dem eigenen PC.

### Voraussetzungen

- Windows 10 oder 11, 64 Bit.
- Windows PowerShell 5.1 (vorinstalliert) oder PowerShell 7.
- Windows Script Host / VBScript aktiviert (Standard unter Windows 10/11).
- Internet für den ersten Download und die Sprachmodelle.
- Ca. 300–600 MB Speicherplatz.
- Administratorrechte sind **optional** (nur nötig, um Hex-Auto-Updates für alle Benutzer zu deaktivieren).

### Schnellstart

1. GitHub-Repository herunterladen (**Code → Download ZIP**) und in einen normalen Ordner entpacken.
2. `SETUP.bat` neben dem Ordner `lib` behalten.
3. `SETUP.bat` doppelklicken. Bei SmartScreen: **More info → Run anyway**.
4. **1 Install or update** wählen und Enter drücken.
5. Hex vorher beenden, falls es läuft.
6. Bei Datei-Downloads Namen und Größe prüfen: **Y** zum Herunterladen, **N** zum Abbrechen.
7. Sprachcode eingeben (`en`, `de`, `fr`, `es`, `ru`, `zh`, `fa`, `ar` usw.) und Enter drücken, oder Enter für `en`.
8. Wählen, ob TinyASR Server automatisch mit Windows oder nur manuell über das Startmenü startet.
9. Optional Hex-Auto-Updates deaktivieren (empfohlen; für die Richtlinie sind Administratorrechte erforderlich).
10. Nach Abschluss **Hex Dictation** aus dem Startmenü starten, **linke Alt** halten, sprechen, loslassen.

### Hauptmenü

- **1 Install or update** – installieren, aktualisieren, reparieren; geprüfte Dateien werden wiederverwendet.
- **2 Check installation** – reine Prüfung von Dateien, Verknüpfungen, Hex-Einstellungen, Modell, Server und Autostart.
- **3 Clean uninstall** – entfernt Lerni Typist. Falls eine offizielle Hex-Installation gefunden wird, fragt es separat, ob Hex ebenfalls entfernt werden soll (Standard: behalten).
- **4 Check TinyASR server status** – Zustand, Port 8092 und laufende `tinyasr-server.exe`-Prozesse.
- **5 Stop TinyASR server** – beendet nur den Lerni-Typist-Server, nicht andere Programme.
- Danach **0** zum Zurückkehren zum Menü oder **Enter** zum Beenden.

### Optionen und Speicherorte

```powershell
.\SETUP.bat -DisableUpdates
.\SETUP.bat -InstallDir "D:\apps\lerni-typist"
```

`-HexChannel stable` wird nicht unterstützt (stabile Hex-Version hat kein Remote Dictation). Standardpfade: `%LOCALAPPDATA%\lerni-typist`, Hex-Einstellungen `%APPDATA%\hex\settings.json`, Backup `settings.json.bak`, Startmenü-Ordner **Lerni Typist**. SHA-256-Prüfsummen werden in `lerni-typist-checksums.json` gespeichert, damit Dateien auch bei fehlenden GitHub-Metadaten offline wiederverwendet werden können. Downloads werden erst nach Prüfung ersetzt; Modelle/VAD erfordern Metadaten oder gespeicherte Hashes.

### Aktualisieren und deinstallieren

- Hex vorher über das Tray beenden.
- Gültige Dateien werden wiederverwendet; abweichende Versionen fragen mit Größenangabe nach **K** (behalten) oder **D** (herunterladen).
- Die Deinstallation entfernt Lerni-Typist-Dateien, Verknüpfungen, Autostart, Serverprozess, Lerni-eigene Hex-Schlüssel und von Lerni gesetzte Richtlinien. `settings.json.bak` bleibt als manueller Notfall-Backup erhalten.
- Bei offizieller Hex-Installation: **Y** löscht Hex-Ordner, passende Verknüpfungen, Einstellungen/Backup, Hex-Richtlinienschlüssel, passende Uninstall-Einträge und Hex-Autostartwerte; **N** behält Hex. Das Entfernen von HKLM-Richtlinien erfordert Administratorrechte.

### Fehlerbehebung

- **SmartScreen**: More info → Run anyway.
- **Skript nicht gefunden**: komplettes Repository entpacken, `SETUP.bat` neben `lib` lassen.
- **Hex läuft**: Hex über das Tray beenden.
- **Port 8092 belegt**: Menüpunkt **5** verwenden oder anderes Programm schließen.
- **Server startet nicht**: `...\tinyasr\lerni-typist-server.log` prüfen, Verknüpfung **TinyASR Server** testen.
- **Verknüpfung tut nichts**: Menüpunkt **2** prüft Ziel und Argumente.
- **Windows Script Host deaktiviert**: Administrator um Aktivierung bitten oder `lerni-typist-start-server.bat` manuell starten.
- **Hex-Auto-Update nicht deaktivierbar**: Setup als Administrator ausführen oder `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1` setzen lassen.

### Erweitert und Lizenz

Hauptskript: `lib\lerni-typist.ps1` (UTF-8 mit BOM), gestartet durch `SETUP.bat`. Server: `127.0.0.1:8092`; versteckter Launcher `tinyasr\lerni-typist-start-server.vbs` (über `wscript.exe //nologo`), sichtbarer `.bat`-Launcher bleibt verfügbar. Hex-Einstellungen werden verschachtelt in `settings.json` ohne BOM geschrieben. Tests: `tests\lerni-typist.tests.ps1`, ausführbar mit `pwsh -File tests\lerni-typist.tests.ps1` oder `powershell.exe -File ...`. Lizenz: **MIT** – kurz, permissiv, passend für ein kleines Open-Source-Setup-Tool, ohne Gewährleistung; Hex, TinyASR und Modelle behalten ihre eigenen Lizenzen.

---

## <a id="es"></a>Español

### ¿Qué es Lerni Typist?

**Lerni Typist** es un instalador de Windows de un clic para dictado por voz local. Instala y conecta **Hex** (la app de dictado) y **TinyASR** (el servidor de transcripción) en tu PC. Mantén **Alt izquierdo**, habla y suelta: el texto se pega en el cursor. Tras la primera descarga, el dictado funciona sin conexión; tu voz permanece en tu ordenador.

### Requisitos

- Windows 10 u 11 de 64 bits.
- Windows PowerShell 5.1 (incluido) o PowerShell 7.
- Windows Script Host / VBScript habilitado (normal en Windows 10/11).
- Internet para la primera descarga y los modelos de idioma.
- Unos 300–600 MB de espacio libre.
- Permisos de Administrador **opcionales** (solo necesarios para desactivar las actualizaciones de Hex para todos los usuarios).

### Inicio rápido

1. Descarga el repositorio de GitHub (**Code → Download ZIP**) y extráelo en una carpeta normal.
2. Mantén `SETUP.bat` junto a la carpeta `lib`.
3. Haz doble clic en `SETUP.bat`. Si SmartScreen avisa, pulsa **More info → Run anyway**.
4. Elige **1 Install or update** y pulsa Enter.
5. Cierra Hex si está abierto; el setup lo comprueba.
6. Antes de descargar, revisa nombre y tamaño: escribe **Y** para descargar o **N** para cancelar.
7. Escribe el código de tu idioma (`en`, `es`, `fr`, `de`, `ru`, `zh`, `fa`, `ar`, etc.) y pulsa Enter, o Enter para `en`.
8. Elige si TinyASR Server se inicia automáticamente con Windows o manualmente desde el menú Inicio.
9. Decide si desactivar las actualizaciones automáticas de Hex (recomendado; requiere Administrador para la política del equipo).
10. Al terminar, abre **Hex Dictation** desde el menú Inicio, mantén **Alt izquierdo**, habla y suelta.

### Menú principal

- **1 Install or update** – instala, actualiza o repara; reutiliza archivos ya verificados.
- **2 Check installation** – revisión de solo lectura: archivos, accesos directos, ajustes de Hex, modelo, servidor y autoinicio.
- **3 Clean uninstall** – elimina Lerni Typist. Si detecta una instalación oficial de Hex, pregunta por separado si también quieres eliminarla (por defecto: conservar).
- **4 Check TinyASR server status** – estado del servidor, puerto 8092 y procesos `tinyasr-server.exe`.
- **5 Stop TinyASR server** – detiene solo el servidor de Lerni Typist sin tocar otros programas.
- Después de cada flujo: escribe **0** para volver al menú o pulsa **Enter** para salir.

### Opciones y rutas

```powershell
.\SETUP.bat -DisableUpdates
.\SETUP.bat -InstallDir "D:\apps\lerni-typist"
```

`-HexChannel stable` no se admite (Hex estable no incluye Remote Dictation). Rutas por defecto: `%LOCALAPPDATA%\lerni-typist`, ajustes `%APPDATA%\hex\settings.json`, copia `settings.json.bak`, accesos directos en **Lerni Typist** del menú Inicio. Las huellas SHA-256 se guardan en `lerni-typist-checksums.json` para reutilizar archivos sin conexión si falta la API de GitHub. Las descargas se verifican antes de reemplazar; modelos/VAD requieren metadatos o hashes guardados.

### Actualizar y desinstalar

- Cierra Hex desde la bandeja antes de actualizar o desinstalar.
- Los archivos válidos se reutilizan; versiones distintas preguntan **K** (conservar) o **D** (descargar) mostrando el tamaño.
- La desinstalación elimina archivos de Lerni Typist, accesos directos, autoinicio, proceso del servidor, claves de Hex de Lerni y políticas creadas por Lerni. `settings.json.bak` se conserva como respaldo manual.
- Si existe Hex oficial: **Y** elimina carpeta, accesos directos dentro de Hex, ajustes/copia, claves de política Hex, entradas de desinstalación coincidentes y valores de inicio Run; **N** lo conserva. Borrar políticas HKLM requiere Administrador.

### Solución de problemas

- **SmartScreen**: More info → Run anyway.
- **No se encuentra el script**: extrae todo el repositorio y deja `SETUP.bat` junto a `lib`.
- **Hex está en ejecución**: ciérralo desde la bandeja.
- **Puerto 8092 ocupado**: usa la opción **5** o cierra el otro programa.
- **El servidor no inicia**: revisa `...\tinyasr\lerni-typist-server.log` y prueba el acceso directo **TinyASR Server**.
- **El acceso directo no hace nada**: la opción **2** verifica destino y argumentos.
- **Windows Script Host deshabilitado**: pide al administrador que lo active o ejecuta manualmente `lerni-typist-start-server.bat`.
- **No se pudo desactivar la actualización de Hex**: ejecuta setup como Administrador o pide `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1`.

### Avanzado y licencia

Script principal: `lib\lerni-typist.ps1` (UTF-8 con BOM), lanzado por `SETUP.bat`. Servidor local en `127.0.0.1:8092`; lanzador oculto `tinyasr\lerni-typist-start-server.vbs` mediante `wscript.exe //nologo` y `.bat` visible disponible. Ajustes Hex anidados en `settings.json` sin BOM. Pruebas en `tests\lerni-typist.tests.ps1`; ejecutar con `pwsh -File tests\lerni-typist.tests.ps1` o `powershell.exe -File ...`. Licencia **MIT**: corta, permisiva, ideal para una pequeña utilidad de instalación open source, sin garantía; Hex, TinyASR y los modelos conservan sus propias licencias.

---

## <a id="ru"></a>Русский

### Что такое Lerni Typist?

**Lerni Typist** — установщик для Windows в один клик для локальной голосовой печати. Он устанавливает и связывает **Hex** (приложение для диктовки) и **TinyASR** (локальный сервер распознавания речи). Удерживайте **левый Alt**, говорите и отпустите — текст вставится в позицию курсора. После первой загрузки диктовка работает без интернета; голос остаётся на компьютере.

### Требования

- Windows 10 или 11, 64 бита.
- Windows PowerShell 5.1 (встроен) или PowerShell 7.
- Включён Windows Script Host / VBScript (стандартно в Windows 10/11).
- Интернет для первой установки и загрузки языковых моделей.
- Около 300–600 МБ свободного места.
- Права администратора **необязательны** (нужны только для отключения автообновлений Hex для всех пользователей).

### Быстрый старт

1. Скачайте репозиторий с GitHub (**Code → Download ZIP**) и распакуйте в обычную папку.
2. Оставьте `SETUP.bat` рядом с папкой `lib`.
3. Дважды щёлкните `SETUP.bat`. Если появилось предупреждение SmartScreen — **More info → Run anyway**.
4. Выберите **1 Install or update** и нажмите Enter.
5. Закройте Hex, если он запущен; установщик это проверит.
6. Перед загрузкой проверьте имя и размер файла: введите **Y** для скачивания или **N** для отмены.
7. Введите код языка (`en`, `ru`, `de`, `fr`, `es`, `zh`, `fa`, `ar` и т.д.) и нажмите Enter, либо Enter для `en`.
8. Выберите автозапуск TinyASR Server при входе в Windows или ручной запуск из меню Пуск.
9. Решите, отключать ли автообновления Hex (рекомендуется; для политики нужен администратор).
10. После завершения запустите **Hex Dictation** из меню Пуск, зажмите **левый Alt**, говорите и отпустите.

### Главное меню

- **1 Install or update** — установка, обновление, исправление; проверенные файлы используются повторно.
- **2 Check installation** — проверка без изменений: файлы, ярлыки, настройки Hex, модель, сервер, автозапуск.
- **3 Clean uninstall** — удаление Lerni Typist. Если найдена официальная установка Hex, отдельно спросит, удалять ли её (по умолчанию — оставить).
- **4 Check TinyASR server status** — состояние сервера, порт 8092 и процессы `tinyasr-server.exe`.
- **5 Stop TinyASR server** — останавливает только сервер Lerni Typist, не трогая другие программы.
- После любого действия: введите **0** для возврата в меню или нажмите **Enter** для выхода.

### Параметры и расположение

```powershell
.\SETUP.bat -DisableUpdates
.\SETUP.bat -InstallDir "D:\apps\lerni-typist"
```

`-HexChannel stable` не поддерживается (в стабильном Hex нет Remote Dictation). Пути по умолчанию: `%LOCALAPPDATA%\lerni-typist`, настройки `%APPDATA%\hex\settings.json`, резервная копия `settings.json.bak`, ярлыки в папке **Lerni Typist** меню Пуск. SHA-256 хеши сохраняются в `lerni-typist-checksums.json`, чтобы повторно использовать файлы без API GitHub. Загрузки проверяются до замены; модели/VAD требуют метаданные или сохранённые хеши.

### Обновление и удаление

- Закройте Hex через системный трей.
- Проверенные файлы сохраняются; для другой версии показывается размер и предлагается **K** (оставить) или **D** (скачать).
- Удаление убирает файлы Lerni Typist, ярлыки, автозапуск, процесс сервера, ключи Hex, созданные Lerni, и политику Lerni. `settings.json.bak` остаётся для ручного восстановления.
- При наличии официального Hex: **Y** удалит папку, ярлыки внутри Hex, настройки/бэкап, ключи политики Hex, подходящие записи удаления и значения автозапуска Run; **N** оставит Hex. Удаление политики HKLM требует прав администратора.

### Устранение неполадок

- **SmartScreen**: More info → Run anyway.
- **Скрипт не найден**: распакуйте весь репозиторий, держите `SETUP.bat` рядом с `lib`.
- **Hex запущен**: закройте его из трея.
- **Порт 8092 занят**: используйте пункт **5** или закройте другую программу.
- **Сервер не запускается**: проверьте `...\tinyasr\lerni-typist-server.log`, попробуйте ярлык **TinyASR Server**.
- **Ярлык не работает**: пункт **2** проверит цель и аргументы ярлыка.
- **Windows Script Host отключён**: попросите администратора включить его или запустите `lerni-typist-start-server.bat` вручную.
- **Не удалось отключить автообновление Hex**: запустите setup от администратора или попросите установить `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1`.

### Для специалистов и лицензия

Основной скрипт: `lib\lerni-typist.ps1` (UTF-8 с BOM), запускается через `SETUP.bat`. Сервер слушает `127.0.0.1:8092`; скрытый лаунчер `tinyasr\lerni-typist-start-server.vbs` через `wscript.exe //nologo`, видимый `.bat` также доступен. Настройки Hex записываются вложенно в `settings.json` без BOM. Тесты: `tests\lerni-typist.tests.ps1`, запуск `pwsh -File tests\lerni-typist.tests.ps1` или `powershell.exe -File ...`. Лицензия **MIT**: короткая, разрешительная, подходит для небольшого open-source установщика, без гарантий; Hex, TinyASR и модели сохраняют свои лицензии.

---

## <a id="zh"></a>中文

### 什么是 Lerni Typist？

**Lerni Typist** 是一个一键式 Windows 本地语音输入安装工具。它会安装并连接 **Hex**（听写应用）和 **TinyASR**（本地语音识别服务器）。按住 **左 Alt**，说话，然后松开，文字会自动粘贴到光标位置。首次下载完成后，听写可离线运行，语音数据停留在本机。

### 系统要求

- Windows 10 或 Windows 11（64 位）。
- Windows PowerShell 5.1（系统自带）或 PowerShell 7。
- 已启用 Windows Script Host / VBScript（Windows 10/11 默认启用）。
- 首次安装和下载语言模型需要互联网。
- 约 300–600 MB 可用磁盘空间。
- 管理员权限**可选**（仅用于为所有用户关闭 Hex 自动更新策略）。

### 快速开始

1. 在 GitHub 仓库点击 **Code → Download ZIP**，解压到普通文件夹。
2. 保持 `SETUP.bat` 与 `lib` 文件夹在同一目录。
3. 双击 `SETUP.bat`。如果 SmartScreen 提示，点击 **More info → Run anyway**。
4. 选择 **1 Install or update** 并按回车。
5. 如果 Hex 正在运行，请先从托盘退出。
6. 下载前会显示文件名和大小；输入 **Y** 确认下载，输入 **N** 取消。
7. 输入语言代码（如 `en`、`zh`、`ja`、`fr`、`de`、`ru`、`fa`、`ar` 等）并回车，或直接回车选择 `en`。
8. 选择 TinyASR Server 随 Windows 自动启动，或仅从开始菜单手动启动。
9. 决定是否关闭 Hex 自动更新（推荐；全局策略需要管理员权限）。
10. 完成后从开始菜单打开 **Hex Dictation**，按住 **左 Alt**，说话并松开。

### 主菜单

- **1 Install or update**：安装、更新或修复；复用已校验的文件。
- **2 Check installation**：只读检查文件、快捷方式、Hex 设置、模型、服务器和启动方式。
- **3 Clean uninstall**：卸载 Lerni Typist。若发现官方 Hex 安装，会单独询问是否一并删除（默认保留）。
- **4 Check TinyASR server status**：查看服务器健康状态、8092 端口占用和 `tinyasr-server.exe` 进程。
- **5 Stop TinyASR server**：仅停止 Lerni Typist 自己的服务器，不影响其他程序。
- 每个流程结束后：输入 **0** 返回主菜单，或按 **Enter** 退出。

### 选项与位置

```powershell
.\SETUP.bat -DisableUpdates
.\SETUP.bat -InstallDir "D:\apps\lerni-typist"
```

不支持 `-HexChannel stable`（稳定版 Hex 没有 Remote Dictation）。默认位置：`%LOCALAPPDATA%\lerni-typist`、设置 `%APPDATA%\hex\settings.json`、备份 `settings.json.bak`、开始菜单 **Lerni Typist** 文件夹。SHA-256 校验值保存在 `lerni-typist-checksums.json`，即使 GitHub API 不可用也可校验并复用本地文件。下载文件通过校验后才会替换；模型/VAD 需要元数据或已保存校验值。

### 更新与卸载

- 更新或卸载前先从托盘完全退出 Hex。
- 校验通过的文件会复用；版本不同时会显示大小并询问 **K**（保留）或 **D**（下载）。
- 卸载会删除 Lerni Typist 文件、快捷方式、启动项、后台服务器、Lerni 写入的 Hex 设置和策略；`settings.json.bak` 会保留供手动恢复。
- 若存在官方 Hex：输入 **Y** 会删除其程序文件夹、指向 Hex 的快捷方式、设置/备份、Hex 策略注册表键、相关卸载项和 Run 启动值；输入 **N** 则保留。删除 HKLM 策略需要管理员权限。

### 故障排查

- **SmartScreen 提示**：More info → Run anyway。
- **找不到脚本**：请解压完整仓库，并保持 `SETUP.bat` 与 `lib` 相邻。
- **Hex 正在运行**：从托盘退出 Hex。
- **8092 端口被占用**：使用菜单 **5** 停止服务器，或关闭占用程序。
- **服务器未启动**：查看 `...\tinyasr\lerni-typist-server.log`，并尝试开始菜单 **TinyASR Server**。
- **快捷方式无效**：运行 **2 Check installation** 检查目标和参数。
- **Windows Script Host 被禁用**：请管理员启用，或手动运行 `lerni-typist-start-server.bat`。
- **无法关闭 Hex 自动更新**：以管理员身份运行安装程序，或设置 `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1`。

### 高级说明与许可证

主脚本：`lib\lerni-typist.ps1`（UTF-8 带 BOM），由 `SETUP.bat` 启动。服务器监听 `127.0.0.1:8092`；隐藏启动器为 `tinyasr\lerni-typist-start-server.vbs`（通过 `wscript.exe //nologo`），同时保留可见的 `.bat` 启动器。Hex 设置以嵌套 JSON 写入 `settings.json`（无 BOM）。测试位于 `tests\lerni-typist.tests.ps1`，可用 `pwsh -File tests\lerni-typist.tests.ps1` 或 `powershell.exe -File ...` 运行。项目采用 **MIT 许可证**：简短、宽松，适合小型开源安装工具，不提供担保；Hex、TinyASR 和模型仍遵循各自许可证。

---

## <a id="fa"></a>فارسی

### برنامهٔ Lerni Typist چیست؟

**برنامهٔ Lerni Typist** یک نصب‌کنندهٔ تک‌کلیکی ویندوز برای تایپ صوتی و دیکتهٔ محلی است. این ابزار **Hex** (برنامهٔ دیکته) و **TinyASR** (سرور تبدیل گفتار به متن) را روی رایانهٔ شما نصب و متصل می‌کند. کلید **Alt چپ** را نگه دارید، صحبت کنید و رها کنید؛ متن در محل نشانگر درج می‌شود. پس از دانلود اولیه، دیکته بدون اینترنت کار می‌کند و صدای شما روی رایانهٔ خودتان می‌ماند.

### پیش‌نیازها

- ویندوز ۱۰ یا ۱۱، ۶۴ بیتی.
- نسخهٔ Windows PowerShell 5.1 (از پیش نصب‌شده) یا PowerShell 7.
- فعال بودن Windows Script Host / VBScript (به‌طور پیش‌فرض در ویندوز ۱۰/۱۱ فعال است).
- اتصال اینترنت برای نصب اولیه و دانلود بستهٔ زبان.
- حدود ۳۰۰ تا ۶۰۰ مگابایت فضای آزاد.
- دسترسی Administrator **اختیاری** است؛ فقط برای غیرفعال‌کردن بروزرسانی خودکار Hex برای همهٔ کاربران لازم است.

### شروع سریع

1. مخزن GitHub را با **Code → Download ZIP** دانلود و در یک پوشهٔ معمولی استخراج کنید.
2. فایل `SETUP.bat` را کنار پوشهٔ `lib` نگه دارید.
3. روی `SETUP.bat` دوبار کلیک کنید. اگر SmartScreen هشدار داد: **More info → Run anyway**.
4. گزینهٔ **1 Install or update** را انتخاب و Enter کنید.
5. اگر Hex باز است، آن را از سینی سیستم ببندید؛ نصب‌کننده این را بررسی می‌کند.
6. هنگام درخواست دانلود، نام و حجم فایل را ببینید و برای دانلود **Y** و برای لغو **N** را تایپ کنید.
7. کد زبان خود را وارد کنید (مثل `fa`، `en`، `ar`، `ru`، `de`، `fr`، `es`، `zh`) و Enter بزنید، یا برای `en` فقط Enter بزنید.
8. انتخاب کنید TinyASR Server با ویندوز خودکار شروع شود یا دستی از منوی Start اجرا شود.
9. تصمیم بگیرید بروزرسانی خودکار Hex غیرفعال شود (توصیه‌شده؛ برای سیاست سیستمی به Administrator نیاز است).
10. پس از پایان، از منوی Start برنامهٔ **Hex Dictation** را باز کنید، **Alt چپ** را نگه دارید، صحبت کنید و رها کنید.

### منوی اصلی

- گزینهٔ **1 Install or update** — نصب، بروزرسانی یا تعمیر؛ فایل‌های تأییدشده دوباره استفاده می‌شوند.
- گزینهٔ **2 Check installation** — بررسی فقط‌خواندنی فایل‌ها، میان‌برها، تنظیمات Hex، مدل، سرور و حالت شروع خودکار.
- گزینهٔ **3 Clean uninstall** — حذف Lerni Typist. اگر Hex رسمی پیدا شود، جداگانه می‌پرسد آیا آن هم حذف شود (پیش‌فرض: نگه‌داشتن).
- گزینهٔ **4 Check TinyASR server status** — وضعیت سرور، استفاده از پورت 8092 و پردازش‌های `tinyasr-server.exe`.
- گزینهٔ **5 Stop TinyASR server** — فقط سرور Lerni Typist را متوقف می‌کند و به برنامه‌های دیگر کاری ندارد.
- پس از هر مرحله: **0** برای بازگشت به منوی اصلی، یا **Enter** برای خروج.

### گزینه‌ها و مسیرها

```powershell
.\SETUP.bat -DisableUpdates
.\SETUP.bat -InstallDir "D:\apps\lerni-typist"
```

گزینهٔ `-HexChannel stable` پشتیبانی نمی‌شود، چون Hex پایدار Remote Dictation ندارد. مسیرهای پیش‌فرض: `%LOCALAPPDATA%\lerni-typist`، تنظیمات `%APPDATA%\hex\settings.json`، نسخهٔ پشتیبان `settings.json.bak` و میان‌برهای منوی Start در پوشهٔ **Lerni Typist**. هش‌های SHA-256 در `lerni-typist-checksums.json` ذخیره می‌شوند تا در صورت در دسترس نبودن API گیت‌هاب، فایل‌های محلی تأیید و دوباره استفاده شوند. دانلودها قبل از جایگزینی بررسی می‌شوند؛ مدل‌ها/VAD به متادیتا یا هش ذخیره‌شده نیاز دارند.

### بروزرسانی و حذف

- قبل از بروزرسانی یا حذف، Hex را از سینی سیستم ببندید.
- فایل‌های سالم دوباره استفاده می‌شوند؛ برای نسخهٔ متفاوت، حجم نمایش داده می‌شود و **K** (نگه‌داشتن) یا **D** (دانلود) پرسیده می‌شود.
- حذف نصب، فایل‌های Lerni Typist، میان‌برها، شروع خودکار، پردازش سرور، کلیدهای Hex مربوط به Lerni و سیاست ایجادشده توسط Lerni را پاک می‌کند. فایل `settings.json.bak` برای بازیابی دستی باقی می‌ماند.
- اگر Hex رسمی موجود است: **Y** پوشهٔ برنامه، میان‌برهای داخل Hex، تنظیمات/پشتیبان، کلیدهای سیاست Hex، ورودی‌های حذف مرتبط و مقادیر Run را پاک می‌کند؛ **N** آن را نگه می‌دارد. حذف سیاست HKLM به Administrator نیاز دارد.

### رفع اشکال

- **هشدار SmartScreen**: More info → Run anyway.
- **اسکریپت پیدا نشد**: کل مخزن را استخراج کنید و `SETUP.bat` را کنار `lib` نگه دارید.
- **برنامهٔ Hex در حال اجراست**: آن را از سینی سیستم ببندید.
- **پورت 8092 اشغال است**: از گزینهٔ **5** استفاده کنید یا برنامهٔ دیگر را ببندید.
- **سرور شروع نمی‌شود**: فایل `...\tinyasr\lerni-typist-server.log` را ببینید و میان‌بر **TinyASR Server** را امتحان کنید.
- **میان‌بر کار نمی‌کند**: گزینهٔ **2** هدف و آرگومان‌های میان‌بر را بررسی می‌کند.
- **سرویس Windows Script Host غیرفعال است**: از مدیر بخواهید فعال کند یا فایل `lerni-typist-start-server.bat` را دستی اجرا کنید.
- **غیرفعال‌سازی بروزرسانی Hex ممکن نشد**: نصب‌کننده را با Administrator اجرا کنید یا مقدار `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1` را تنظیم کنید.

### بخش پیشرفته و مجوز

اسکریپت اصلی `lib\lerni-typist.ps1` (UTF-8 با BOM) است که توسط `SETUP.bat` اجرا می‌شود. سرور روی `127.0.0.1:8092` گوش می‌دهد؛ اجراکنندهٔ مخفی `tinyasr\lerni-typist-start-server.vbs` با `wscript.exe //nologo` و اجراکنندهٔ قابل‌مشاهدهٔ `.bat` نیز موجود است. تنظیمات Hex به‌صورت JSON تودرتو و بدون BOM در `settings.json` نوشته می‌شوند. تست‌ها در `tests\lerni-typist.tests.ps1` هستند و با `pwsh -File tests\lerni-typist.tests.ps1` یا `powershell.exe -File ...` اجرا می‌شوند. پروژه از **مجوز MIT** استفاده می‌کند: کوتاه، آزاد و مناسب یک ابزار نصب کوچک متن‌باز، بدون ضمانت؛ Hex، TinyASR و مدل‌ها مجوزهای خودشان را دارند.

---

## <a id="ar"></a>العربية

### ما هو Lerni Typist؟

**برنامج Lerni Typist** هو مثبّت Windows بنقرة واحدة للكتابة الصوتية والإملاء المحلي. يثبّت ويربط **Hex** (تطبيق الإملاء) و**TinyASR** (خادم تحويل الكلام إلى نص) على حاسوبك. اضغط مع الاستمرار على **Alt الأيسر**، تحدث، ثم أفلت: يُكتب النص عند المؤشر. بعد التنزيل الأول يعمل الإملاء دون إنترنت، ويبقى صوتك على جهازك.

### المتطلبات

- نظام Windows 10 أو Windows 11 بمعمارية 64 بت.
- أداة Windows PowerShell 5.1 (مدمج) أو PowerShell 7.
- تفعيل Windows Script Host / VBScript (مفعّل افتراضيًا في Windows 10/11).
- اتصال بالإنترنت للتثبيت الأول وتنزيل حزم اللغة.
- مساحة فارغة حوالي 300–600 ميجابايت.
- صلاحيات المسؤول **اختيارية** (تلزم فقط لتعطيل تحديثات Hex التلقائية لجميع المستخدمين).

### البدء السريع

1. نزّل المستودع من GitHub (**Code → Download ZIP**) وفكّ ضغطه في مجلد عادي.
2. أبقِ `SETUP.bat` بجوار مجلد `lib`.
3. انقر نقرًا مزدوجًا على `SETUP.bat`. إذا ظهر تحذير SmartScreen فاختر **More info → Run anyway**.
4. اختر **1 Install or update** ثم اضغط Enter.
5. أغلق Hex إذا كان يعمل؛ سيتحقق المثبّت من ذلك.
6. عند طلب التنزيل راجع اسم الملف وحجمه: اكتب **Y** للتنزيل أو **N** للإلغاء.
7. اكتب رمز لغتك (`ar`، `en`، `fa`، `ru`، `de`، `fr`، `es`، `zh`...) ثم Enter، أو اضغط Enter لاختيار `en`.
8. اختر تشغيل TinyASR Server تلقائيًا مع Windows أو يدويًا من قائمة ابدأ.
9. اختر تعطيل تحديثات Hex التلقائية (مستحسن؛ يتطلب مسؤولًا لسياسة الجهاز).
10. بعد الانتهاء افتح **Hex Dictation** من قائمة ابدأ، اضغط **Alt الأيسر**، تحدث ثم أفلت.

### القائمة الرئيسية

- الخيار **1 Install or update** — تثبيت أو تحديث أو إصلاح؛ يعيد استخدام الملفات الموثقة.
- الخيار **2 Check installation** — فحص للقراءة فقط: الملفات، الاختصارات، إعدادات Hex، النموذج، الخادم وطريقة البدء.
- الخيار **3 Clean uninstall** — إزالة Lerni Typist. إذا وُجد تثبيت رسمي لـ Hex يسأل منفصلًا عن إزالته أيضًا (الافتراضي: الإبقاء عليه).
- الخيار **4 Check TinyASR server status** — حالة الخادم، مستخدم المنفذ 8092 وعمليات `tinyasr-server.exe`.
- الخيار **5 Stop TinyASR server** — يوقف خادم Lerni Typist فقط دون التأثير على البرامج الأخرى.
- بعد كل عملية: اكتب **0** للعودة إلى القائمة أو اضغط **Enter** للخروج.

### الخيارات والمواقع

```powershell
.\SETUP.bat -DisableUpdates
.\SETUP.bat -InstallDir "D:\apps\lerni-typist"
```

الخيار `-HexChannel stable` غير مدعوم لأن Hex المستقر لا يحتوي Remote Dictation. المسارات الافتراضية: `%LOCALAPPDATA%\lerni-typist`، الإعدادات `%APPDATA%\hex\settings.json`، النسخة الاحتياطية `settings.json.bak`، واختصارات مجلد **Lerni Typist** في قائمة ابدأ. تُحفظ تجزئات SHA-256 في `lerni-typist-checksums.json` لإعادة استخدام الملفات عند تعذر GitHub API. تُتحقق التنزيلات قبل الاستبدال؛ وتتطلب النماذج/VAD بيانات وصفية أو تجزئات محفوظة.

### التحديث والإزالة

- أغلق Hex من علبة النظام قبل التحديث أو الإزالة.
- تُعاد استخدام الملفات السليمة؛ وعند اختلاف الإصدار يُعرض الحجم وتُطلب **K** للإبقاء أو **D** للتنزيل.
- تزيل عملية الإلغاء ملفات Lerni Typist والاختصارات وبدء التشغيل وعملية الخادم ومفاتيح Hex الخاصة بـ Lerni والسياسة التي أنشأتها Lerni. يُحتفظ بـ `settings.json.bak` للاستعادة اليدوية.
- عند وجود Hex رسمي: **Y** يحذف مجلد التطبيق والاختصارات التي تشير داخله والإعدادات/النسخة الاحتياطية ومفاتيح سياسة Hex وسجلات إلغاء التثبيت المطابقة وقيم تشغيل Run؛ **N** يبقيه. حذف سياسة HKLM يحتاج صلاحيات مسؤول.

### استكشاف الأخطاء

- **تحذير SmartScreen**: More info → Run anyway.
- **لم يُعثر على السكربت**: فكّ ضغط المستودع كاملًا وأبقِ `SETUP.bat` بجوار `lib`.
- **تطبيق Hex قيد التشغيل**: أغلقه من علبة النظام.
- **المنفذ 8092 مستخدم**: استخدم الخيار **5** أو أغلق البرنامج الآخر.
- **الخادم لا يبدأ**: راجع `...\tinyasr\lerni-typist-server.log` وجرّب اختصار **TinyASR Server**.
- **الاختصار لا يعمل**: الخيار **2** يتحقق من هدف الاختصار ومعاملاته.
- **سكربت Windows Script Host معطّل**: اطلب من المسؤول تفعيله أو شغّل `lerni-typist-start-server.bat` يدويًا.
- **تعذر تعطيل تحديث Hex**: شغّل المثبّت كمسؤول أو اضبط `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1`.

### للمتقدمين والترخيص

السكربت الرئيسي `lib\lerni-typist.ps1` (UTF-8 مع BOM) ويُشغّل عبر `SETUP.bat`. يستمع الخادم على `127.0.0.1:8092`؛ المشغّل المخفي `tinyasr\lerni-typist-start-server.vbs` عبر `wscript.exe //nologo` مع توفر مشغّل `.bat` المرئي. تُكتب إعدادات Hex بصيغة JSON متداخلة في `settings.json` بدون BOM. الاختبارات في `tests\lerni-typist.tests.ps1` وتُشغّل عبر `pwsh -File tests\lerni-typist.tests.ps1` أو `powershell.exe -File ...`. يستخدم المشروع **ترخيص MIT**: قصير ومتسامح ومناسب لأداة تثبيت صغيرة مفتوحة المصدر، دون ضمان؛ وتبقى Hex وTinyASR والنماذج تحت تراخيصها الخاصة.

---

## Credits and disclaimer

- **Lerni Typist** setup script and documentation by Learnamuse.
- **Hex** by Anomaly — downloaded separately; see its own license and terms.
- **TinyASR** server/models by their respective authors — downloaded separately; see their own licenses.
- This repository contains only the Windows setup helper, tests, banner, and documentation. It does not bundle third-party binaries or models.

If something here is unclear or a step fails, open the setup menu and choose **2 Check installation** first; it shows exactly what is missing or misconfigured.