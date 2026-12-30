<# 
.SYNOPSIS
    Lerni Typist - one-click setup: Hex + TinyASR server for local voice dictation.
    Run in PowerShell (no admin needed). Creates a portable, self-contained install.

.DESCRIPTION
    - Downloads Hex (dev by default; has Remote Dictation support)
    - Downloads TinyASR server + English model pack
    - Writes Hex settings to use TinyASR via Custom API (merges, backs up)
    - Creates Start Menu shortcuts, and auto-starts the TinyASR server at login
    - If an older Lerni Typist Hex exists, asks: keep it or download the new one (shows size)
    - Asks whether to disable Hex auto-updates (or pass -DisableUpdates to skip the prompt;
      an elevated shell is needed for the HKLM policy key)

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\lib\lerni-typist.ps1

.EXAMPLE
    .\SETUP.bat
    Double-click launcher: runs this script and keeps the window open at the end.
#>

[CmdletBinding()]
param(
    [switch]$DisableUpdates,
    [string]$InstallDir = "$env:LOCALAPPDATA\lerni-typist",
    [ValidateSet("dev", "stable")]
    [string]$HexChannel = "dev"
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
# Windows PowerShell 5.1 can default to TLS 1.0; GitHub/anoma.ly need 1.2+.
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

# Clean exit on any failure: plain message, red, no PowerShell stack trace.
trap {
    Write-Host ""
    Write-Host "  Setup failed" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "  Fix the issue above, then run the setup again." -ForegroundColor DarkGray
    exit 1
}

try { $Host.UI.RawUI.WindowTitle = "Lerni Typist Setup" } catch { }

$script:StepNo = 0
$script:StepTotal = 9
$script:WarnCount = 0

# ──────────────────────────────────────────────
# Helpers: mascot banner, step reporting + verification
# ──────────────────────────────────────────────
function Show-Banner {
    # Green bear mascot. Braille art requires this file to stay UTF-8 with BOM (PS 5.1 reads BOM-less as ANSI).
    $bear = @'
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⣀⣀⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣴⡾⠟⠛⠉⠉⠛⠻⢷⣦⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣴⡿⠋⠀⠀⠀⠀⠀⣠⣴⣶⣿⣿⣦⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢰⣿⠀⠀⠀⠀⠀⢠⣾⠟⠉⠀⠀⠀⢿⣇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⣧⣀⣀⣀⣀⣀⣿⡃⠀⠀⠀⠀⠀⢸⣿⠀⠀⠀⠀⠀⠀⠀⠀⣀⡀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⣤⣶⡾⠿⠛⠛⠋⠉⠉⠛⠛⠻⠿⣶⣤⣄⠀⢀⣾⠇⠀⠀⠀⠀⠀⠀⠠⢾⣽⡗⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⣴⡿⠛⠉⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠛⢿⣾⣏⠀⠀⠀⠀⠀⠀⠀⠀⠈⠉⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⣀⡀⠀⠀⠀⠀⣠⡾⠟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⢿⣦⡀⠀⠀⠀⠀⠀⠀⠀⠀⣀⣀⠀⠀⠀⠀⠀⠀
⠀⠀⢀⣤⣶⠿⠛⠛⠛⠿⣶⣦⣾⠟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⣿⡄⠀⠀⠀⠀⠀⠀⠈⢫⡿⠃⠀⠀⠀⠀⠀
⠀⣰⡿⠋⠁⠀⠀⠀⠀⠀⣴⡿⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠘⣿⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⢰⡿⠁⠀⠀⠀⠀⠀⠀⣼⡟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⣷⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⣿⡇⢀⣠⣴⣶⠶⣶⣶⡿⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢰⣾⣿⣷⡄⠀⠀⠀⠀⢘⣿⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⣿⣷⡿⠋⠁⠀⠀⠀⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠸⣿⣿⡿⠃⠀⠀⠀⠀⢸⡿⠀⠀⠀⣠⡶⠛⢻⠛⢶⡄⠀⠀⠀⠀
⠸⣿⡇⠀⠀⠀⠀⠀⣿⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⡠⠄⠀⠤⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣾⠇⠀⣠⡾⠋⠀⠀⠀⠓⠬⣿⠀⠀⠀⠀
⠀⠙⢿⣦⣄⡀⠀⠀⣿⡆⠀⠀⠀⠀⠀⠀⠀⠀⣀⣀⡀⠀⠀⠀⡴⢱⣿⣿⡆⠀⠈⡆⠀⠀⠀⠀⠀⠀⢀⣾⣿⣤⣴⡟⠁⠀⠀⠀⠀⠀⣼⡏⠀⠀⠀⠀
⠀⠀⠀⠉⠛⠛⠛⠛⢿⣇⠀⠀⠀⠀⠀⠀⠀⣼⣿⣿⣿⡄⠀⠀⠁⠀⣹⡏⠛⠛⢣⠁⠀⠀⠀⠀⢀⣰⣿⡏⠀⠀⠀⠀⠀⠀⠀⠀⢠⣾⠏⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠘⣿⡄⠀⠀⠀⠀⠀⠀⠘⠿⠿⠟⠀⠀⠘⠛⠻⢿⡅⠀⠈⠀⠀⠀⠀⣀⣴⣿⣿⠟⠁⠀⠀⢀⠀⠀⠀⠀⠀⢹⡇⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠘⣿⣄⠀⠀⠀⠀⠀⢀⣤⡾⠟⠛⠿⢶⣄⠀⠀⠀⠀⠀⠀⣀⣴⣾⠟⢉⣾⠃⠀⠀⠀⢀⣾⣁⠀⠀⠀⠀⣸⡇⠀⠀⠀⠀⠀⠀
⠀⠀⠀⢀⣴⠶⠀⠀⠀⠀⠈⢿⣧⣄⠀⠀⠀⣾⠏⠀⠀⠀⠀⠀⠙⣷⠀⢀⣠⣴⡾⠿⣻⣵⠀⣼⡇⠀⠀⠀⢀⣾⠃⠈⢣⠀⠀⠀⣿⣥⣴⣶⣦⣤⡀⠀
⠀⠀⠀⠈⠻⠶⠖⠀⠀⠀⠀⠀⠉⠻⢷⣦⣄⣻⣧⡀⠀⠀⠀⠀⠀⢻⡿⠟⠋⠁⠀⠀⢇⠀⠀⠘⣷⣤⣠⣴⠿⠃⠀⠀⢸⠀⠀⠀⠀⠀⠀⠀⠀⡍⣿⡄
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠙⠛⠛⢻⡟⠀⠀⠀⠀⣼⡇⠀⠀⠀⠀⠀⠈⠢⣀⡀⠀⠉⠉⠁⠀⠀⠀⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⢇⣾⠇
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠸⣧⡀⠀⢀⣴⡟⠛⠷⣦⣄⣀⣀⠀⠀⠀⠈⠉⠉⠀⠀⠈⠀⠀⠀⠀⠀⠀⠀⣀⣀⣀⣤⣴⡾⠋⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠛⠛⠛⠉⠀⠀⠀⠀⠉⠉⠛⠛⠛⠿⠿⠿⠿⠶⠶⠿⠿⠿⠿⠛⠛⠛⠛⠛⠉⠉⠁⠀⠀⠀⠀
'@
    Write-Host ""
    foreach ($line in ($bear -split "`r?`n")) {
        Write-Host "  $line" -ForegroundColor Green
    }
    Write-Host ""
    Write-Host "   L E R N I   T Y P I S T" -ForegroundColor Yellow
    Write-Host "   local voice dictation  |  Hex + TinyASR backend" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Install folder  " -NoNewline -ForegroundColor DarkGray
    Write-Host $InstallDir -ForegroundColor Gray
    Write-Host ("  " + ("-" * 58)) -ForegroundColor DarkGray
}
function Start-Step {
    param([string]$Title)
    $script:StepNo++
    Write-Host ""
    Write-Host "  [$($script:StepNo)/$($script:StepTotal)] $Title" -ForegroundColor Cyan
    Write-Host ("  " + ("-" * 58)) -ForegroundColor DarkGray
}
function Write-Ok   { param([string]$Msg) Write-Host "  [OK]  " -NoNewline -ForegroundColor Green; Write-Host $Msg }
function Write-Warn { param([string]$Msg) $script:WarnCount++; Write-Host "  [!]   " -NoNewline -ForegroundColor Yellow; Write-Host $Msg -ForegroundColor Yellow }
function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw "Verification failed: $Message" }
}
function Test-VersionOlder {
    # True when Hex version $A is older than $B. Handles "1.2.3" and "0.0.0-dev-2480" (dev = prerelease).
    param([string]$A, [string]$B)
    $pa = [regex]::Match($A, '^(\d+)\.(\d+)\.(\d+)(?:-dev-(\d+))?$')
    $pb = [regex]::Match($B, '^(\d+)\.(\d+)\.(\d+)(?:-dev-(\d+))?$')
    if (-not $pa.Success -or -not $pb.Success) { return $false }
    $na = @([int]$pa.Groups[1].Value, [int]$pa.Groups[2].Value, [int]$pa.Groups[3].Value, $(if ($pa.Groups[4].Success) { [int]$pa.Groups[4].Value } else { [int]::MaxValue }))
    $nb = @([int]$pb.Groups[1].Value, [int]$pb.Groups[2].Value, [int]$pb.Groups[3].Value, $(if ($pb.Groups[4].Success) { [int]$pb.Groups[4].Value } else { [int]::MaxValue }))
    for ($i = 0; $i -lt 4; $i++) {
        if ($na[$i] -lt $nb[$i]) { return $true }
        if ($na[$i] -gt $nb[$i]) { return $false }
    }
    return $false
}

function Get-GitBlobSha {
    # GitHub's contents API sha = git blob SHA-1 over "blob <size>\0" + content.
    param([string]$Path)
    $sha = [Security.Cryptography.SHA1]::Create()
    $stream = [IO.File]::OpenRead($Path)
    try {
        $header = [Text.Encoding]::ASCII.GetBytes("blob $($stream.Length)`0")
        $sink = New-Object byte[] 65536
        $sha.TransformBlock($header, 0, $header.Length, $sink, 0) | Out-Null
        $buffer = New-Object byte[] 65536
        while (($read = $stream.Read($buffer, 0, $buffer.Length)) -gt 0) {
            $sha.TransformBlock($buffer, 0, $read, $sink, 0) | Out-Null
        }
        $sha.TransformFinalBlock([byte[]]@(), 0, 0) | Out-Null
        return ([BitConverter]::ToString($sha.Hash) -replace '-', '').ToLowerInvariant()
    } finally {
        $stream.Dispose()
        $sha.Dispose()
    }
}

function Show-DownloadProgress {
    param([string]$Name, [long]$Done, [long]$Total, [double]$Seconds)
    $width = 28
    if ($Total -gt 0) {
        $pct = [int][Math]::Min(100, [Math]::Floor($Done * 100 / $Total))
        $bar = (('#' * [int][Math]::Round($width * $pct / 100)).PadRight($width, '.'))
        $text = "  .. $Name  [$bar] $('{0,3}' -f $pct)%  " + ("{0,6:N1}/{1:N1} MB" -f ($Done / 1MB), ($Total / 1MB))
    } else {
        $text = "  .. $Name  " + ("{0:N1} MB" -f ($Done / 1MB))
    }
    if ($Seconds -gt 0.5) { $text += ("  {0:N1} MB/s" -f (($Done / 1MB) / $Seconds)) }
    Write-Host ("`r" + $text.PadRight(78)) -NoNewline -ForegroundColor Cyan
}
function Clear-DownloadProgress { Write-Host ("`r" + (" " * 78) + "`r") -NoNewline }

function Download-File {
    param(
        [string]$Url,
        [string]$OutPath,
        [string]$ExpectedSha256 = "",
        [string]$ExpectedGitSha1 = "",
        [long]$ExpectedSize = 0
    )

    # Already there? Verify it against the expected checksum and keep it if it matches.
    if (Test-Path $OutPath) {
        $ok = $true
        $why = ""
        if ($ExpectedSize -gt 0 -and (Get-Item $OutPath).Length -ne $ExpectedSize) {
            $ok = $false; $why = "size mismatch"
        } elseif ($ExpectedSha256) {
            if ((Get-FileHash $OutPath -Algorithm SHA256).Hash.ToLower() -ne $ExpectedSha256.ToLower()) {
                $ok = $false; $why = "SHA-256 mismatch"
            }
        } elseif ($ExpectedGitSha1) {
            if ((Get-GitBlobSha $OutPath) -ne $ExpectedGitSha1.ToLower()) {
                $ok = $false; $why = "content hash mismatch"
            }
        }
        if ($ok) {
            if ($ExpectedSize -gt 0 -or $ExpectedSha256 -or $ExpectedGitSha1) {
                Write-Ok "Exists, verified: $OutPath"
            } else {
                Write-Warn "Exists, NOT verified (no checksum metadata): $OutPath"
            }
            return
        }
        Write-Warn "Existing file failed check ($why); downloading again: $OutPath"
    }

    Write-Host "  .. Downloading: $Url" -ForegroundColor DarkGray
    $partial = "$OutPath.partial"
    if (Test-Path $partial) { Remove-Item $partial -Force }
    $fileName = Split-Path $OutPath -Leaf
    $wc = [System.Net.WebClient]::new()
    $in = $null; $out = $null; $completed = $false
    try {
        $in = $wc.OpenRead($Url)
        $total = 0L
        if ($ExpectedSize -gt 0) { $total = $ExpectedSize }
        elseif ($wc.ResponseHeaders['Content-Length']) { $total = [long]$wc.ResponseHeaders['Content-Length'] }
        $out = [IO.File]::Create($partial)
        $buffer = New-Object byte[] 131072
        $done = 0L
        $sw = [Diagnostics.Stopwatch]::StartNew()
        $lastDraw = -1000L
        while (($n = $in.Read($buffer, 0, $buffer.Length)) -gt 0) {
            $out.Write($buffer, 0, $n)
            $done += $n
            if ($sw.ElapsedMilliseconds - $lastDraw -ge 200) {
                $lastDraw = $sw.ElapsedMilliseconds
                Show-DownloadProgress $fileName $done $total $sw.Elapsed.TotalSeconds
            }
        }
        $finalTotal = if ($total -gt 0) { $total } else { $done }
        Show-DownloadProgress $fileName $done $finalTotal $sw.Elapsed.TotalSeconds
        Clear-DownloadProgress
        $completed = $true
    } finally {
        if ($out) { $out.Dispose() }
        if ($in) { $in.Dispose() }
        $wc.Dispose()
        if (-not $completed) {
            Clear-DownloadProgress
            if (Test-Path $partial) { Remove-Item $partial -Force -ErrorAction SilentlyContinue }
        }
    }
    if (Test-Path $OutPath) { Remove-Item $OutPath -Force }
    Move-Item $partial $OutPath -Force

    if ($ExpectedSha256) {
        $actual = (Get-FileHash $OutPath -Algorithm SHA256).Hash.ToLower()
        if ($actual -ne $ExpectedSha256.ToLower()) {
            Remove-Item $OutPath -Force
            throw "SHA256 mismatch for $OutPath. Expected $ExpectedSha256, got $actual"
        }
        Write-Ok "SHA256 verified: $OutPath"
    } elseif ($ExpectedGitSha1) {
        $actual = Get-GitBlobSha $OutPath
        if ($actual -ne $ExpectedGitSha1.ToLower()) {
            Remove-Item $OutPath -Force
            throw "Content hash mismatch for $OutPath. Expected $ExpectedGitSha1, got $actual"
        }
        Write-Ok "Content hash verified: $OutPath"
    } elseif ($ExpectedSize -gt 0) {
        $actual = (Get-Item $OutPath).Length
        if ($actual -ne $ExpectedSize) {
            Remove-Item $OutPath -Force
            throw "Size mismatch for $OutPath. Expected $ExpectedSize, got $actual"
        }
        Write-Ok "Size verified: $OutPath"
    } else {
        Write-Warn "Downloaded but NOT verified (no checksum metadata): $OutPath"
    }
}

function Ensure-Dir { param([string]$Path) if (-not (Test-Path $Path)) { New-Item -ItemType Directory -Path $Path | Out-Null } }

# ──────────────────────────────────────────────
# 1. Pre-flight: Hex must be closed (it rewrites settings.json on exit)
# ──────────────────────────────────────────────
Show-Banner
Start-Step "Pre-flight: Hex closed, folders ready"
if (Get-Process -Name hex -ErrorAction SilentlyContinue) {
    throw "Hex is running. Quit Hex from the tray, then re-run this script."
}
Write-Ok "Hex is not running"

Ensure-Dir $InstallDir
Ensure-Dir "$InstallDir\hex"
Ensure-Dir "$InstallDir\tinyasr\models"
foreach ($d in @($InstallDir, "$InstallDir\hex", "$InstallDir\tinyasr\models")) {
    Assert-True (Test-Path $d) "Folder missing: $d"
}
Write-Ok "Folders ready under $InstallDir"

# ──────────────────────────────────────────────
# 2. Fetch Hex manifest (for current URLs + hashes)
# ──────────────────────────────────────────────
Start-Step "Resolve Hex $HexChannel manifest"
$manifestUrl = "https://anoma.ly/release/hex/desktop/$HexChannel.json"
$manifest = Invoke-RestMethod -Uri $manifestUrl -TimeoutSec 30
$ver = $manifest.release.version
$targets = $manifest.release.targets

Assert-True ($manifest.schema -eq 1) "unexpected manifest schema '$($manifest.schema)'"
Assert-True ($ver -match '^[0-9A-Za-z][0-9A-Za-z.+_-]{0,127}$') "unexpected version '$ver'"
foreach ($t in @("windows-x64", "windows-x64-cli")) {
    $entry = $targets.$t
    Assert-True ($entry -and $entry.url -and $entry.sha256 -match '^[0-9a-f]{64}$') "manifest target '$t' missing or invalid"
}

# PSCustomObject: use dotted names, not $targets["windows-x64"] (returns $null), and a
# typed [Uri] base — [Uri]::new(<string>, <string>) binds to the obsolete (string, bool) ctor.
$winExe = $targets.'windows-x64'
$winCli = $targets.'windows-x64-cli'
$manifestBase = [Uri]$manifestUrl
$hexExeUrl = [Uri]::new($manifestBase, $winExe.url).AbsoluteUri
$hexExeSha = $winExe.sha256
$hexCliUrl = [Uri]::new($manifestBase, $winCli.url).AbsoluteUri
$hexCliSha = $winCli.sha256
Assert-True ($hexExeUrl -match '^https://' -and $hexExeUrl -ne $manifestUrl) "Hex exe URL did not resolve: $hexExeUrl"
Assert-True ($hexCliUrl -match '^https://' -and $hexCliUrl -ne $manifestUrl) "Hex cli URL did not resolve: $hexCliUrl"
Write-Ok "Hex $ver ($HexChannel): windows-x64 + cli targets, SHA-256 present"

# Existing Hex: Lerni Typist copy first, else the official direct install (%APPDATA%\hex).
$hexDownloadBytes = 0L
if ($winExe.PSObject.Properties['size']) { $hexDownloadBytes += [long]$winExe.size }
if ($winCli.PSObject.Properties['size']) { $hexDownloadBytes += [long]$winCli.size }
$sizeText = if ($hexDownloadBytes -gt 0) { "download $('{0:N1}' -f ($hexDownloadBytes / 1MB)) MB" } else { "size unknown" }
$hexExePath = "$InstallDir\hex\hex.exe"
$hexCliPath = "$InstallDir\hex\hex.com"
$useExistingHex = $false
$foundHex = $null
$existingVer = $null
if (Test-Path $hexCliPath) {
    try { $existingVer = (& $hexCliPath --version 2>$null) -split '\s+' | Select-Object -Last 1 } catch { }
    if ($existingVer -eq $ver) {
        Write-Ok "Lerni Typist Hex already at $ver"
    } elseif ($existingVer) {
        $foundHex = [pscustomobject]@{ Source = 'Lerni Typist'; Version = $existingVer; Exe = $hexExePath; Cli = $hexCliPath }
    } else {
        Write-Warn "Existing files in $InstallDir look unusable; they will be re-downloaded."
    }
}
if (-not $foundHex -and -not $existingVer) {
    # Official direct install: %APPDATA%\hex\install.json + current-version + versions\<ver>\hex.exe.
    $appDataHex = "$env:APPDATA\hex"
    if ((Test-Path "$appDataHex\install.json") -and (Test-Path "$appDataHex\current-version")) {
        $officialVer = (Get-Content "$appDataHex\current-version" -Raw).Trim()
        $officialExe = Join-Path $appDataHex "versions\$officialVer\hex.exe"
        if (-not (Test-Path $officialExe)) {
            $latestDir = Get-ChildItem "$appDataHex\versions" -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
            if ($latestDir) { $officialExe = Join-Path $latestDir.FullName 'hex.exe'; $officialVer = $latestDir.Name }
        }
        $officialCli = Join-Path $appDataHex 'bin\hex.com'
        if (-not (Test-Path $officialCli)) { $officialCli = Join-Path $appDataHex "versions\$officialVer\hex.com" }
        if ($officialVer -and (Test-Path $officialExe) -and (Test-Path $officialCli)) {
            try {
                $probe = (& $officialCli --version 2>$null) -split '\s+' | Select-Object -Last 1
                if ($probe) { $officialVer = $probe }
            } catch { }
            $foundHex = [pscustomobject]@{ Source = 'installed'; Version = $officialVer; Exe = $officialExe; Cli = $officialCli }
        }
    }
}
if ($foundHex) {
    $relation = if (Test-VersionOlder $foundHex.Version $ver) { "Older" } else { "Different" }
    $label = if ($foundHex.Source -eq 'Lerni Typist') { "Lerni Typist Hex" } else { "Hex install" }
    Write-Host "  $relation ${label} found: $($foundHex.Version) at $(Split-Path $foundHex.Exe -Parent) (setup version: $ver, $sizeText)." -ForegroundColor Cyan
    $answer = "d"
    try {
        $answer = Read-Host "  [K]eep $($foundHex.Version) / [D]ownload $ver ($sizeText) [D]"
    } catch { }
    if ($answer -and ($answer.Trim() -match '^(k|keep)$')) {
        $useExistingHex = $true
        $hexExePath = $foundHex.Exe
        $hexCliPath = $foundHex.Cli
        Write-Warn "Keeping Hex $($foundHex.Version); $ver not downloaded. Remote Dictation may be missing or outdated in the old version."
    } else {
        Write-Ok "Will download Hex $ver ($sizeText)"
        if ($foundHex.Source -ne 'Lerni Typist') {
            Write-Warn "Existing Hex $($foundHex.Version) stays installed; Lerni Typist will use its own portable copy in $InstallDir."
        }
    }
}
$oldInstall = "$env:LOCALAPPDATA\hex-tinyasr"
if ($oldInstall -ne $InstallDir -and (Test-Path "$oldInstall\hex\hex.exe")) {
    Write-Warn "Old Lerni Typist folder found at $oldInstall (not used any more; safe to delete)."
}
$uninstallRoots = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
)
foreach ($root in $uninstallRoots) {
    $apps = Get-ItemProperty $root -ErrorAction SilentlyContinue | Where-Object {
        $_.PSObject.Properties['DisplayName'] -and $_.DisplayName -match '^Hex(\s|$)'
    }
    foreach ($app in $apps) {
        $where = if ($app.InstallLocation) { " at $($app.InstallLocation)" } else { "" }
        $installedVer = if ($app.DisplayVersion) { $app.DisplayVersion } else { "unknown version" }
        if ($app.DisplayVersion -eq $ver) {
            Write-Ok "Installed Hex matches $ver ($($app.DisplayName)$where)"
        } else {
            Write-Warn "Other Hex install found: $($app.DisplayName) $installedVer$where. Lerni Typist uses its own portable Hex $ver - start it from the 'Hex Dictation' shortcut, or uninstall the old Hex to avoid confusion."
        }
    }
}

# ──────────────────────────────────────────────
# 3. Hex portable + CLI: keep the old copy or download the manifest version
# ──────────────────────────────────────────────
if ($useExistingHex) {
    Start-Step "Keep existing Hex $($foundHex.Version)"
    Assert-True ((Test-Path $hexExePath) -and (Test-Path $hexCliPath)) "Existing Hex files missing"
    # Probe with hex.com (the console entry point) — hex.exe is GUI-only.
    $rawVersion = & $hexCliPath --version 2>$null
    Assert-True ($LASTEXITCODE -eq 0) "Hex CLI failed to start (exit $LASTEXITCODE)"
    $reported = ($rawVersion -split '\s+' | Select-Object -Last 1)
    Assert-True ($reported -eq $foundHex.Version) "existing Hex reports '$reported', expected '$($foundHex.Version)'"
    Write-Ok "Using existing Hex $reported at $(Split-Path $hexExePath -Parent) (download of $ver skipped)"
} else {
    Start-Step "Download Hex $ver ($sizeText)"
    # hex.com must sit next to hex.exe: it looks for sibling hex.exe and refuses to run otherwise.
    Download-File $hexExeUrl $hexExePath $hexExeSha
    Download-File $hexCliUrl $hexCliPath $hexCliSha

    Assert-True ((Test-Path $hexExePath) -and (Test-Path $hexCliPath)) "Hex files missing after download"
    # Probe with hex.com (the console entry point) — hex.exe is GUI-only.
    $rawVersion = & $hexCliPath --version 2>$null
    Assert-True ($LASTEXITCODE -eq 0) "Hex CLI failed to start (exit $LASTEXITCODE)"
    $reported = ($rawVersion -split '\s+' | Select-Object -Last 1)
    Assert-True ($reported -eq $ver) "downloaded Hex reports '$reported', expected '$ver'"
    Write-Ok "Hex $reported runs"
}

# ──────────────────────────────────────────────
# 4. Download TinyASR server + models (skips files already on disk that verify)
# ──────────────────────────────────────────────
Start-Step "Download TinyASR server + models"
$ghHeaders = @{ 'User-Agent' = 'lerni-typist-setup' }

# Server: latest release asset + its sha256/size from the GitHub API.
# shortcut: tracks /latest (auto-upgrades on re-run); pin a release when reproducibility matters
$serverAsset = $null
try {
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/tikhomirov/tinyasr-server/releases/latest" -Headers $ghHeaders -TimeoutSec 30
    $serverAsset = $release.assets | Where-Object { $_.name -eq 'tinyasr-server-windows-x86_64.exe' } | Select-Object -First 1
} catch {
    Write-Warn "Could not read TinyASR server release metadata: $($_.Exception.Message)"
}
$serverUrl = if ($serverAsset) { $serverAsset.browser_download_url } else { "https://github.com/tikhomirov/tinyasr-server/releases/latest/download/tinyasr-server-windows-x86_64.exe" }
$serverSha = if ($serverAsset -and $serverAsset.digest -like 'sha256:*') { $serverAsset.digest.Substring(7) } else { "" }
$serverSize = if ($serverAsset) { [long]$serverAsset.size } else { 0 }
$tinyasrServerPath = "$InstallDir\tinyasr\tinyasr-server.exe"
Download-File -Url $serverUrl -OutPath $tinyasrServerPath -ExpectedSha256 $serverSha -ExpectedSize $serverSize

# Models from dkaraush/tinyasr: contents API gives size + git blob SHA-1.
$modelInfo = @{}
try {
    $listing = Invoke-RestMethod -Uri "https://api.github.com/repos/dkaraush/tinyasr/contents/models" -Headers $ghHeaders -TimeoutSec 30
    foreach ($f in $listing) { $modelInfo[$f.name] = $f }
} catch {
    Write-Warn "Could not read TinyASR model metadata: $($_.Exception.Message)"
}
$modelBase = "https://raw.githubusercontent.com/dkaraush/tinyasr/main/models"
foreach ($name in @("en-ru-uk.tzf.gz", "silero_vad.onnx.gz")) {
    $info = $modelInfo[$name]
    $sha = if ($info) { $info.sha } else { "" }
    $size = if ($info) { [long]$info.size } else { 0 }
    Download-File -Url "$modelBase/$name" -OutPath "$InstallDir\tinyasr\models\$name" -ExpectedGitSha1 $sha -ExpectedSize $size
}
foreach ($f in @($tinyasrServerPath, "$InstallDir\tinyasr\models\en-ru-uk.tzf.gz", "$InstallDir\tinyasr\models\silero_vad.onnx.gz")) {
    Assert-True ((Test-Path $f) -and (Get-Item $f).Length -gt 0) "Missing or empty: $f"
}
Write-Ok "Server + 2 model files present"

# ──────────────────────────────────────────────
# 5. Write TinyASR server launcher (.bat)
# ──────────────────────────────────────────────
Start-Step "Write TinyASR launcher script"
$serverBat = @"
@echo off
set TINYASR_MODEL_DIR=%~dp0models
set PORT=8092
"%~dp0tinyasr-server.exe"
"@
$batPath = "$InstallDir\tinyasr\start-server.bat"
Set-Content -Path $batPath -Value $serverBat -Encoding ascii
$batText = Get-Content $batPath -Raw
Assert-True ($batText -match 'PORT=8092' -and $batText -match 'TINYASR_MODEL_DIR=%~dp0models') "start-server.bat content wrong"
Write-Ok "start-server.bat ready"

# ──────────────────────────────────────────────
# 6. Write Hex settings (Remote Dictation → TinyASR)
# ──────────────────────────────────────────────
Start-Step "Configure Hex: route dictation to TinyASR"
$hexSettingsDir = "$env:APPDATA\hex"
Ensure-Dir $hexSettingsDir
$settingsFile = "$hexSettingsDir\settings.json"

$settings = [ordered]@{
    "labs.remote_dictation"                   = $true
    "remote_transcription.backend"            = "custom"
    "remote_transcription.use_for.dictation"  = $true
    "remote_transcription.custom.provider_id" = ""
    "remote_transcription.custom.protocol"    = "openai-transcriptions"
    "remote_transcription.custom.base_url"    = "http://127.0.0.1:8092/v1"
    "remote_transcription.custom.model_id"    = "tinyasr"
    "transcription.language"                  = "en"
}

$merged = [ordered]@{}
if (Test-Path $settingsFile) {
    Copy-Item $settingsFile "$settingsFile.bak" -Force
    try {
        $existing = Get-Content $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($p in $existing.PSObject.Properties) { $merged[$p.Name] = $p.Value }
    } catch {
        Write-Warn "Existing settings.json could not be parsed; starting fresh (backup at settings.json.bak)."
    }
}
foreach ($k in $settings.Keys) { $merged[$k] = $settings[$k] }

$json = $merged | ConvertTo-Json -Depth 10 -Compress
# WriteAllText = UTF-8 without BOM on every PowerShell version (5.1's Set-Content adds one).
[IO.File]::WriteAllText($settingsFile, $json, [Text.UTF8Encoding]::new($false))

# Verify: readable, no BOM, every key stuck.
$bytes = [IO.File]::ReadAllBytes($settingsFile)
Assert-True (-not ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)) "settings.json has a UTF-8 BOM"
$check = Get-Content $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($k in $settings.Keys) {
    Assert-True ("$($check.$k)" -eq "$($settings[$k])") "settings key '$k' did not stick (got '$($check.$k)', want '$($settings[$k])')"
}
Write-Ok "settings.json valid, no BOM; $($settings.Count) keys set (labs.remote_dictation, custom API, language en)"

# ──────────────────────────────────────────────
# 7. Create Start Menu + Startup shortcuts
# ──────────────────────────────────────────────
Start-Step "Create Start Menu + Startup shortcuts"
$shell = New-Object -ComObject WScript.Shell
$startMenu = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
$startup = "$startMenu\Startup"
Ensure-Dir "$startMenu\Lerni Typist"

# Hex shortcut (Arguments 'app' mirrors the official installer)
$sc = $shell.CreateShortcut("$startMenu\Lerni Typist\Hex Dictation.lnk")
$sc.TargetPath = $hexExePath
$sc.Arguments = 'app'
$sc.WorkingDirectory = (Split-Path $hexExePath -Parent)
$sc.Description = "Hex voice dictation with TinyASR backend"
$sc.Save()

# TinyASR server shortcut (manual start)
$sc = $shell.CreateShortcut("$startMenu\Lerni Typist\TinyASR Server.lnk")
$sc.TargetPath = "$InstallDir\tinyasr\start-server.bat"
$sc.WorkingDirectory = "$InstallDir\tinyasr"
$sc.Description = "Start TinyASR transcription server (keep running for dictation)"
$sc.Save()

# TinyASR server auto-start at login (minimized)
Ensure-Dir $startup
$sc = $shell.CreateShortcut("$startup\TinyASR Server.lnk")
$sc.TargetPath = "$InstallDir\tinyasr\start-server.bat"
$sc.WorkingDirectory = "$InstallDir\tinyasr"
$sc.WindowStyle = 7
$sc.Description = "TinyASR transcription server (Hex backend)"
$sc.Save()

$shortcutPaths = @(
    "$startMenu\Lerni Typist\Hex Dictation.lnk",
    "$startMenu\Lerni Typist\TinyASR Server.lnk",
    "$startup\TinyASR Server.lnk"
)
foreach ($l in $shortcutPaths) {
    Assert-True (Test-Path $l) "Shortcut missing: $l"
    $target = $shell.CreateShortcut($l).TargetPath
    Assert-True ([bool]$target -and (Test-Path $target)) "Shortcut target missing for $l -> '$target'"
}
Write-Ok "Shortcuts created: 2 in Start Menu, 1 in Startup (auto-start server at login)"

# ──────────────────────────────────────────────
# 8. Optional: disable Hex auto-updates (prompts unless -DisableUpdates)
# ──────────────────────────────────────────────
Start-Step "Hex auto-updates"
$doDisable = $DisableUpdates.IsPresent
if (-not $doDisable) {
    try {
        $answer = Read-Host "  Disable Hex auto-updates? [y/N]"
        $doDisable = $answer.Trim() -match '^(y|yes)$'
    } catch {
        # Non-interactive host (e.g. automation): keep default of not touching the registry.
        $doDisable = $false
    }
}
if (-not $doDisable) {
    Write-Ok "Auto-updates left enabled (re-run with -DisableUpdates to turn them off)"
} else {
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator)
    $key = if ($isAdmin) { "HKLM\SOFTWARE\Policies\Anomaly\Hex" } else { "HKCU\SOFTWARE\Policies\Anomaly\Hex" }
    if (-not $isAdmin) {
        Write-Warn "Not elevated: HKCU\SOFTWARE\Policies is usually protected; run as Administrator to write HKLM."
    }
    reg add $key /v DisableUpdates /t REG_DWORD /d 1 /f 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $q = reg query $key /v DisableUpdates 2>$null
        Assert-True ($LASTEXITCODE -eq 0 -and ($q -match 'DisableUpdates\s+REG_DWORD\s+0x1')) "DisableUpdates value not found in $key after write"
        Write-Ok "DisableUpdates = 1 ($key)"
    } else {
        Write-Warn "Could not write $key (access denied). Portable hex.exe has no install receipt to auto-update from; skipping is fine."
    }
}

# ──────────────────────────────────────────────
# 9. Final verification
# ──────────────────────────────────────────────
Start-Step "Final verification"
$expectedFiles = @(
    $hexExePath,
    $hexCliPath,
    "$InstallDir\tinyasr\tinyasr-server.exe",
    "$InstallDir\tinyasr\models\en-ru-uk.tzf.gz",
    "$InstallDir\tinyasr\models\silero_vad.onnx.gz",
    "$InstallDir\tinyasr\start-server.bat",
    $settingsFile
)
foreach ($f in $expectedFiles) {
    Assert-True ((Test-Path $f) -and (Get-Item $f).Length -gt 0) "Missing or empty: $f"
}
Write-Ok "All $($expectedFiles.Count) required files present"
$finalSettings = Get-Content $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
Assert-True (
    $finalSettings.'labs.remote_dictation' -eq $true -and
    $finalSettings.'remote_transcription.backend' -eq 'custom' -and
    $finalSettings.'remote_transcription.use_for.dictation' -eq $true -and
    $finalSettings.'remote_transcription.custom.base_url' -eq 'http://127.0.0.1:8092/v1'
) "Hex settings do not route dictation to TinyASR"
Write-Ok "Hex routes dictation to http://127.0.0.1:8092/v1 (model tinyasr)"
if ($script:WarnCount -gt 0) {
    Write-Host "  $($script:WarnCount) warning(s) above - review before relying on this install." -ForegroundColor Yellow
}

$inner = 58
$boxTitle = "LERNI TYPIST  -  setup complete"
Write-Host ""
Write-Host ("  +" + ("-" * $inner) + "+") -ForegroundColor Green
Write-Host ("  |" + (" " + $boxTitle).PadRight($inner) + "|") -ForegroundColor Green
Write-Host ("  +" + ("-" * $inner) + "+") -ForegroundColor Green
Write-Host ""
Write-Host "  How to use" -ForegroundColor Yellow
Write-Host "    1. TinyASR Server starts automatically at login" -ForegroundColor Gray
Write-Host "       (or run 'TinyASR Server' from the Start Menu now)" -ForegroundColor DarkGray
Write-Host "    2. Run 'Hex Dictation' from the Start Menu" -ForegroundColor Gray
Write-Host "    3. Hold left Alt, speak, release -> text pastes at cursor" -ForegroundColor Gray
Write-Host ""
Write-Host "  Files installed to: $InstallDir" -ForegroundColor DarkGray
Write-Host "  Hex settings:       $settingsFile" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  To update later: quit Hex, re-run this script (keeps settings, backs up to settings.json.bak)." -ForegroundColor DarkGray