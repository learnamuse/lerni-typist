<p align="center">
  <img src="assets/banner.jpeg" alt="Lerni Typist - Easy Voice Typing and Dictation Setup" width="100%">
</p>

<p align="center">
  <a href="https://github.com/learnamuse/lerni-typist"><img src="https://img.shields.io/badge/GitHub-learnamuse%2Flerni--typist-181717?logo=github&logoColor=white" alt="GitHub repository"></a>
  <img src="https://img.shields.io/badge/platform-Windows%2010%2F11%20x64-0078D4?logo=windows&logoColor=white" alt="Windows 10/11 x64">
  <img src="https://img.shields.io/badge/PowerShell-5.1%20%7C%207-5391FE?logo=powershell&logoColor=white" alt="PowerShell 5.1 or 7">
  <img src="https://img.shields.io/badge/version-1.0.0-brightgreen" alt="Version 1.0.0">
  <img src="https://img.shields.io/badge/local%20%26%20offline-after%20setup-brightgreen" alt="Local and offline after setup">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT License"></a>
</p>

<p align="center">
  <a href="#en">English</a> · <a href="#fr">Français</a> · <a href="#de">Deutsch</a> · <a href="#es">Español</a> ·
  <a href="#ru">Русский</a> · <a href="#zh">中文</a> · <a href="#fa">فارسی</a> · <a href="#ar">العربية</a>
</p>

---

## <a id="en"></a>English

### 🎙️ What is Lerni Typist?

**Lerni Typist** is a one-click Windows setup for local voice typing and dictation. It installs and connects two tools for you:

- **[Hex](https://github.com/anomalyco/hex)** — the dictation app and tray interface.
- **[TinyASR](https://github.com/dkaraush/tinyasr)** — local speech-to-text models and runtime, served by the [TinyASR server](https://github.com/tikhomirov/tinyasr-server) on your own computer.

Hold **left Alt**, speak, and release. Your speech is transcribed locally and pasted at your cursor.

> 🔒 **Your voice stays on your computer.** After the first download, dictation works offline. No account, no cloud transcription, no subscription. Internet is needed only to download the tools and model packs.

### ✨ Why use it?

- **Easy for non-technical users:** no commands, no manual settings files, no developer setup.
- **Local and private:** audio is sent to `127.0.0.1` on your own PC, not to a cloud service.

### 🚀 Quick start (non-technical guide)

1. [Download Lerni-Typist-v1.0.0.zip](https://github.com/learnamuse/lerni-typist/releases/download/v1.0.0/Lerni-Typist-v1.0.0.zip) and extract it to a normal folder.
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

### 🔁 After a restart

TinyASR Server must be running for dictation to work, and it may stop when Windows restarts.

- If you chose automatic start, wait a few seconds after signing in; the server starts in the background.
- If you chose manual start, open **Lerni Typist → TinyASR Server** from the Start Menu and wait a few seconds.
- Then open **Lerni Typist → Hex Dictation** from the Start Menu.
- If dictation does nothing, run `SETUP.bat`, choose **2 Check installation**, and make sure the TinyASR server is running.

### 🧭 Main menu

Run `SETUP.bat` again at any time. The menu has five choices:

| Choice | What it does |
| --- | --- |
| **1 Install or update** | Installs or repairs Lerni Typist. Reuses verified existing files and offers to update older ones. |
| **2 Check installation** | Read-only check: files, shortcuts, Hex settings, model pack, server status, startup mode. |
| **3 Clean uninstall** | Removes Lerni Typist files, shortcuts, startup entry, server process, and settings. If an official Hex install is also found, it asks separately whether to remove it too (default: keep). |
| **4 Check TinyASR server status** | Shows health, which process uses port 8092, and any running `tinyasr-server.exe` processes. |
| **5 Stop TinyASR server** | Stops Lerni Typist's own server process without touching other programs. |

After every flow: type **0** to return to the main menu, or press **Enter** to exit.

### 📦 What gets installed and where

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

### 🔄 Updating or reinstalling

1. Quit Hex from the tray.
2. Run `SETUP.bat` and choose **1 Install or update**.
3. Existing files that pass checksum verification are reused.
4. Older or different Hex, TinyASR server, VAD, and language model files show their sizes and ask **K** to keep or **D** to download.
5. Your existing Hex settings are merged, not wiped. A backup is kept at `settings.json.bak`.
6. The final check verifies files, checksums, Hex version, settings, launcher files, shortcuts, and server startup.

### 🧹 Clean uninstall

Choose **3 Clean uninstall** from the menu.

- Lerni Typist files, shortcuts, startup entry, background server, temp setup file, Lerni-owned Hex keys, and policy entries created by Lerni Typist are removed.
- `%APPDATA%\hex\settings.json.bak` is kept as a manual fallback; current settings are cleaned in place.
- If an official Hex install is present (`%APPDATA%\hex` or `Hex.lnk`), the uninstall asks separately: **Y** removes official Hex app files, shortcuts pointing inside Hex, settings/backup, Hex policy registry keys, matching uninstall entries, and Hex startup values; **N** (or Enter) keeps it.
- `HKLM` policy removal requires Administrator; without it, uninstall warns and lists the remaining key as a leftover.

### 🛠️ Troubleshooting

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

### 📄 License

This project uses the **MIT License** (see [LICENSE](LICENSE)). MIT was chosen because Lerni Typist is small Windows setup tooling meant to be easy to inspect, run, modify, and share; it is short, permissive, allows commercial and private use, and only requires preserving the copyright/license notice. It comes with no warranty. Third-party tools downloaded by the setup (Hex, TinyASR, models) remain under their own licenses.

---

## <a id="fr"></a>Français

### 🎙️ Qu’est-ce que Lerni Typist ?

**Lerni Typist** est un installateur Windows en un clic pour la dictée vocale locale. Il installe et connecte [Hex](https://github.com/anomalyco/hex) (l’application de dictée) et [TinyASR](https://github.com/dkaraush/tinyasr) (moteur et modèles de transcription locaux) via le [serveur TinyASR](https://github.com/tikhomirov/tinyasr-server) sur votre ordinateur. Maintenez **Alt gauche**, parlez, relâchez : le texte est collé à votre curseur. Après le premier téléchargement, la dictée fonctionne hors ligne ; votre voix reste sur votre PC.

### 🚀 Démarrage rapide

1. [Téléchargez Lerni-Typist-v1.0.0.zip](https://github.com/learnamuse/lerni-typist/releases/download/v1.0.0/Lerni-Typist-v1.0.0.zip) et extrayez-le dans un dossier normal.
2. Gardez `SETUP.bat` à côté du dossier `lib`.
3. Double-cliquez sur `SETUP.bat`. Si SmartScreen prévient, cliquez sur **More info → Run anyway**.
4. Choisissez **1 Install or update** puis appuyez sur Entrée.
5. Fermez Hex s’il est ouvert. Le setup le vérifie.
6. Quand un téléchargement est proposé, vérifiez le nom et la taille, puis tapez **Y** pour télécharger ou **N** pour annuler.
7. Tapez le code de votre langue (`en`, `fr`, `de`, `es`, `ru`, `zh`, `fa`, `ar`, etc.) puis Entrée, ou Entrée pour `en`.
8. Choisissez si TinyASR Server démarre automatiquement avec Windows ou manuellement depuis le menu Démarrer.
9. Choisissez si vous désactivez les mises à jour automatiques de Hex (recommandé ; nécessite Administrateur pour la politique machine).
10. À la fin, lancez **Hex Dictation** depuis le menu Démarrer, maintenez **Alt gauche**, parlez et relâchez.

### 🔁 Après un redémarrage

Le serveur TinyASR doit être en cours d’exécution pour que la dictée fonctionne ; il peut s’arrêter au redémarrage de Windows.

- Si vous avez choisi le démarrage automatique, attendez quelques secondes après la connexion ; le serveur démarre en arrière-plan.
- Si vous avez choisi le démarrage manuel, ouvrez **Lerni Typist → TinyASR Server** dans le menu Démarrer et attendez quelques secondes.
- Ouvrez ensuite **Lerni Typist → Hex Dictation** dans le menu Démarrer.
- Si la dictée ne fait rien, lancez `SETUP.bat`, choisissez **2 Check installation** et vérifiez que le serveur TinyASR fonctionne.

### 🧭 Menu principal

| Choix | Ce qu’il fait |
| --- | --- |
| **1 Install or update** | Installe ou répare Lerni Typist. Réutilise les fichiers vérifiés existants et propose de mettre à jour les anciens. |
| **2 Check installation** | Vérification en lecture seule : fichiers, raccourcis, réglages Hex, pack de modèles, état du serveur, mode de démarrage. |
| **3 Clean uninstall** | Supprime les fichiers Lerni Typist, raccourcis, entrée de démarrage, processus serveur et réglages. Si une installation officielle de Hex est trouvée, demande séparément s’il faut la supprimer aussi (par défaut : la conserver). |
| **4 Check TinyASR server status** | Affiche l’état du serveur, le processus qui utilise le port 8092 et les processus `tinyasr-server.exe` en cours. |
| **5 Stop TinyASR server** | Arrête uniquement le processus serveur de Lerni Typist sans toucher aux autres programmes. |

Après chaque action : tapez **0** pour revenir au menu, ou **Entrée** pour quitter.

### 📦 Emplacements

| Élément | Emplacement par défaut |
| --- | --- |
| Fichiers Lerni Typist | `%LOCALAPPDATA%\lerni-typist` |
| Serveur TinyASR + packs de modèles | `%LOCALAPPDATA%\lerni-typist\tinyasr` |
| Réglages Hex | `%APPDATA%\hex\settings.json` |
| Sauvegarde des réglages Hex | `%APPDATA%\hex\settings.json.bak` |
| Raccourcis du menu Démarrer | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Lerni Typist` |
| Raccourci de démarrage automatique (facultatif) | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\lerni-typist-start-server.lnk` |
| Empreintes des fichiers enregistrées | `%LOCALAPPDATA%\lerni-typist\lerni-typist-checksums.json` |
| Pointeur du dossier d’installation | `%LOCALAPPDATA%\lerni-typist-install-root.txt` |
| Journal du serveur | `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` |

Si une installation officielle de Hex est trouvée dans `%APPDATA%\hex` et que sa version correspond, le setup la réutilise au lieu de télécharger une seconde copie.

### 🔄 Mise à jour et désinstallation

- Quittez Hex depuis la barre d’état système avant toute mise à jour ou désinstallation.
- Les fichiers valides sont conservés ; les versions différentes demandent **K** (garder) ou **D** (télécharger), avec la taille affichée.
- La désinstallation supprime les fichiers Lerni Typist, raccourcis, démarrage automatique, processus serveur, clés Hex propres à Lerni et politique créée par Lerni. `settings.json.bak` est conservé comme secours manuel.
- Si Hex officiel est présent, répondez **Y** pour tout supprimer (dossier, raccourcis pointant dans Hex, réglages/sauvegarde, clés de politique Hex, entrées de désinstallation correspondantes, valeurs Run), ou **N** pour le garder. Supprimer une clé HKLM demande Administrateur.

### 🛠️ Dépannage

| Problème | Que faire |
| --- | --- |
| Avertissement SmartScreen à l’ouverture de `SETUP.bat` | Cliquez sur **More info → Run anyway**. Le script est du PowerShell simple dans ce dépôt. |
| « Setup script not found next to this launcher » | Vous avez téléchargé seulement `SETUP.bat`. Extrayez tout le dépôt et gardez `SETUP.bat` à côté de `lib`. |
| « Hex is running » | Faites un clic droit sur l’icône Hex dans la barre système, quittez-le, puis relancez le lanceur. |
| « Port 8092 is already in use » | Un autre programme, ou un ancien serveur TinyASR, utilise le port. Utilisez l’option **5 Stop TinyASR server** ou fermez l’autre programme. |
| Le serveur TinyASR n’a pas démarré | Consultez `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log`, puis essayez le raccourci **TinyASR Server** du menu Démarrer. |
| Le raccourci ne fait rien | Lancez **2 Check installation**. Il vérifie la cible et les arguments du raccourci. |
| Windows Script Host est désactivé | Demandez à votre administrateur d’activer Windows Script Host/VBScript, ou lancez manuellement le fichier visible `lerni-typist-start-server.bat` dans le dossier `tinyasr`. |
| Le réglage de mise à jour automatique n’a pas pu être enregistré | Lancez le setup en Administrateur, ou demandez à un administrateur de définir `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1`. |
| Le téléchargement échoue ou expire | Vérifiez votre connexion Internet et réessayez. Le setup ne remplace jamais un fichier qui fonctionne avant que le nouveau téléchargement soit vérifié. |
| Téléchargement du modèle ou du serveur bloqué quand l’API GitHub est limitée | La réutilisation fonctionne si une installation précédente a enregistré les empreintes ; sinon attendez et réessayez plus tard. |

### 📄 Licence

Ce projet utilise la **licence MIT** (voir [LICENSE](LICENSE)). Elle a été choisie parce que Lerni Typist est un petit outil d’installation Windows facile à inspecter, exécuter, modifier et partager ; elle est courte, permissive, autorise les usages privés et commerciaux, et exige seulement de conserver la mention de copyright/licence. Elle ne fournit aucune garantie. Les outils tiers téléchargés par le setup (Hex, TinyASR, modèles) restent sous leurs propres licences.

---

## <a id="de"></a>Deutsch

### 🎙️ Was ist Lerni Typist?

**Lerni Typist** ist eine Ein-Klick-Windows-Installation für lokales Diktieren per Sprache. Sie installiert und verbindet [Hex](https://github.com/anomalyco/hex) (Diktier-App) und [TinyASR](https://github.com/dkaraush/tinyasr) (lokale Speech-to-Text-Engine und -Modelle), bereitgestellt vom [TinyASR-Server](https://github.com/tikhomirov/tinyasr-server). **Linke Alt** gedrückt halten, sprechen, loslassen – der Text wird an der Cursorposition eingefügt. Nach dem ersten Download funktioniert das Diktieren offline; die Sprache bleibt auf dem eigenen PC.

### 🚀 Schnellstart

1. [Lerni-Typist-v1.0.0.zip herunterladen](https://github.com/learnamuse/lerni-typist/releases/download/v1.0.0/Lerni-Typist-v1.0.0.zip) und in einen normalen Ordner entpacken.
2. `SETUP.bat` neben dem Ordner `lib` behalten.
3. `SETUP.bat` doppelklicken. Bei SmartScreen: **More info → Run anyway**.
4. **1 Install or update** wählen und Enter drücken.
5. Hex vorher beenden, falls es läuft.
6. Bei Datei-Downloads Namen und Größe prüfen: **Y** zum Herunterladen, **N** zum Abbrechen.
7. Sprachcode eingeben (`en`, `de`, `fr`, `es`, `ru`, `zh`, `fa`, `ar` usw.) und Enter drücken, oder Enter für `en`.
8. Wählen, ob TinyASR Server automatisch mit Windows oder nur manuell über das Startmenü startet.
9. Optional Hex-Auto-Updates deaktivieren (empfohlen; für die Richtlinie sind Administratorrechte erforderlich).
10. Nach Abschluss **Hex Dictation** aus dem Startmenü starten, **linke Alt** halten, sprechen, loslassen.

### 🔁 Nach einem Neustart

Der TinyASR-Server muss laufen, damit das Diktieren funktioniert; er kann bei einem Windows-Neustart beendet werden.

- Bei automatischem Start: Nach der Anmeldung einige Sekunden warten; der Server startet im Hintergrund.
- Bei manuellem Start: **Lerni Typist → TinyASR Server** im Startmenü öffnen und einige Sekunden warten.
- Danach **Lerni Typist → Hex Dictation** im Startmenü öffnen.
- Wenn das Diktieren nichts tut: `SETUP.bat` starten, **2 Check installation** wählen und prüfen, ob der TinyASR-Server läuft.

### 🧭 Hauptmenü

| Auswahl | Was es macht |
| --- | --- |
| **1 Install or update** | Installiert oder repariert Lerni Typist. Wiederverwendet geprüfte vorhandene Dateien und bietet Updates für ältere an. |
| **2 Check installation** | Reine Prüfung: Dateien, Verknüpfungen, Hex-Einstellungen, Modellpaket, Serverstatus, Startmodus. |
| **3 Clean uninstall** | Entfernt Lerni-Typist-Dateien, Verknüpfungen, Autostart-Eintrag, Serverprozess und Einstellungen. Falls eine offizielle Hex-Installation gefunden wird, fragt es separat, ob Hex ebenfalls entfernt werden soll (Standard: behalten). |
| **4 Check TinyASR server status** | Zeigt Zustand, welcher Prozess Port 8092 nutzt und laufende `tinyasr-server.exe`-Prozesse. |
| **5 Stop TinyASR server** | Beendet nur den Lerni-Typist-Serverprozess, nicht andere Programme. |

Danach: **0** zum Zurückkehren zum Menü oder **Enter** zum Beenden.

### 📦 Speicherorte

| Element | Standardort |
| --- | --- |
| Lerni-Typist-Dateien | `%LOCALAPPDATA%\lerni-typist` |
| TinyASR-Server + Modellpakete | `%LOCALAPPDATA%\lerni-typist\tinyasr` |
| Hex-Einstellungen | `%APPDATA%\hex\settings.json` |
| Hex-Einstellungen-Backup | `%APPDATA%\hex\settings.json.bak` |
| Startmenü-Verknüpfungen | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Lerni Typist` |
| Optionale Autostart-Verknüpfung | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\lerni-typist-start-server.lnk` |
| Gespeicherte Dateiprüfsummen | `%LOCALAPPDATA%\lerni-typist\lerni-typist-checksums.json` |
| Zeiger auf den Installationsordner | `%LOCALAPPDATA%\lerni-typist-install-root.txt` |
| Serverprotokoll | `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` |

Wenn eine vorhandene offizielle Hex-Installation unter `%APPDATA%\hex` gefunden wird und ihre Version passt, verwendet das Setup sie wieder, statt eine zweite Kopie herunterzuladen.

### 🔄 Aktualisieren und deinstallieren

- Hex vorher über das Tray beenden.
- Gültige Dateien werden wiederverwendet; abweichende Versionen fragen mit Größenangabe nach **K** (behalten) oder **D** (herunterladen).
- Die Deinstallation entfernt Lerni-Typist-Dateien, Verknüpfungen, Autostart, Serverprozess, Lerni-eigene Hex-Schlüssel und von Lerni gesetzte Richtlinien. `settings.json.bak` bleibt als manueller Notfall-Backup erhalten.
- Bei offizieller Hex-Installation: **Y** löscht Hex-Ordner, passende Verknüpfungen, Einstellungen/Backup, Hex-Richtlinienschlüssel, passende Uninstall-Einträge und Hex-Autostartwerte; **N** behält Hex. Das Entfernen von HKLM-Richtlinien erfordert Administratorrechte.

### 🛠️ Fehlerbehebung

| Problem | Was tun |
| --- | --- |
| SmartScreen-Warnung beim Öffnen von `SETUP.bat` | **More info → Run anyway** anklicken. Das Skript ist einfaches PowerShell in diesem Repository. |
| „Setup script not found next to this launcher“ | Sie haben nur `SETUP.bat` heruntergeladen. Entpacken Sie das ganze Repository und lassen Sie `SETUP.bat` neben `lib`. |
| „Hex is running“ | Rechtsklick auf das Hex-Symbol im Tray, beenden, dann den Launcher erneut ausführen. |
| „Port 8092 is already in use“ | Ein anderes Programm oder ein alter TinyASR-Server nutzt den Port. Menüpunkt **5 Stop TinyASR server** verwenden oder das andere Programm schließen. |
| TinyASR-Server startet nicht | `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` prüfen, dann die Startmenü-Verknüpfung **TinyASR Server** testen. |
| Verknüpfung tut nichts | **2 Check installation** ausführen. Es prüft Ziel und Argumente der Verknüpfung. |
| Windows Script Host ist deaktiviert | Administrator bitten, Windows Script Host/VBScript zu aktivieren, oder die sichtbare `lerni-typist-start-server.bat` im Ordner `tinyasr` manuell starten. |
| Auto-Update-Einstellung konnte nicht gespeichert werden | Setup als Administrator ausführen oder einen Administrator bitten, `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1` zu setzen. |
| Download schlägt fehl oder läuft ab | Internetverbindung prüfen und erneut versuchen. Das Setup ersetzt nie eine funktionierende Datei, bevor der neue Download geprüft ist. |
| Modell- oder Server-Download blockiert bei rate-limitiertem GitHub-API | Die Wiederverwendung funktioniert, wenn eine frühere Installation Prüfsummen-Metadaten gespeichert hat; sonst später erneut versuchen. |

### 📄 Lizenz

Dieses Projekt verwendet die **MIT-Lizenz** (siehe [LICENSE](LICENSE)). MIT wurde gewählt, weil Lerni Typist kleines Windows-Setup-Tooling ist, das leicht zu prüfen, auszuführen, zu ändern und zu teilen sein soll; sie ist kurz, permissiv, erlaubt kommerzielle und private Nutzung und verlangt nur die Beibehaltung des Copyright-/Lizenzhinweises. Sie kommt ohne Gewährleistung. Von den Setup heruntergeladene Drittanbieter-Tools (Hex, TinyASR, Modelle) behalten ihre eigenen Lizenzen.

---

## <a id="es"></a>Español

### 🎙️ ¿Qué es Lerni Typist?

**Lerni Typist** es un instalador de Windows de un clic para dictado por voz local. Instala y conecta [Hex](https://github.com/anomalyco/hex) (la app de dictado) y [TinyASR](https://github.com/dkaraush/tinyasr) (motor y modelos locales de transcripción), mediante el [servidor TinyASR](https://github.com/tikhomirov/tinyasr-server), en tu PC. Mantén **Alt izquierdo**, habla y suelta: el texto se pega en el cursor. Tras la primera descarga, el dictado funciona sin conexión; tu voz permanece en tu ordenador.

### 🚀 Inicio rápido

1. [Descarga Lerni-Typist-v1.0.0.zip](https://github.com/learnamuse/lerni-typist/releases/download/v1.0.0/Lerni-Typist-v1.0.0.zip) y extráelo en una carpeta normal.
2. Mantén `SETUP.bat` junto a la carpeta `lib`.
3. Haz doble clic en `SETUP.bat`. Si SmartScreen avisa, pulsa **More info → Run anyway**.
4. Elige **1 Install or update** y pulsa Enter.
5. Cierra Hex si está abierto; el setup lo comprueba.
6. Antes de descargar, revisa nombre y tamaño: escribe **Y** para descargar o **N** para cancelar.
7. Escribe el código de tu idioma (`en`, `es`, `fr`, `de`, `ru`, `zh`, `fa`, `ar`, etc.) y pulsa Enter, o Enter para `en`.
8. Elige si TinyASR Server se inicia automáticamente con Windows o manualmente desde el menú Inicio.
9. Decide si desactivar las actualizaciones automáticas de Hex (recomendado; requiere Administrador para la política del equipo).
10. Al terminar, abre **Hex Dictation** desde el menú Inicio, mantén **Alt izquierdo**, habla y suelta.

### 🔁 Después de reiniciar

El servidor TinyASR debe estar en ejecución para que funcione el dictado; puede detenerse al reiniciar Windows.

- Si elegiste el inicio automático, espera unos segundos tras iniciar sesión; el servidor arranca en segundo plano.
- Si elegiste el inicio manual, abre **Lerni Typist → TinyASR Server** en el menú Inicio y espera unos segundos.
- Después abre **Lerni Typist → Hex Dictation** en el menú Inicio.
- Si el dictado no hace nada, ejecuta `SETUP.bat`, elige **2 Check installation** y comprueba que el servidor TinyASR esté funcionando.

### 🧭 Menú principal

| Opción | Qué hace |
| --- | --- |
| **1 Install or update** | Instala o repara Lerni Typist. Reutiliza archivos verificados existentes y ofrece actualizar los antiguos. |
| **2 Check installation** | Revisión de solo lectura: archivos, accesos directos, ajustes de Hex, paquete de modelos, estado del servidor y modo de inicio. |
| **3 Clean uninstall** | Elimina archivos de Lerni Typist, accesos directos, entrada de inicio, proceso del servidor y ajustes. Si también encuentra una instalación oficial de Hex, pregunta por separado si eliminarla (por defecto: conservar). |
| **4 Check TinyASR server status** | Muestra el estado, qué proceso usa el puerto 8092 y los procesos `tinyasr-server.exe` en ejecución. |
| **5 Stop TinyASR server** | Detiene solo el proceso del servidor de Lerni Typist sin tocar otros programas. |

Después de cada flujo: escribe **0** para volver al menú o pulsa **Enter** para salir.

### 📦 Rutas

| Elemento | Ubicación predeterminada |
| --- | --- |
| Archivos de Lerni Typist | `%LOCALAPPDATA%\lerni-typist` |
| Servidor TinyASR + paquetes de modelos | `%LOCALAPPDATA%\lerni-typist\tinyasr` |
| Ajustes de Hex | `%APPDATA%\hex\settings.json` |
| Copia de ajustes de Hex | `%APPDATA%\hex\settings.json.bak` |
| Accesos directos del menú Inicio | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Lerni Typist` |
| Acceso directo opcional de autoinicio | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\lerni-typist-start-server.lnk` |
| Sumas de comprobación guardadas | `%LOCALAPPDATA%\lerni-typist\lerni-typist-checksums.json` |
| Puntero de carpeta de instalación | `%LOCALAPPDATA%\lerni-typist-install-root.txt` |
| Registro del servidor | `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` |

Si se encuentra una instalación oficial de Hex en `%APPDATA%\hex` y su versión coincide, el setup la reutiliza en lugar de descargar una segunda copia.

### 🔄 Actualizar y desinstalar

- Cierra Hex desde la bandeja antes de actualizar o desinstalar.
- Los archivos válidos se reutilizan; versiones distintas preguntan **K** (conservar) o **D** (descargar) mostrando el tamaño.
- La desinstalación elimina archivos de Lerni Typist, accesos directos, autoinicio, proceso del servidor, claves de Hex de Lerni y políticas creadas por Lerni. `settings.json.bak` se conserva como respaldo manual.
- Si existe Hex oficial: **Y** elimina carpeta, accesos directos dentro de Hex, ajustes/copia, claves de política Hex, entradas de desinstalación coincidentes y valores de inicio Run; **N** lo conserva. Borrar políticas HKLM requiere Administrador.

### 🛠️ Solución de problemas

| Problema | Qué hacer |
| --- | --- |
| Aviso de SmartScreen al abrir `SETUP.bat` | Pulsa **More info → Run anyway**. El script es PowerShell simple en este repositorio. |
| «Setup script not found next to this launcher» | Descargaste solo `SETUP.bat`. Extrae todo el repositorio y deja `SETUP.bat` junto a `lib`. |
| «Hex is running» | Haz clic derecho en el icono de Hex en la bandeja, ciérralo y vuelve a ejecutar el lanzador. |
| «Port 8092 is already in use» | Otro programa o un servidor TinyASR antiguo usa el puerto. Usa **5 Stop TinyASR server** o cierra el otro programa. |
| El servidor TinyASR no inició | Revisa `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` y prueba el acceso directo **TinyASR Server** del menú Inicio. |
| El acceso directo no hace nada | Ejecuta **2 Check installation**. Comprueba el destino y los argumentos del acceso directo. |
| Windows Script Host está deshabilitado | Pide al administrador que active Windows Script Host/VBScript o ejecuta manualmente `lerni-typist-start-server.bat` desde la carpeta `tinyasr`. |
| No se pudo guardar el ajuste de actualización automática | Ejecuta el setup como Administrador o pide a un administrador que establezca `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1`. |
| La descarga falla o agota el tiempo | Comprueba tu conexión a Internet y reintenta. El setup nunca reemplaza un archivo que funciona hasta que la nueva descarga pase la verificación. |
| Descarga de modelo o servidor bloqueada cuando la API de GitHub limita las peticiones | La reutilización funciona si una instalación anterior guardó los metadatos de comprobación; si no, espera y reintenta más tarde. |

### 📄 Licencia

Este proyecto usa la **licencia MIT** (ver [LICENSE](LICENSE)). Se eligió MIT porque Lerni Typist es una pequeña herramienta de instalación para Windows pensada para inspeccionar, ejecutar, modificar y compartir fácilmente; es corta, permisiva, permite uso privado y comercial, y solo exige conservar el aviso de copyright/licencia. Se entrega sin garantía. Las herramientas de terceros descargadas por el setup (Hex, TinyASR, modelos) mantienen sus propias licencias.

---

## <a id="ru"></a>Русский

### 🎙️ Что такое Lerni Typist?

**Lerni Typist** — установщик для Windows в один клик для локальной голосовой печати. Он устанавливает и связывает [Hex](https://github.com/anomalyco/hex) (приложение для диктовки) и [TinyASR](https://github.com/dkaraush/tinyasr) (локальный движок и модели распознавания речи), работающие через [сервер TinyASR](https://github.com/tikhomirov/tinyasr-server) на вашем компьютере. Удерживайте **левый Alt**, говорите и отпустите — текст вставится в позицию курсора. После первой загрузки диктовка работает без интернета; голос остаётся на компьютере.

### 🚀 Быстрый старт

1. [Скачайте Lerni-Typist-v1.0.0.zip](https://github.com/learnamuse/lerni-typist/releases/download/v1.0.0/Lerni-Typist-v1.0.0.zip) и распакуйте в обычную папку.
2. Оставьте `SETUP.bat` рядом с папкой `lib`.
3. Дважды щёлкните `SETUP.bat`. Если появилось предупреждение SmartScreen — **More info → Run anyway**.
4. Выберите **1 Install or update** и нажмите Enter.
5. Закройте Hex, если он запущен; установщик это проверит.
6. Перед загрузкой проверьте имя и размер файла: введите **Y** для скачивания или **N** для отмены.
7. Введите код языка (`en`, `ru`, `de`, `fr`, `es`, `zh`, `fa`, `ar` и т.д.) и нажмите Enter, либо Enter для `en`.
8. Выберите автозапуск TinyASR Server при входе в Windows или ручной запуск из меню Пуск.
9. Решите, отключать ли автообновления Hex (рекомендуется; для политики нужен администратор).
10. После завершения запустите **Hex Dictation** из меню Пуск, зажмите **левый Alt**, говорите и отпустите.

### 🔁 После перезапуска

Сервер TinyASR должен работать, чтобы диктовка функционировала; при перезапуске Windows он может остановиться.

- Если вы выбрали автозапуск, подождите несколько секунд после входа в систему; сервер запускается в фоне.
- Если вы выбрали ручной запуск, откройте **Lerni Typist → TinyASR Server** в меню Пуск и подождите несколько секунд.
- Затем откройте **Lerni Typist → Hex Dictation** в меню Пуск.
- Если диктовка ничего не делает, запустите `SETUP.bat`, выберите **2 Check installation** и убедитесь, что сервер TinyASR работает.

### 🧭 Главное меню

| Пункт | Что делает |
| --- | --- |
| **1 Install or update** | Устанавливает или исправляет Lerni Typist. Повторно использует проверенные существующие файлы и предлагает обновить старые. |
| **2 Check installation** | Проверка без изменений: файлы, ярлыки, настройки Hex, пакет моделей, состояние сервера, режим запуска. |
| **3 Clean uninstall** | Удаляет файлы Lerni Typist, ярлыки, автозапуск, процесс сервера и настройки. Если найдена официальная установка Hex, отдельно спрашивает, удалять ли её (по умолчанию — оставить). |
| **4 Check TinyASR server status** | Показывает состояние, какой процесс использует порт 8092, и запущенные процессы `tinyasr-server.exe`. |
| **5 Stop TinyASR server** | Останавливает только процесс сервера Lerni Typist, не затрагивая другие программы. |

После любого действия: введите **0** для возврата в меню или нажмите **Enter** для выхода.

### 📦 Расположение

| Элемент | Расположение по умолчанию |
| --- | --- |
| Файлы Lerni Typist | `%LOCALAPPDATA%\lerni-typist` |
| Сервер TinyASR + пакеты моделей | `%LOCALAPPDATA%\lerni-typist\tinyasr` |
| Настройки Hex | `%APPDATA%\hex\settings.json` |
| Резервная копия настроек Hex | `%APPDATA%\hex\settings.json.bak` |
| Ярлыки меню Пуск | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Lerni Typist` |
| Необязательный ярлык автозапуска | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\lerni-typist-start-server.lnk` |
| Сохранённые контрольные суммы файлов | `%LOCALAPPDATA%\lerni-typist\lerni-typist-checksums.json` |
| Указатель папки установки | `%LOCALAPPDATA%\lerni-typist-install-root.txt` |
| Журнал сервера | `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` |

Если существующая официальная установка Hex найдена в `%APPDATA%\hex` и её версия совпадает, установщик использует её вместо загрузки второй копии.

### 🔄 Обновление и удаление

- Закройте Hex через системный трей.
- Проверенные файлы сохраняются; для другой версии показывается размер и предлагается **K** (оставить) или **D** (скачать).
- Удаление убирает файлы Lerni Typist, ярлыки, автозапуск, процесс сервера, ключи Hex, созданные Lerni, и политику Lerni. `settings.json.bak` остаётся для ручного восстановления.
- При наличии официального Hex: **Y** удалит папку, ярлыки внутри Hex, настройки/бэкап, ключи политики Hex, подходящие записи удаления и значения автозапуска Run; **N** оставит Hex. Удаление политики HKLM требует прав администратора.

### 🛠️ Устранение неполадок

| Проблема | Что делать |
| --- | --- |
| Предупреждение SmartScreen при открытии `SETUP.bat` | Нажмите **More info → Run anyway**. Скрипт — обычный PowerShell из этого репозитория. |
| «Setup script not found next to this launcher» | Вы скачали только `SETUP.bat`. Распакуйте весь репозиторий и держите `SETUP.bat` рядом с `lib`. |
| «Hex is running» | Щёлкните правой кнопкой по значку Hex в трее, закройте его и снова запустите лаунчер. |
| «Port 8092 is already in use» | Порт занят другой программой или старым сервером TinyASR. Используйте пункт **5 Stop TinyASR server** или закройте другую программу. |
| Сервер TinyASR не запустился | Проверьте `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log`, затем попробуйте ярлык **TinyASR Server** в меню Пуск. |
| Ярлык ничего не делает | Запустите **2 Check installation**. Он проверит цель и аргументы ярлыка. |
| Windows Script Host отключён | Попросите администратора включить Windows Script Host/VBScript или запустите видимый `lerni-typist-start-server.bat` вручную из папки `tinyasr`. |
| Не удалось сохранить настройку автообновления | Запустите установщик от администратора или попросите администратора установить `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1`. |
| Загрузка не удалась или истекло время ожидания | Проверьте подключение к интернету и повторите. Установщик никогда не заменяет работающий файл, пока новая загрузка не пройдёт проверку. |
| Загрузка модели или сервера заблокирована при ограничении GitHub API | Повторное использование работает, если предыдущая установка сохранила метаданные контрольных сумм; иначе подождите и повторите позже. |

### 📄 Лицензия

Проект использует **лицензию MIT** (см. [LICENSE](LICENSE)). MIT выбран потому, что Lerni Typist — небольшой установщик для Windows, который легко проверить, запустить, изменить и распространять; лицензия короткая, разрешительная, допускает частное и коммерческое использование и требует лишь сохранить уведомление об авторских правах и лицензии. Гарантия не предоставляется. Сторонние инструменты, загружаемые установщиком (Hex, TinyASR, модели), сохраняют свои лицензии.

---

## <a id="zh"></a>中文

### 🎙️ 什么是 Lerni Typist？

**Lerni Typist** 是一个一键式 Windows 本地语音输入安装工具。它会安装并连接 [Hex](https://github.com/anomalyco/hex)（听写应用）和 [TinyASR](https://github.com/dkaraush/tinyasr)（本地语音识别引擎和模型），并由 [TinyASR 服务器](https://github.com/tikhomirov/tinyasr-server)在本机提供服务。按住 **左 Alt**，说话，然后松开，文字会自动粘贴到光标位置。首次下载完成后，听写可离线运行，语音数据停留在本机。

### 🚀 快速开始

1. [下载 Lerni-Typist-v1.0.0.zip](https://github.com/learnamuse/lerni-typist/releases/download/v1.0.0/Lerni-Typist-v1.0.0.zip) 并解压到普通文件夹。
2. 保持 `SETUP.bat` 与 `lib` 文件夹在同一目录。
3. 双击 `SETUP.bat`。如果 SmartScreen 提示，点击 **More info → Run anyway**。
4. 选择 **1 Install or update** 并按回车。
5. 如果 Hex 正在运行，请先从托盘退出。
6. 下载前会显示文件名和大小；输入 **Y** 确认下载，输入 **N** 取消。
7. 输入语言代码（如 `en`、`zh`、`ja`、`fr`、`de`、`ru`、`fa`、`ar` 等）并回车，或直接回车选择 `en`。
8. 选择 TinyASR Server 随 Windows 自动启动，或仅从开始菜单手动启动。
9. 决定是否关闭 Hex 自动更新（推荐；全局策略需要管理员权限）。
10. 完成后从开始菜单打开 **Hex Dictation**，按住 **左 Alt**，说话并松开。

### 🔁 重启之后

听写需要 TinyASR 服务器保持运行；Windows 重启后服务器可能会停止。

- 如果选择了自动启动，登录后稍等几秒；服务器会在后台启动。
- 如果选择了手动启动，请从开始菜单打开 **Lerni Typist → TinyASR Server**，并稍等几秒。
- 然后从开始菜单打开 **Lerni Typist → Hex Dictation**。
- 如果听写没有反应，运行 `SETUP.bat`，选择 **2 Check installation**，并确认 TinyASR 服务器正在运行。

### 🧭 主菜单

| 选项 | 作用 |
| --- | --- |
| **1 Install or update** | 安装或修复 Lerni Typist。复用已校验的现有文件，并提示更新旧文件。 |
| **2 Check installation** | 只读检查：文件、快捷方式、Hex 设置、模型包、服务器状态和启动方式。 |
| **3 Clean uninstall** | 删除 Lerni Typist 文件、快捷方式、启动项、服务器进程和设置。若发现官方 Hex 安装，会单独询问是否一并删除（默认保留）。 |
| **4 Check TinyASR server status** | 显示健康状态、占用 8092 端口的进程以及正在运行的 `tinyasr-server.exe` 进程。 |
| **5 Stop TinyASR server** | 仅停止 Lerni Typist 自己的服务器进程，不影响其他程序。 |

每个流程结束后：输入 **0** 返回主菜单，或按 **Enter** 退出。

### 📦 位置

| 项目 | 默认位置 |
| --- | --- |
| Lerni Typist 文件 | `%LOCALAPPDATA%\lerni-typist` |
| TinyASR 服务器 + 模型包 | `%LOCALAPPDATA%\lerni-typist\tinyasr` |
| Hex 设置 | `%APPDATA%\hex\settings.json` |
| Hex 设置备份 | `%APPDATA%\hex\settings.json.bak` |
| 开始菜单快捷方式 | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Lerni Typist` |
| 可选自动启动快捷方式 | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\lerni-typist-start-server.lnk` |
| 已保存的文件校验值 | `%LOCALAPPDATA%\lerni-typist\lerni-typist-checksums.json` |
| 安装文件夹指针 | `%LOCALAPPDATA%\lerni-typist-install-root.txt` |
| 服务器日志 | `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` |

如果在 `%APPDATA%\hex` 发现现有官方 Hex 安装且版本匹配，安装程序会复用它，而不会下载第二份副本。

### 🔄 更新与卸载

- 更新或卸载前先从托盘完全退出 Hex。
- 校验通过的文件会复用；版本不同时会显示大小并询问 **K**（保留）或 **D**（下载）。
- 卸载会删除 Lerni Typist 文件、快捷方式、启动项、后台服务器、Lerni 写入的 Hex 设置和策略；`settings.json.bak` 会保留供手动恢复。
- 若存在官方 Hex：输入 **Y** 会删除其程序文件夹、指向 Hex 的快捷方式、设置/备份、Hex 策略注册表键、相关卸载项和 Run 启动值；输入 **N** 则保留。删除 HKLM 策略需要管理员权限。

### 🛠️ 故障排查

| 问题 | 解决方法 |
| --- | --- |
| 打开 `SETUP.bat` 时出现 SmartScreen 警告 | 点击 **More info → Run anyway**。该脚本是本仓库中的纯 PowerShell 脚本。 |
| 「Setup script not found next to this launcher」 | 你可能只下载了 `SETUP.bat`。请解压完整仓库，并保持 `SETUP.bat` 与 `lib` 相邻。 |
| 「Hex is running」 | 右键点击托盘中的 Hex 图标，退出 Hex，然后重新运行启动器。 |
| 「Port 8092 is already in use」 | 端口被其他程序或旧的 TinyASR 服务器占用。请使用菜单 **5 Stop TinyASR server**，或关闭占用程序。 |
| TinyASR 服务器未启动 | 查看 `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log`，然后尝试开始菜单 **TinyASR Server** 快捷方式。 |
| 快捷方式无效 | 运行 **2 Check installation**。它会检查快捷方式的目标和参数。 |
| Windows Script Host 被禁用 | 请管理员启用 Windows Script Host/VBScript，或手动运行 `tinyasr` 文件夹中可见的 `lerni-typist-start-server.bat`。 |
| 无法保存自动更新设置 | 以管理员身份运行安装程序，或请管理员设置 `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1`。 |
| 下载失败或超时 | 检查网络连接并重试。安装程序在新下载通过校验之前绝不会替换正常工作的文件。 |
| GitHub API 限流时模型或服务器下载被阻止 | 如果之前的安装保存了校验元数据，可复用现有文件；否则请稍后重试。 |

### 📄 许可证

本项目采用 **MIT 许可证**（见 [LICENSE](LICENSE)）。选择 MIT 是因为 Lerni Typist 是小型 Windows 安装工具，便于检查、运行、修改和分享；该许可证简短、宽松，允许私人和商业使用，只要求保留版权/许可声明，且不提供担保。安装程序下载的第三方工具（Hex、TinyASR、模型）仍遵循各自许可证。

---

## <a id="fa"></a>فارسی

### 🎙️ برنامهٔ Lerni Typist چیست؟

**برنامهٔ Lerni Typist** یک نصب‌کنندهٔ تک‌کلیکی ویندوز برای تایپ صوتی و دیکتهٔ محلی است. این ابزار [Hex](https://github.com/anomalyco/hex) (برنامهٔ دیکته) و [TinyASR](https://github.com/dkaraush/tinyasr) (موتور و مدل‌های تبدیل گفتار به متن) را روی رایانهٔ شما نصب و متصل می‌کند و [سرور TinyASR](https://github.com/tikhomirov/tinyasr-server) را برای پردازش محلی اجرا می‌کند. کلید **Alt چپ** را نگه دارید، صحبت کنید و رها کنید؛ متن در محل نشانگر درج می‌شود. پس از دانلود اولیه، دیکته بدون اینترنت کار می‌کند و صدای شما روی رایانهٔ خودتان می‌ماند.

### 🚀 شروع سریع

1. [دانلود Lerni-Typist-v1.0.0.zip](https://github.com/learnamuse/lerni-typist/releases/download/v1.0.0/Lerni-Typist-v1.0.0.zip) و سپس استخراج در یک پوشهٔ معمولی.
2. فایل `SETUP.bat` را کنار پوشهٔ `lib` نگه دارید.
3. روی `SETUP.bat` دوبار کلیک کنید. اگر SmartScreen هشدار داد: **More info → Run anyway**.
4. گزینهٔ **1 Install or update** را انتخاب و Enter کنید.
5. اگر Hex باز است، آن را از سینی سیستم ببندید؛ نصب‌کننده این را بررسی می‌کند.
6. هنگام درخواست دانلود، نام و حجم فایل را ببینید و برای دانلود **Y** و برای لغو **N** را تایپ کنید.
7. کد زبان خود را وارد کنید (مثل `fa`، `en`، `ar`، `ru`، `de`، `fr`، `es`، `zh`) و Enter بزنید، یا برای `en` فقط Enter بزنید.
8. انتخاب کنید TinyASR Server با ویندوز خودکار شروع شود یا دستی از منوی Start اجرا شود.
9. تصمیم بگیرید بروزرسانی خودکار Hex غیرفعال شود (توصیه‌شده؛ برای سیاست سیستمی به Administrator نیاز است).
10. پس از پایان، از منوی Start برنامهٔ **Hex Dictation** را باز کنید، **Alt چپ** را نگه دارید، صحبت کنید و رها کنید.

### 🔁 پس از راه‌اندازی مجدد

برای کار کردن دیکته، سرور TinyASR باید در حال اجرا باشد؛ ممکن است با راه‌اندازی مجدد Windows متوقف شود.

- اگر شروع خودکار را انتخاب کرده‌اید، چند ثانیه پس از ورود صبر کنید؛ سرور در پس‌زمینه شروع می‌شود.
- اگر شروع دستی را انتخاب کرده‌اید، از منوی Start گزینهٔ **Lerni Typist → TinyASR Server** را باز کنید و چند ثانیه صبر کنید.
- سپس از منوی Start گزینهٔ **Lerni Typist → Hex Dictation** را باز کنید.
- اگر دیکته کاری انجام نداد، فایل `SETUP.bat` را اجرا کنید، گزینهٔ **2 Check installation** را انتخاب کنید و مطمئن شوید سرور TinyASR در حال اجراست.

### 🧭 منوی اصلی

| گزینه | کار |
| --- | --- |
| گزینهٔ **1 Install or update** | نصب یا تعمیر Lerni Typist. فایل‌های تأییدشدهٔ موجود دوباره استفاده می‌شوند و برای نسخه‌های قدیمی بروزرسانی پیشنهاد می‌شود. |
| گزینهٔ **2 Check installation** | بررسی فقط‌خواندنی: فایل‌ها، میان‌برها، تنظیمات Hex، بستهٔ مدل، وضعیت سرور و حالت شروع خودکار. |
| گزینهٔ **3 Clean uninstall** | حذف فایل‌های Lerni Typist، میان‌برها، ورودی شروع خودکار، پردازش سرور و تنظیمات. اگر نصب رسمی Hex هم پیدا شود، جداگانه می‌پرسد آیا آن هم حذف شود (پیش‌فرض: نگه‌داشتن). |
| گزینهٔ **4 Check TinyASR server status** | نمایش وضعیت سرور، پردازشی که از پورت 8092 استفاده می‌کند و پردازش‌های در حال اجرای `tinyasr-server.exe`. |
| گزینهٔ **5 Stop TinyASR server** | فقط پردازش سرور Lerni Typist را متوقف می‌کند و به برنامه‌های دیگر کاری ندارد. |

پس از هر مرحله: **0** برای بازگشت به منوی اصلی، یا **Enter** برای خروج.

### 📦 مسیرها

| مورد | مسیر پیش‌فرض |
| --- | --- |
| فایل‌های Lerni Typist | `%LOCALAPPDATA%\lerni-typist` |
| سرور TinyASR + بسته‌های مدل | `%LOCALAPPDATA%\lerni-typist\tinyasr` |
| تنظیمات Hex | `%APPDATA%\hex\settings.json` |
| پشتیبان تنظیمات Hex | `%APPDATA%\hex\settings.json.bak` |
| میان‌برهای منوی Start | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Lerni Typist` |
| میان‌بر اختیاری شروع خودکار | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\lerni-typist-start-server.lnk` |
| هش‌های ذخیره‌شدهٔ فایل‌ها | `%LOCALAPPDATA%\lerni-typist\lerni-typist-checksums.json` |
| اشاره‌گر پوشهٔ نصب | `%LOCALAPPDATA%\lerni-typist-install-root.txt` |
| گزارش سرور | `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` |

اگر نصب رسمی Hex در `%APPDATA%\hex` پیدا شود و نسخهٔ آن یکسان باشد، نصب‌کننده به‌جای دانلود نسخهٔ دوم از همان استفاده می‌کند.

### 🔄 بروزرسانی و حذف

- قبل از بروزرسانی یا حذف، Hex را از سینی سیستم ببندید.
- فایل‌های سالم دوباره استفاده می‌شوند؛ برای نسخهٔ متفاوت، حجم نمایش داده می‌شود و **K** (نگه‌داشتن) یا **D** (دانلود) پرسیده می‌شود.
- حذف نصب، فایل‌های Lerni Typist، میان‌برها، شروع خودکار، پردازش سرور، کلیدهای Hex مربوط به Lerni و سیاست ایجادشده توسط Lerni را پاک می‌کند. فایل `settings.json.bak` برای بازیابی دستی باقی می‌ماند.
- اگر Hex رسمی موجود است: **Y** پوشهٔ برنامه، میان‌برهای داخل Hex، تنظیمات/پشتیبان، کلیدهای سیاست Hex، ورودی‌های حذف مرتبط و مقادیر Run را پاک می‌کند؛ **N** آن را نگه می‌دارد. حذف سیاست HKLM به Administrator نیاز دارد.

### 🛠️ رفع اشکال

| مشکل | راه‌حل |
| --- | --- |
| هشدار SmartScreen هنگام باز کردن `SETUP.bat` | روی **More info → Run anyway** کلیک کنید. اسکریپت، PowerShell ساده در همین مخزن است. |
| «Setup script not found next to this launcher» | فقط `SETUP.bat` را دانلود کرده‌اید. کل مخزن را استخراج کنید و `SETUP.bat` را کنار `lib` نگه دارید. |
| «Hex is running» | روی نماد Hex در سینی سیستم کلیک راست کنید، آن را ببندید و دوباره اجراکننده را اجرا کنید. |
| «Port 8092 is already in use» | برنامهٔ دیگری یا سرور قدیمی TinyASR از این پورت استفاده می‌کند. از گزینهٔ **5 Stop TinyASR server** استفاده کنید یا برنامهٔ دیگر را ببندید. |
| سرور TinyASR شروع نشد | فایل `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` را ببینید، سپس میان‌بر **TinyASR Server** در منوی Start را امتحان کنید. |
| میان‌بر کار نمی‌کند | گزینهٔ **2 Check installation** را اجرا کنید. هدف و آرگومان‌های میان‌بر را بررسی می‌کند. |
| سرویس Windows Script Host غیرفعال است | از مدیر بخواهید Windows Script Host/VBScript را فعال کند، یا فایل قابل‌مشاهدهٔ `lerni-typist-start-server.bat` را در پوشهٔ `tinyasr` دستی اجرا کنید. |
| تنظیم بروزرسانی خودکار ذخیره نشد | نصب‌کننده را با Administrator اجرا کنید یا از مدیر بخواهید مقدار `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1` را تنظیم کند. |
| دانلود شکست خورد یا زمان آن تمام شد | اتصال اینترنت را بررسی و دوباره تلاش کنید. نصب‌کننده تا زمانی که دانلود جدید تأیید نشود، هرگز فایل سالم را جایگزین نمی‌کند. |
| دانلود مدل یا سرور وقتی API گیت‌هاب محدود است مسدود می‌شود | اگر نصب قبلی متادیتای هش‌ها را ذخیره کرده باشد، استفادهٔ مجدد کار می‌کند؛ در غیر این صورت بعداً دوباره تلاش کنید. |

### 📄 مجوز

این پروژه از **مجوز MIT** استفاده می‌کند (به [LICENSE](LICENSE) مراجعه کنید). MIT انتخاب شد چون Lerni Typist ابزار نصب کوچک ویندوزی است که باید به‌راحتی بررسی، اجرا، تغییر و به اشتراک گذاشته شود؛ کوتاه و آزاد است، استفادهٔ خصوصی و تجاری را اجازه می‌دهد و فقط حفظ اعلان حق نشر/مجوز را لازم می‌داند. هیچ ضمانتی ندارد. ابزارهای شخص ثالث که توسط نصب‌کننده دانلود می‌شوند (Hex، TinyASR و مدل‌ها) مجوزهای خودشان را دارند.

---

## <a id="ar"></a>العربية

### 🎙️ ما هو Lerni Typist؟

**برنامج Lerni Typist** هو مثبّت Windows بنقرة واحدة للكتابة الصوتية والإملاء المحلي. يثبّت ويربط [Hex](https://github.com/anomalyco/hex) (تطبيق الإملاء) مع [TinyASR](https://github.com/dkaraush/tinyasr) (محرّك ونماذج تحويل الكلام إلى نص المحلية) على حاسوبك، عبر [خادم TinyASR](https://github.com/tikhomirov/tinyasr-server) للتشغيل المحلي. اضغط مع الاستمرار على **Alt الأيسر**، تحدث، ثم أفلت: يُكتب النص عند المؤشر. بعد التنزيل الأول يعمل الإملاء دون إنترنت، ويبقى صوتك على جهازك.

### 🚀 البدء السريع

1. [تنزيل Lerni-Typist-v1.0.0.zip](https://github.com/learnamuse/lerni-typist/releases/download/v1.0.0/Lerni-Typist-v1.0.0.zip) ثم فكّ ضغطه في مجلد عادي.
2. أبقِ `SETUP.bat` بجوار مجلد `lib`.
3. انقر نقرًا مزدوجًا على `SETUP.bat`. إذا ظهر تحذير SmartScreen فاختر **More info → Run anyway**.
4. اختر **1 Install or update** ثم اضغط Enter.
5. أغلق Hex إذا كان يعمل؛ سيتحقق المثبّت من ذلك.
6. عند طلب التنزيل راجع اسم الملف وحجمه: اكتب **Y** للتنزيل أو **N** للإلغاء.
7. اكتب رمز لغتك (`ar`، `en`، `fa`، `ru`، `de`، `fr`، `es`، `zh`...) ثم Enter، أو اضغط Enter لاختيار `en`.
8. اختر تشغيل TinyASR Server تلقائيًا مع Windows أو يدويًا من قائمة ابدأ.
9. اختر تعطيل تحديثات Hex التلقائية (مستحسن؛ يتطلب مسؤولًا لسياسة الجهاز).
10. بعد الانتهاء افتح **Hex Dictation** من قائمة ابدأ، اضغط **Alt الأيسر**، تحدث ثم أفلت.

### 🔁 بعد إعادة التشغيل

يجب أن يعمل خادم TinyASR حتى يعمل الإملاء؛ وقد يتوقف عند إعادة تشغيل Windows.

- إذا اخترت بدء التشغيل التلقائي، فانتظر بضع ثوانٍ بعد تسجيل الدخول؛ يبدأ الخادم في الخلفية.
- إذا اخترت البدء اليدوي، افتح **Lerni Typist → TinyASR Server** من قائمة ابدأ وانتظر بضع ثوانٍ.
- ثم افتح **Lerni Typist → Hex Dictation** من قائمة ابدأ.
- إذا لم يعمل الإملاء، شغّل `SETUP.bat` واختر **2 Check installation** وتأكد من أن خادم TinyASR يعمل.

### 🧭 القائمة الرئيسية

| الخيار | ما يفعله |
| --- | --- |
| الخيار **1 Install or update** | يثبّت أو يصلح Lerni Typist. يعيد استخدام الملفات الموثقة الموجودة ويقترح تحديث القديمة. |
| الخيار **2 Check installation** | فحص للقراءة فقط: الملفات، الاختصارات، إعدادات Hex، حزمة النماذج، حالة الخادم وطريقة البدء. |
| الخيار **3 Clean uninstall** | يزيل ملفات Lerni Typist والاختصارات وبدء التشغيل وعملية الخادم والإعدادات. إذا وُجد تثبيت رسمي لـ Hex يسأل منفصلًا عن إزالته أيضًا (الافتراضي: الإبقاء عليه). |
| الخيار **4 Check TinyASR server status** | يعرض حالة الخادم والعملية التي تستخدم المنفذ 8092 وعمليات `tinyasr-server.exe` قيد التشغيل. |
| الخيار **5 Stop TinyASR server** | يوقف عملية خادم Lerni Typist فقط دون التأثير على البرامج الأخرى. |

بعد كل عملية: اكتب **0** للعودة إلى القائمة أو اضغط **Enter** للخروج.

### 📦 المواقع

| العنصر | الموقع الافتراضي |
| --- | --- |
| ملفات Lerni Typist | `%LOCALAPPDATA%\lerni-typist` |
| خادم TinyASR + حزم النماذج | `%LOCALAPPDATA%\lerni-typist\tinyasr` |
| إعدادات Hex | `%APPDATA%\hex\settings.json` |
| نسخة إعدادات Hex الاحتياطية | `%APPDATA%\hex\settings.json.bak` |
| اختصارات قائمة ابدأ | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Lerni Typist` |
| اختصار بدء التشغيل الاختياري | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\lerni-typist-start-server.lnk` |
| تجزئات الملفات المحفوظة | `%LOCALAPPDATA%\lerni-typist\lerni-typist-checksums.json` |
| مؤشر مجلد التثبيت | `%LOCALAPPDATA%\lerni-typist-install-root.txt` |
| سجل الخادم | `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` |

إذا وُجد تثبيت رسمي لـ Hex في `%APPDATA%\hex` وكان إصداره مطابقًا، يعيد المثبّت استخدامه بدل تنزيل نسخة ثانية.

### 🔄 التحديث والإزالة

- أغلق Hex من علبة النظام قبل التحديث أو الإزالة.
- تُعاد استخدام الملفات السليمة؛ وعند اختلاف الإصدار يُعرض الحجم وتُطلب **K** للإبقاء أو **D** للتنزيل.
- تزيل عملية الإلغاء ملفات Lerni Typist والاختصارات وبدء التشغيل وعملية الخادم ومفاتيح Hex الخاصة بـ Lerni والسياسة التي أنشأتها Lerni. يُحتفظ بـ `settings.json.bak` للاستعادة اليدوية.
- عند وجود Hex رسمي: **Y** يحذف مجلد التطبيق والاختصارات التي تشير داخله والإعدادات/النسخة الاحتياطية ومفاتيح سياسة Hex وسجلات إلغاء التثبيت المطابقة وقيم تشغيل Run؛ **N** يبقيه. حذف سياسة HKLM يحتاج صلاحيات مسؤول.

### 🛠️ استكشاف الأخطاء

| المشكلة | ما تفعله |
| --- | --- |
| تحذير SmartScreen عند فتح `SETUP.bat` | انقر **More info → Run anyway**. السكربت هو PowerShell بسيط في هذا المستودع. |
| «Setup script not found next to this launcher» | نزّلت `SETUP.bat` فقط. فكّ ضغط المستودع كاملًا وأبقِ `SETUP.bat` بجوار `lib`. |
| «Hex is running» | انقر بزر الفأرة الأيمن على أيقونة Hex في علبة النظام، أغلقه، ثم أعد تشغيل المشغّل. |
| «Port 8092 is already in use» | برنامج آخر أو خادم TinyASR قديم يستخدم المنفذ. استخدم الخيار **5 Stop TinyASR server** أو أغلق البرنامج الآخر. |
| لم يبدأ خادم TinyASR | راجع `%LOCALAPPDATA%\lerni-typist\tinyasr\lerni-typist-server.log` ثم جرّب اختصار **TinyASR Server** في قائمة ابدأ. |
| الاختصار لا يعمل | شغّل **2 Check installation**. يتحقق من هدف الاختصار ومعاملاته. |
| سكربت Windows Script Host معطّل | اطلب من المسؤول تفعيل Windows Script Host/VBScript أو شغّل `lerni-typist-start-server.bat` المرئي يدويًا من مجلد `tinyasr`. |
| تعذر حفظ إعداد التحديث التلقائي | شغّل المثبّت كمسؤول أو اطلب من المسؤول ضبط `HKLM\SOFTWARE\Policies\Anomaly\Hex\DisableUpdates = 1`. |
| فشل التنزيل أو انتهت المهلة | تحقق من اتصال الإنترنت وأعد المحاولة. لا يستبدل المثبّت أبدًا ملفًا يعمل قبل أن ينجح التحقق من التنزيل الجديد. |
| تعطّل تنزيل النموذج أو الخادم عند تقييد GitHub API | تعمل إعادة الاستخدام إذا حفظ تثبيت سابق بيانات التجزئة؛ وإلا فانتظر وأعد المحاولة لاحقًا. |

### 📄 الترخيص

يستخدم هذا المشروع **ترخيص MIT** (راجع [LICENSE](LICENSE)). اختير MIT لأن Lerni Typist أداة تثبيت صغيرة لنظام Windows يسهل فحصها وتشغيلها وتعديلها ومشاركتها؛ فهو قصير ومتسامح ويسمح بالاستخدام الخاص والتجاري ولا يشترط سوى الحفاظ على إشعار حقوق النشر/الترخيص. يأتي دون ضمان. تبقى الأدوات الخارجية التي ينزّلها المثبّت (Hex وTinyASR والنماذج) تحت تراخيصها الخاصة.

---

## Credits and disclaimer

- **Lerni Typist** setup script and documentation by Learnamuse.
- **Hex** by Anomaly — downloaded separately; see its own license and terms.
- **TinyASR** server/models by their respective authors — downloaded separately; see their own licenses.
- This repository contains only the Windows setup helper, tests, banner, and documentation. It does not bundle third-party binaries or models.

If something here is unclear or a step fails, open the setup menu and choose **2 Check installation** first; it shows exactly what is missing or misconfigured.