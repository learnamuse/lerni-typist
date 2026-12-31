<# 
.SYNOPSIS
    Lerni Typist - one-click setup: Hex + TinyASR server for local voice dictation.
    Run in PowerShell (no admin needed). Installs a self-contained copy, or reuses a matching official Hex install.

.DESCRIPTION
    - Menu: install/update, check installation, clean uninstall, check TinyASR server status, stop TinyASR server
    - Downloads Hex (dev by default; has Remote Dictation support)
    - Downloads TinyASR server, asks which language you dictate in, downloads that model pack
    - Writes Hex settings to use TinyASR via Custom API (merges, backs up)
    - Asks whether TinyASR server starts automatically at login or manually from Start Menu
    - Checks existing install at every step: verified files are reused; older Hex, TinyASR
      server, VAD or model pack prompts keep vs download new (with size); old launcher,
      settings and shortcuts are reported and updated; the final step re-verifies everything
    - Asks whether to disable Hex auto-updates (or pass -DisableUpdates to skip the prompt;
      an elevated shell is needed for the HKLM policy key)
    - Clean uninstall removes Lerni Typist files and, if confirmed, an official Hex install too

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
    $failureMessage = $_.Exception.Message
    if ($script:ServerWasRunning -and -not $script:ServerRestarted) {
        try {
            foreach ($restartRoot in @($script:RestartRoots)) {
                $restartVbs = Join-Path $restartRoot 'tinyasr\lerni-typist-start-server.vbs'
                if (Test-Path $restartVbs) {
                    Start-TinyAsrBackground -VbsPath $restartVbs -Quiet
                    $script:ServerRestarted = $true
                } elseif (Test-Path (Join-Path $restartRoot 'tinyasr\start-server.bat')) {
                    Start-Process -FilePath (Join-Path $restartRoot 'tinyasr\start-server.bat') -WindowStyle Hidden | Out-Null
                    $script:ServerRestarted = $true
                }
            }
        } catch { }
    }
    Write-Host ""
    Write-Host "  Setup failed" -ForegroundColor Red
    Write-Host "  $failureMessage" -ForegroundColor Red
    Write-Host ""
    Write-Host "  Fix the issue above, then run the setup again." -ForegroundColor DarkGray
    exit 1
}

if ($HexChannel -eq 'stable') {
    throw "Hex stable does not include Remote Dictation. Lerni Typist needs the default dev channel."
}

$script:AppVersion = "1.0.0"
try { $Host.UI.RawUI.WindowTitle = "Lerni Typist $($script:AppVersion)" } catch { }

$script:StepNo = 0
$script:StepTotal = 10
$script:WarnCount = 0
$script:ServerWasRunning = $false
$script:ServerRestarted = $false
$script:RestartRoots = @()
$script:InstallRootPointer = "$env:LOCALAPPDATA\lerni-typist-install-root.txt"
$script:AllowedHexPolicyKeys = @("HKLM:\SOFTWARE\Policies\Anomaly\Hex", "HKCU:\SOFTWARE\Policies\Anomaly\Hex")
# Single source of truth for Lerni-owned Hex settings (nested paths in settings.json).
$script:HexLerniSettings = [ordered]@{
    "labs.remote_dictation"                   = $true
    "remote_transcription.backend"            = "custom"
    "remote_transcription.use_for.dictation"  = $true
    "remote_transcription.custom.provider_id" = ""
    "remote_transcription.custom.protocol"    = "openai-transcriptions"
    "remote_transcription.custom.base_url"    = "http://127.0.0.1:8092/v1"
    "remote_transcription.custom.model_id"    = "tinyasr"
}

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
    Write-Host "   Version $($script:AppVersion)  |  local voice dictation  |  Hex + TinyASR backend" -ForegroundColor Gray
    Write-Host "   https://github.com/learnamuse/lerni-typist" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Install folder  " -NoNewline -ForegroundColor DarkGray
    Write-Host $InstallDir -ForegroundColor DarkGray
    Write-Host ("  " + ("-" * 58)) -ForegroundColor DarkGray
}
function Start-Step {
    param([string]$Title)
    $script:StepNo++
    Write-Host ""
    Write-Host "  [$($script:StepNo)/$($script:StepTotal)] $Title" -ForegroundColor Cyan
    Write-Host ("  " + ("-" * 58)) -ForegroundColor DarkGray
}
function Write-Ok {
    param([string]$Msg, [string]$Detail = "")
    Write-Host "  [OK]  " -NoNewline -ForegroundColor Green
    Write-Host $Msg
    if ($Detail) { Write-Host "        $Detail" -ForegroundColor DarkGray }
}
function Write-Warn {
    param([string]$Msg, [string]$Detail = "")
    $script:WarnCount++
    Write-Host "  [!]   " -NoNewline -ForegroundColor Yellow
    Write-Host $Msg -ForegroundColor Yellow
    if ($Detail) { Write-Host "        $Detail" -ForegroundColor DarkGray }
}
function Write-Detail {
    param([string]$Msg, [int]$Indent = 8)
    Write-Host ((" " * $Indent) + $Msg) -ForegroundColor DarkGray
}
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

function Get-JsonPath {
    param($Root, [string]$Path)
    $node = $Root
    foreach ($part in $Path.Split('.')) {
        if ($null -eq $node) { return [pscustomobject]@{ Found = $false; Value = $null } }
        $prop = $null
        foreach ($p in $node.PSObject.Properties) { if ($p.Name -eq $part) { $prop = $p; break } }
        if (-not $prop) { return [pscustomobject]@{ Found = $false; Value = $null } }
        $node = $prop.Value
    }
    [pscustomobject]@{ Found = $true; Value = $node }
}
function Set-JsonPath {
    param($Root, [string]$Path, $Value)
    $parts = $Path.Split('.')
    $node = $Root
    for ($i = 0; $i -lt $parts.Length - 1; $i++) {
        $name = $parts[$i]
        $prop = $null
        foreach ($p in $node.PSObject.Properties) { if ($p.Name -eq $name) { $prop = $p; break } }
        if (-not $prop -or $prop.Value -isnot [System.Management.Automation.PSCustomObject]) {
            $child = [pscustomobject]@{}
            if ($prop) {
                $node.$name = $child
            } else {
                $node | Add-Member -NotePropertyName $name -NotePropertyValue $child
            }
        }
        $node = $node.$name
    }
    $leaf = $parts[-1]
    $leafProp = $null
    foreach ($p in $node.PSObject.Properties) { if ($p.Name -eq $leaf) { $leafProp = $p; break } }
    if ($leafProp) {
        $node.$leaf = $Value
    } else {
        $node | Add-Member -NotePropertyName $leaf -NotePropertyValue $Value
    }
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

function Get-ExistingFileState {
    param(
        [string]$Path,
        [string]$ExpectedSha256 = "",
        [string]$ExpectedGitSha1 = "",
        [long]$ExpectedSize = 0
    )
    if (-not (Test-Path $Path)) {
        return [pscustomobject]@{ State = 'Missing'; Detail = '' }
    }
    $len = [long](Get-Item $Path).Length
    if ($ExpectedSize -gt 0 -and $len -ne $ExpectedSize) {
        return [pscustomobject]@{ State = 'Different'; Detail = "size $('{0:N1}' -f ($len / 1MB)) MB vs expected $('{0:N1}' -f ($ExpectedSize / 1MB)) MB" }
    }
    if ($ExpectedSha256) {
        if ((Get-FileHash $Path -Algorithm SHA256).Hash.ToLower() -ne $ExpectedSha256.ToLower()) {
            return [pscustomobject]@{ State = 'Different'; Detail = 'SHA-256 mismatch' }
        }
        return [pscustomobject]@{ State = 'Current'; Detail = '' }
    }
    if ($ExpectedGitSha1) {
        if ((Get-GitBlobSha $Path) -ne $ExpectedGitSha1.ToLower()) {
            return [pscustomobject]@{ State = 'Different'; Detail = 'content hash mismatch' }
        }
        return [pscustomobject]@{ State = 'Current'; Detail = '' }
    }
    if ($len -gt 0) {
        return [pscustomobject]@{ State = 'Unverified'; Detail = 'no checksum metadata' }
    }
    return [pscustomobject]@{ State = 'Unusable'; Detail = 'empty file' }
}

function Download-File {
    param(
        [string]$Url,
        [string]$OutPath,
        [string]$ExpectedSha256 = "",
        [string]$ExpectedGitSha1 = "",
        [long]$ExpectedSize = 0,
        [switch]$SkipExistingCheck,
        [switch]$Confirmed
    )

    # Already there? Verify it against the expected checksum and keep it if it matches.
    if (-not $SkipExistingCheck) {
        $existing = Get-ExistingFileState -Path $OutPath -ExpectedSha256 $ExpectedSha256 -ExpectedGitSha1 $ExpectedGitSha1 -ExpectedSize $ExpectedSize
        if ($existing.State -eq 'Current') {
            Write-Ok "Existing file verified" $OutPath
            return
        }
        if ($existing.State -eq 'Unverified') {
            Write-Warn "Existing file is not verified (no checksum metadata)" $OutPath
            return
        }
        if ($existing.State -ne 'Missing') {
            Write-Warn "Existing file failed verification; downloading again" "$OutPath - $($existing.Detail)"
        }
    }

    $fileName = Split-Path $OutPath -Leaf
    if (-not $Confirmed) {
        $sizeLabel = if ($ExpectedSize -gt 0) {
            if ($ExpectedSize -ge 1MB) { "{0:N1} MB" -f ($ExpectedSize / 1MB) } else { "{0:N0} KB" -f ($ExpectedSize / 1KB) }
        } else { "size unknown" }
        Write-Host "  Download needed: $fileName ($sizeLabel)" -ForegroundColor Cyan
        $doDownload = $true
        for ($try = 0; $try -lt 3; $try++) {
            $answer = ""
            try { $answer = Read-Host "  Download $fileName ($sizeLabel)? Type Y to download or N to cancel - press Enter for Y" } catch { break }
            $a = "$answer".Trim().ToLowerInvariant()
            if (-not $a -or $a -match '^(y|yes)$') { $doDownload = $true; break }
            if ($a -match '^(n|no)$') { $doDownload = $false; break }
            Write-Host "  Please type Y or N." -ForegroundColor Yellow
        }
        if (-not $doDownload) { throw "Download cancelled: $fileName. Run setup again to continue." }
    }
    $partial = "$OutPath.partial"
    if (Test-Path $partial) { Remove-Item $partial -Force }
    Write-Detail "Downloading $fileName" 2
    if (-not ('LerniWebClient' -as [type])) {
        $webClientCode = @"
public class LerniWebClient : System.Net.WebClient {
    public int TimeoutMs { get; set; }
    protected override System.Net.WebRequest GetWebRequest(System.Uri address) {
        System.Net.WebRequest request = base.GetWebRequest(address);
        System.Net.HttpWebRequest http = request as System.Net.HttpWebRequest;
        if (http != null) { http.Timeout = TimeoutMs; http.ReadWriteTimeout = TimeoutMs; }
        return request;
    }
}
"@
        if ($PSVersionTable.PSVersion.Major -ge 6) {
            Add-Type -TypeDefinition $webClientCode -IgnoreWarnings
        } else {
            Add-Type -TypeDefinition $webClientCode
        }
    }
    $wc = New-Object LerniWebClient
    $wc.TimeoutMs = 30000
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
    # Verify the download before replacing any existing working copy.
    $verifyMessage = $null
    if ($ExpectedSha256) {
        $actual = (Get-FileHash $partial -Algorithm SHA256).Hash.ToLower()
        if ($actual -ne $ExpectedSha256.ToLower()) {
            Remove-Item $partial -Force -ErrorAction SilentlyContinue
            throw "SHA256 mismatch for $OutPath. Expected $ExpectedSha256, got $actual"
        }
        $verifyMessage = "SHA-256 verified"
    } elseif ($ExpectedGitSha1) {
        $actual = Get-GitBlobSha $partial
        if ($actual -ne $ExpectedGitSha1.ToLower()) {
            Remove-Item $partial -Force -ErrorAction SilentlyContinue
            throw "Content hash mismatch for $OutPath. Expected $ExpectedGitSha1, got $actual"
        }
        $verifyMessage = "Content verified"
    } elseif ($ExpectedSize -gt 0) {
        $actual = (Get-Item $partial).Length
        if ($actual -ne $ExpectedSize) {
            Remove-Item $partial -Force -ErrorAction SilentlyContinue
            throw "Size mismatch for $OutPath. Expected $ExpectedSize, got $actual"
        }
        $verifyMessage = "Size verified"
    }

    if (Test-Path $OutPath) { Remove-Item $OutPath -Force }
    Move-Item $partial $OutPath -Force
    if ($verifyMessage) {
        Write-Ok $verifyMessage $OutPath
    } else {
        Write-Warn "Downloaded but not verified (no checksum metadata)" $OutPath
    }
}

function Resolve-ExistingOrDownload {
    # Reuses a current/verified existing file; on a different or broken older copy asks keep vs download.
    # Returns $true when an existing file is kept, $false when a new download was performed.
    param(
        [string]$Label,
        [string]$OutPath,
        [string]$Url,
        [string]$ExpectedSha256 = "",
        [string]$ExpectedGitSha1 = "",
        [long]$ExpectedSize = 0,
        [string]$CurrentVersion = ""
    )
    $state = Get-ExistingFileState -Path $OutPath -ExpectedSha256 $ExpectedSha256 -ExpectedGitSha1 $ExpectedGitSha1 -ExpectedSize $ExpectedSize
    if ($state.State -eq 'Missing') {
        Download-File -Url $Url -OutPath $OutPath -ExpectedSha256 $ExpectedSha256 -ExpectedGitSha1 $ExpectedGitSha1 -ExpectedSize $ExpectedSize
        return $false
    }
    if ($state.State -eq 'Current') {
        Write-Ok "$Label is already up to date" $(if ($CurrentVersion) { "$OutPath - $CurrentVersion" } else { $OutPath })
        return $true
    }
    if ($state.State -eq 'Unverified') {
        Write-Warn "$Label exists but is not verified (no checksum metadata)" $OutPath
        return $true
    }
    $haveBytes = [long](Get-Item $OutPath).Length
    if ($haveBytes -le 0) {
        Write-Warn "Existing $Label is empty; downloading again" $OutPath
        Download-File -Url $Url -OutPath $OutPath -ExpectedSha256 $ExpectedSha256 -ExpectedGitSha1 $ExpectedGitSha1 -ExpectedSize $ExpectedSize -SkipExistingCheck
        return $false
    }
    $sizeText = if ($ExpectedSize -gt 0) { "download $('{0:N1}' -f ($ExpectedSize / 1MB)) MB" } else { "size unknown" }
    $currentText = if ($CurrentVersion) { "current version $CurrentVersion; " } else { "" }
    Write-Host "  Existing $Label found." -ForegroundColor Cyan
    Write-Detail "$OutPath ($('{0:N1}' -f ($haveBytes / 1MB)) MB on disk; $currentText$sizeText)" 4
    $answer = "d"
    try {
        $answer = Read-Host "  Keep existing file or download new? Type K to keep, or D to download ($sizeText) - press Enter for D"
    } catch { }
    if ($answer -and ($answer.Trim() -match '^(k|keep)$')) {
        Write-Warn "Keeping existing $Label; new copy not downloaded" $OutPath
        return $true
    }
    Write-Ok "Will download $Label ($sizeText)"
    Download-File -Url $Url -OutPath $OutPath -ExpectedSha256 $ExpectedSha256 -ExpectedGitSha1 $ExpectedGitSha1 -ExpectedSize $ExpectedSize -SkipExistingCheck -Confirmed
    return $false
}

function Ensure-Dir { param([string]$Path) if (-not (Test-Path $Path)) { New-Item -ItemType Directory -Path $Path | Out-Null } }
function Get-SavedFileChecksum {
    param([string]$MetadataPath, [string]$Name)
    if (-not (Test-Path -LiteralPath $MetadataPath)) { return $null }
    try {
        $obj = Get-Content -LiteralPath $MetadataPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($obj -is [System.Management.Automation.PSCustomObject]) {
            $prop = $obj.PSObject.Properties[$Name]
            if ($prop -and $prop.Value) { return $prop.Value }
        }
    } catch { }
    return $null
}
function Test-SavedFileCurrent {
    param([string]$MetadataPath, [string]$Name, [string]$Path)
    $saved = Get-SavedFileChecksum -MetadataPath $MetadataPath -Name $Name
    if (-not $saved -or -not "$($saved.sha256)") { return $false }
    $size = if ($saved.PSObject.Properties['size']) { [long]$saved.size } else { 0 }
    return ((Get-ExistingFileState -Path $Path -ExpectedSha256 "$($saved.sha256)" -ExpectedSize $size).State -eq 'Current')
}
function Save-FileChecksum {
    param([string]$MetadataPath, [string]$Name, [string]$Path)
    $hash = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLower()
    $size = [long](Get-Item -LiteralPath $Path).Length
    $obj = $null
    if (Test-Path -LiteralPath $MetadataPath) {
        try {
            $parsed = Get-Content -LiteralPath $MetadataPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($parsed -is [System.Management.Automation.PSCustomObject]) { $obj = $parsed }
        } catch { }
    }
    if (-not $obj) { $obj = [pscustomobject]@{} }
    $record = [pscustomobject]@{ sha256 = $hash; size = $size }
    $prop = $obj.PSObject.Properties[$Name]
    if ($prop) { $prop.Value = $record } else { $obj | Add-Member -NotePropertyName $Name -NotePropertyValue $record }
    [IO.File]::WriteAllText($MetadataPath, ($obj | ConvertTo-Json -Depth 5 -Compress), [Text.UTF8Encoding]::new($false))
}
function Get-Port8092OwnerPid {
    try {
        $conn = Get-NetTCPConnection -LocalPort 8092 -State Listen -ErrorAction Stop | Select-Object -First 1
        if ($conn) { return [int]$conn.OwningProcess }
    } catch { }
    return $null
}
function Test-TinyAsrHealthy {
    try {
        $r = Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:8092/health' -TimeoutSec 2 -ErrorAction Stop
        if ($r.StatusCode -ne 200) { return $false }
        $portPid = Get-Port8092OwnerPid
        if (-not $portPid) { return $false }
        $owner = Get-Process -Id $portPid -ErrorAction SilentlyContinue
        return [bool]($owner -and $owner.ProcessName -eq 'tinyasr-server')
    } catch { return $false }
}
function Start-TinyAsrBackground {
    param([string]$VbsPath, [switch]$Quiet)
    $wscript = Join-Path $env:SystemRoot 'System32\wscript.exe'
    $argList = @('//nologo', "`"$VbsPath`"")
    if ($Quiet) { $argList += '--quiet' }
    Start-Process -FilePath $wscript -ArgumentList $argList -WindowStyle Hidden | Out-Null
}
function Stop-OwnTinyAsrServer {
    param([string]$Root)
    $stopped = $false
    $installRoot = ([IO.Path]::GetFullPath($Root)).TrimEnd('\') + '\'
    foreach ($p in @(Get-Process -Name 'tinyasr-server' -ErrorAction SilentlyContinue)) {
        $procPath = $null
        try { $procPath = $p.Path } catch { }
        if ($procPath) { try { $procPath = [IO.Path]::GetFullPath($procPath) } catch { } }
        if ($procPath -and $procPath.StartsWith($installRoot, [StringComparison]::OrdinalIgnoreCase)) {
            try {
                Stop-Process -Id $p.Id -Force -ErrorAction Stop
                if (-not $p.WaitForExit(5000)) { throw "Timed out stopping process" }
            } catch { throw "Could not stop running TinyASR Server (PID $($p.Id)). Close it in Task Manager and re-run. $($_.Exception.Message)" }
            $stopped = $true
        }
    }
    return $stopped
}
function Get-InstalledDirFromShortcut {
    $shell = New-Object -ComObject WScript.Shell
    $paths = @(
        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Lerni Typist\TinyASR Server.lnk",
        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Lerni Typist\Hex Dictation.lnk",
        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\lerni-typist-start-server.lnk",
        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\TinyASR Server.lnk"
    )
    foreach ($lnk in $paths) {
        if (-not (Test-Path $lnk)) { continue }
        try {
            $sc = $shell.CreateShortcut($lnk)
            $target = "$($sc.TargetPath)"
            $shortcutArgs = "$($sc.Arguments)"
        } catch { continue }
        if ($target -match '(?i)\\wscript\.exe$') {
            $target = ($shortcutArgs -replace '(?i)^.*?//nologo\s+', '').Trim().Trim('"')
        }
        if ($target -match '(?i)^(.*)\\tinyasr\\(lerni-typist-start-server\.(vbs|bat)|start-server\.bat)$') { return $Matches[1] }
        if ($target -match '(?i)^(.*)\\hex\\hex\.exe$') { return $Matches[1] }
    }
    return $null
}
function Get-ShortcutTargetPath {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    try {
        $sc = (New-Object -ComObject WScript.Shell).CreateShortcut($Path)
        $target = "$($sc.TargetPath)"
        $shortcutArgs = "$($sc.Arguments)"
    } catch { return $null }
    if ($target -match '(?i)\\wscript\.exe$') {
        $target = ($shortcutArgs -replace '(?i)^.*?//nologo\s+', '').Trim().Trim('"')
    }
    if (-not $target) { return $null }
    return $target
}
function Test-OldStartupShortcutOwned {
    param([string]$Path, [string[]]$Roots = @())
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    try {
        $sc = (New-Object -ComObject WScript.Shell).CreateShortcut($Path)
        $target = "$($sc.TargetPath)"
        $shortcutArgs = "$($sc.Arguments)"
    } catch { return $false }
    $combined = "$target $shortcutArgs"
    foreach ($root in $Roots) {
        if ($root) {
            $rootFull = ([IO.Path]::GetFullPath($root)).TrimEnd('\')
            if ($combined.IndexOf($rootFull, [StringComparison]::OrdinalIgnoreCase) -ge 0) { return $true }
        }
    }
    if ($target -match '(?i)\\tinyasr\\(lerni-typist-start-server\.(vbs|bat)|start-server\.bat)$') { return $true }
    if ($combined -match '(?i)\\tinyasr\\(lerni-typist-start-server\.vbs|start-server\.bat)\b') { return $true }
    return $false
}
function Remove-JsonPath {
    param($Root, [string]$Path)
    $parts = $Path.Split('.')
    $nodes = @($Root)
    $node = $Root
    for ($i = 0; $i -lt $parts.Length - 1; $i++) {
        $prop = $null
        foreach ($p in $node.PSObject.Properties) { if ($p.Name -eq $parts[$i]) { $prop = $p; break } }
        if (-not $prop -or $prop.Value -isnot [System.Management.Automation.PSCustomObject]) { return }
        $node = $prop.Value
        $nodes += $node
    }
    $leaf = $parts[-1]
    $exists = $false
    foreach ($p in $node.PSObject.Properties) { if ($p.Name -eq $leaf) { $exists = $true; break } }
    if (-not $exists) { return }
    $node.PSObject.Properties.Remove($leaf)
    for ($i = $parts.Length - 2; $i -ge 0; $i--) {
        $child = $nodes[$i + 1]
        if (@($child.PSObject.Properties).Count -ne 0) { break }
        $parent = $nodes[$i]
        $name = $parts[$i]
        $exists = $false
        foreach ($p in $parent.PSObject.Properties) { if ($p.Name -eq $name) { $exists = $true; break } }
        if ($exists) { $parent.PSObject.Properties.Remove($name) }
    }
}

function Clear-HexLerniSettings {
    $sf = "$env:APPDATA\hex\settings.json"
    $bak = "$sf.bak"
    $sources = @()
    if (Test-Path -LiteralPath $sf) { $sources += $sf }
    if (Test-Path -LiteralPath $bak) { $sources += $bak }
    if ($sources.Count -eq 0) { return $true }
    $obj = $null
    foreach ($source in $sources) {
        try {
            $parsed = Get-Content -LiteralPath $source -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($null -ne $parsed -and $parsed -is [System.Management.Automation.PSCustomObject]) { $obj = $parsed; break }
        } catch { }
    }
    if ($null -eq $obj) {
        Write-Warn "Could not clean Hex settings" "$sf - settings JSON unreadable"
        return $false
    }
    try {
        $flatKeys = @($script:HexLerniSettings.Keys) + 'transcription.language'
        foreach ($p in @($obj.PSObject.Properties)) {
            if ($flatKeys -contains $p.Name) { $obj.PSObject.Properties.Remove($p.Name) }
        }
        foreach ($p in @($script:HexLerniSettings.Keys)) { Remove-JsonPath $obj $p }
        if (@($obj.PSObject.Properties).Count -eq 0) {
            if (Test-Path -LiteralPath $sf) { Remove-Item -LiteralPath $sf -Force }
            $hexDir = "$env:APPDATA\hex"
            if (Test-Path -LiteralPath $hexDir) {
                if (@(Get-ChildItem -LiteralPath $hexDir -Force -ErrorAction SilentlyContinue).Count -eq 0) { Remove-Item -LiteralPath $hexDir -Force -ErrorAction SilentlyContinue }
            }
            Write-Ok "Hex settings cleaned" $hexDir
        } else {
            $json = $obj | ConvertTo-Json -Depth 20 -Compress
            [IO.File]::WriteAllText($sf, $json, [Text.UTF8Encoding]::new($false))
            Write-Ok "Hex settings cleaned" $sf
        }
        return $true
    } catch {
        Write-Warn "Could not clean Hex settings" "$sf - $($_.Exception.Message)"
        return $false
    }
}

function Invoke-CheckInstallation {
    Write-Host ""
    Write-Host "  Installation check" -ForegroundColor Cyan
    Write-Host ("  " + ("-" * 58)) -ForegroundColor DarkGray
    $missing = @()
    $shell = New-Object -ComObject WScript.Shell
    $startMenu = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
    $startup = "$startMenu\Startup"
    $tinyDir = "$InstallDir\tinyasr"
    $expectedServerVbs = "$tinyDir\lerni-typist-start-server.vbs"
    $menuHexLnk = "$startMenu\Lerni Typist\Hex Dictation.lnk"
    $menuServerLnk = "$startMenu\Lerni Typist\TinyASR Server.lnk"
    $startupLnk = "$startup\lerni-typist-start-server.lnk"

    if (Test-Path $InstallDir) { Write-Ok "Install folder found" $InstallDir }
    else { Write-Warn "Install folder missing" $InstallDir; $missing += "install folder" }

    $hexTarget = $null
    if (Test-Path $menuHexLnk) { try { $hexTarget = "$((($shell.CreateShortcut($menuHexLnk)).TargetPath))" } catch { } }
    if (-not $hexTarget) { $hexTarget = "$InstallDir\hex\hex.exe" }
    if ((Test-Path $hexTarget) -and (Get-Item $hexTarget).Length -gt 0) { Write-Ok "Hex app found" $hexTarget }
    else { Write-Warn "Hex app missing" $hexTarget; $missing += "Hex app" }
    if ($hexTarget -like "$InstallDir\hex\hex.exe") {
        $hexCli = "$InstallDir\hex\hex.com"
        if ((Test-Path $hexCli) -and (Get-Item $hexCli).Length -gt 0) { Write-Ok "Hex command-line helper found" $hexCli }
        else { Write-Warn "Hex command-line helper missing" $hexCli; $missing += "Hex command-line helper" }
    }

    $sf = "$env:APPDATA\hex\settings.json"
    if (-not (Test-Path $sf)) { Write-Warn "Hex settings missing" $sf; $missing += "Hex settings file" }
    else {
        $settingsObj = $null
        try { $settingsObj = Get-Content $sf -Raw -Encoding UTF8 | ConvertFrom-Json } catch { }
        if ($null -eq $settingsObj -or $settingsObj -isnot [System.Management.Automation.PSCustomObject]) {
            Write-Warn "Hex settings unreadable" $sf; $missing += "Hex settings JSON"
        } else {
            $badKeys = @()
            foreach ($k in $script:HexLerniSettings.Keys) {
                $want = $script:HexLerniSettings[$k]
                $got = Get-JsonPath $settingsObj $k
                if (-not $got.Found -or $got.Value -ne $want) { $badKeys += $k }
            }
            if ($badKeys.Count -eq 0) { Write-Ok "Hex settings configured for TinyASR" $sf }
            else { Write-Warn "Hex settings incomplete" ($badKeys -join ', '); $missing += "Hex settings keys: $($badKeys -join ', ')" }
        }
    }

    $fileChecks = @(
        @{ Label = 'TinyASR server'; Path = "$tinyDir\tinyasr-server.exe" },
        @{ Label = 'TinyASR launcher'; Path = "$tinyDir\lerni-typist-start-server.bat" },
        @{ Label = 'Background launcher'; Path = "$tinyDir\lerni-typist-start-server.vbs" },
        @{ Label = 'Silero VAD model'; Path = "$tinyDir\models\silero_vad.onnx.gz" }
    )
    foreach ($fc in $fileChecks) {
        if ((Test-Path $fc.Path) -and (Get-Item $fc.Path).Length -gt 0) { Write-Ok "$($fc.Label) found" $fc.Path }
        else { Write-Warn "$($fc.Label) missing" $fc.Path; $missing += $fc.Label }
    }
    $packName = $null
    $batCheck = "$tinyDir\lerni-typist-start-server.bat"
    $vbsCheck = "$tinyDir\lerni-typist-start-server.vbs"
    if (Test-Path $batCheck) {
        $m = [regex]::Match((Get-Content $batCheck -Raw), '(?m)^set "?TINYASR_ASR_FILE="?([^"\r\n]+)')
        if ($m.Success) { $packName = $m.Groups[1].Value.Trim() }
    }
    if (-not $packName -and (Test-Path $vbsCheck)) {
        $m = [regex]::Match((Get-Content $vbsCheck -Raw), 'TINYASR_ASR_FILE"\) = "([^"]+)"')
        if ($m.Success) { $packName = $m.Groups[1].Value.Trim() }
    }
    if ($packName) {
        $modelFile = "$tinyDir\models\$packName"
        if ((Test-Path $modelFile) -and (Get-Item $modelFile).Length -gt 0) { Write-Ok "Voice model found" $modelFile }
        else { Write-Warn "Voice model missing" $modelFile; $missing += "voice model ($packName)" }
    } else {
        $packs = @(Get-ChildItem "$tinyDir\models" -Filter '*.tzf.gz' -File -ErrorAction SilentlyContinue)
        if ($packs.Count -gt 0) { Write-Ok "Voice model found" $packs[0].FullName }
        else { Write-Warn "Voice model missing" "$tinyDir\models"; $missing += "voice model pack" }
    }

    if (Test-Path $menuHexLnk) {
        try { $t = "$((($shell.CreateShortcut($menuHexLnk)).TargetPath))" } catch { $t = "" }
        if ($t -and (Test-Path $t)) { Write-Ok "Start Menu Hex shortcut found" $menuHexLnk }
        else { Write-Warn "Start Menu Hex shortcut broken" $menuHexLnk; $missing += "Hex shortcut" }
    } else { Write-Warn "Start Menu Hex shortcut missing" $menuHexLnk; $missing += "Hex shortcut" }
    if (Test-Path $menuServerLnk) {
        $t = Get-ShortcutTargetPath $menuServerLnk
        if ($t -and $t -ieq $expectedServerVbs -and (Test-Path -LiteralPath $t)) { Write-Ok "Start Menu TinyASR shortcut found" $menuServerLnk }
        else { Write-Warn "Start Menu TinyASR shortcut broken" $menuServerLnk; $missing += "TinyASR shortcut" }
    } else { Write-Warn "Start Menu TinyASR shortcut missing" $menuServerLnk; $missing += "TinyASR shortcut" }

    if (Test-Path $startupLnk) {
        $startupTarget = Get-ShortcutTargetPath $startupLnk
        if ($startupTarget -and $startupTarget -ieq $expectedServerVbs -and (Test-Path -LiteralPath $startupTarget)) {
            Write-Ok "Starts automatically with Windows" $startupLnk
        } else {
            Write-Warn "Startup shortcut broken" $startupLnk; $missing += "Startup shortcut"
        }
    } else { Write-Ok "Starts manually from Start Menu" "No Startup shortcut" }
    if (Test-Path "$startup\TinyASR Server.lnk") { Write-Warn "Old Startup shortcut still present" "$startup\TinyASR Server.lnk" }
    if (Test-TinyAsrHealthy) { Write-Ok "TinyASR server is running" "http://127.0.0.1:8092/health" }
    else { Write-Detail "TinyASR server is not running right now" 2 }

    if ($missing.Count -eq 0) {
        Write-Ok "Installation looks complete"
    } else {
        Write-Host ""
        Write-Warn "$($missing.Count) item(s) missing or incomplete" "Run setup and choose 1 (Install) to repair"
        foreach ($m in $missing) { Write-Detail "- $m" 8 }
    }
}

function Get-OfficialHexShortcutPaths {
    @(
        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Hex.lnk",
        "$env:USERPROFILE\Desktop\Hex.lnk",
        "$env:PUBLIC\Desktop\Hex.lnk"
    ) | Select-Object -Unique
}
function Test-OfficialHexShortcutOwned {
    param([string]$Path, [string]$Root)
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    try {
        $sc = (New-Object -ComObject WScript.Shell).CreateShortcut($Path)
        $target = "$($sc.TargetPath)"
        if (-not $target) { return $false }
        $fullTarget = [IO.Path]::GetFullPath($target)
        $fullRoot = ([IO.Path]::GetFullPath($Root)).TrimEnd('\') + '\'
        return $fullTarget.StartsWith($fullRoot, [StringComparison]::OrdinalIgnoreCase)
    } catch { return $false }
}
function Test-OfficialHexUninstallEntry {
    param($Properties, [string]$KeyName, [string]$Root)
    if (-not $Properties) { return $false }
    $display = "$($Properties.DisplayName)"
    $rootFull = ([IO.Path]::GetFullPath($Root)).TrimEnd('\')
    foreach ($value in @("$($Properties.InstallLocation)", "$($Properties.UninstallString)", "$($Properties.DisplayIcon)")) {
        if ($value -and $value.IndexOf($rootFull, [StringComparison]::OrdinalIgnoreCase) -ge 0) { return $true }
    }
    return ($display -eq 'Hex' -or $KeyName -eq 'Hex')
}
function Get-OfficialHexInfo {
    $root = "$env:APPDATA\hex"
    $shortcuts = @(Get-OfficialHexShortcutPaths | Where-Object { Test-Path -LiteralPath $_ })
    if (-not ((Test-Path -LiteralPath "$root\install.json") -or (Test-Path -LiteralPath "$root\versions") -or $shortcuts.Count -gt 0)) { return $null }
    [pscustomobject]@{ Root = $root; Shortcut = ($shortcuts | Select-Object -First 1); Shortcuts = $shortcuts }
}
function Remove-EmptyRegistryKeyIfUnused {
    param([string]$Key)
    if (-not (Test-Path -LiteralPath $Key)) { return }
    if (@(Get-ChildItem -LiteralPath $Key -Force -ErrorAction SilentlyContinue).Count -ne 0) { return }
    $item = Get-Item -LiteralPath $Key -ErrorAction SilentlyContinue
    if ($item -and @($item.Property).Count -ne 0) { return }
    Remove-Item -LiteralPath $Key -Force -ErrorAction SilentlyContinue
}
function Remove-OfficialHexInstall {
    param(
        [string]$Root,
        [string[]]$PolicyKeys = $null,
        [string[]]$UninstallRoots = $null,
        [string[]]$RunKeys = $null
    )
    if ($null -eq $PolicyKeys) { $PolicyKeys = $script:AllowedHexPolicyKeys }
    if ($null -eq $UninstallRoots) {
        $UninstallRoots = @(
            "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall",
            "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall",
            "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall"
        )
    }
    if ($null -eq $RunKeys) {
        $RunKeys = @("HKCU:\Software\Microsoft\Windows\CurrentVersion\Run", "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run")
    }
    $failures = @()
    foreach ($lnk in @(Get-OfficialHexShortcutPaths)) {
        if (-not (Test-Path -LiteralPath $lnk)) { continue }
        if (-not (Test-OfficialHexShortcutOwned -Path $lnk -Root $Root)) {
            Write-Warn "Shortcut not recognized as official Hex; left in place" $lnk
            continue
        }
        try {
            Remove-Item -LiteralPath $lnk -Force -ErrorAction Stop
            Write-Ok "Removed official Hex shortcut" $lnk
        } catch {
            Write-Warn "Could not remove official Hex shortcut" "$lnk - $($_.Exception.Message)"
            $failures += $lnk
        }
    }
    foreach ($regKey in $PolicyKeys) {
        if (-not (Test-Path -LiteralPath $regKey)) { continue }
        try {
            Remove-Item -LiteralPath $regKey -Recurse -Force -ErrorAction Stop
            Write-Ok "Removed Hex registry key" $regKey
            $parent = Split-Path $regKey -Parent
            Remove-EmptyRegistryKeyIfUnused $parent
        } catch {
            Write-Warn "Could not remove Hex registry key" "$regKey - $($_.Exception.Message)"
            $failures += $regKey
        }
    }
    foreach ($rootKey in $UninstallRoots) {
        if (-not (Test-Path -LiteralPath $rootKey)) { continue }
        foreach ($key in @(Get-ChildItem -LiteralPath $rootKey -ErrorAction SilentlyContinue)) {
            $props = Get-ItemProperty -LiteralPath $key.PSPath -ErrorAction SilentlyContinue
            if (-not (Test-OfficialHexUninstallEntry -Properties $props -KeyName "$($key.PSChildName)" -Root $Root)) { continue }
            try {
                Remove-Item -LiteralPath $key.PSPath -Recurse -Force -ErrorAction Stop
                Write-Ok "Removed Hex uninstall entry" "$($props.DisplayName) ($($key.PSChildName))"
            } catch {
                Write-Warn "Could not remove Hex uninstall entry" "$($key.PSChildName) - $($_.Exception.Message)"
                $failures += $key.PSChildName
            }
        }
    }
    foreach ($runKey in $RunKeys) {
        if (-not (Test-Path -LiteralPath $runKey)) { continue }
        $props = Get-ItemProperty -LiteralPath $runKey -ErrorAction SilentlyContinue
        if (-not $props) { continue }
        $rootFull = ([IO.Path]::GetFullPath($Root)).TrimEnd('\')
        foreach ($prop in @($props.PSObject.Properties)) {
            if ($prop.Name -like 'PS*' -or -not "$($prop.Value)" -or "$($prop.Value)".IndexOf($rootFull, [StringComparison]::OrdinalIgnoreCase) -lt 0) { continue }
            try {
                Remove-ItemProperty -LiteralPath $runKey -Name $prop.Name -ErrorAction Stop
                Write-Ok "Removed Hex startup registry value" "$runKey\$($prop.Name)"
            } catch {
                Write-Warn "Could not remove Hex startup registry value" "$runKey\$($prop.Name) - $($_.Exception.Message)"
                $failures += "$runKey\$($prop.Name)"
            }
        }
    }
    if (Test-Path -LiteralPath $Root) {
        try {
            Remove-Item -LiteralPath $Root -Recurse -Force -ErrorAction Stop
            Write-Ok "Removed official Hex folder" $Root
        } catch {
            Write-Warn "Could not remove official Hex folder" "$Root - $($_.Exception.Message)"
            $failures += $Root
        }
    }
    return $failures
}

function Invoke-Uninstall {
    Write-Host ""
    Write-Host "  Clean uninstall" -ForegroundColor Cyan
    Write-Host ("  " + ("-" * 58)) -ForegroundColor DarkGray
    $leftovers = @()
    $candidateDirs = @($InstallDir, "$env:LOCALAPPDATA\lerni-typist", "$env:LOCALAPPDATA\hex-tinyasr") | Select-Object -Unique
    $shell = New-Object -ComObject WScript.Shell
    $startMenu = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
    $startup = "$startMenu\Startup"
    $links = @(
        "$startMenu\Lerni Typist\Hex Dictation.lnk",
        "$startMenu\Lerni Typist\TinyASR Server.lnk",
        "$startup\lerni-typist-start-server.lnk",
        "$startup\TinyASR Server.lnk"
    )
    $hasLerni = $false
    foreach ($dir in $candidateDirs) { if (Test-Path $dir) { $hasLerni = $true } }
    foreach ($lnk in $links) { if (Test-Path $lnk) { $hasLerni = $true } }
    $settingsCheck = "$env:APPDATA\hex\settings.json"
    if (-not $hasLerni -and (Test-Path $settingsCheck)) {
        try {
            $raw = Get-Content $settingsCheck -Raw -Encoding UTF8
            if ($raw -match '127\.0\.0\.1:8092|labs\.remote_dictation') { $hasLerni = $true }
        } catch { }
    }
    $officialHex = Get-OfficialHexInfo
    if (-not $hasLerni -and -not $officialHex) {
        Write-Ok "Lerni Typist is not installed"
        return
    }
    if ($officialHex) {
        Write-Host "  Official Hex is also installed:" -ForegroundColor Cyan
        Write-Host "    App folder  $($officialHex.Root)" -ForegroundColor Gray
        foreach ($officialShortcut in @($officialHex.Shortcuts)) {
            Write-Host "    Shortcut    $officialShortcut" -ForegroundColor Gray
        }
        Write-Host "  Lerni Typist did not create it; it is kept unless you confirm removal." -ForegroundColor Gray
    }
    if ($hasLerni) {
        Write-Host "  This removes Lerni Typist files, shortcuts, and TinyASR Server." -ForegroundColor Gray
        $answer = ""
        try { $answer = Read-Host "  Remove Lerni Typist? Type Y for yes or N for no - press Enter for no" } catch { }
        if (-not ($answer -and $answer.Trim() -match '^(y|yes)$')) {
            Write-Ok "Uninstall cancelled"
            return
        }
    }
    $removeOfficialHex = $false
    if ($officialHex) {
        Write-Host ""
        Write-Host "  Remove official Hex too?" -ForegroundColor Cyan
        Write-Host "  This deletes its app folder, shortcuts, settings/backup, and related registry keys." -ForegroundColor Gray
        $officialAnswer = ""
        try { $officialAnswer = Read-Host "  Remove official Hex completely? Type Y for yes or N to keep - press Enter for no" } catch { }
        $removeOfficialHex = [bool]($officialAnswer -and $officialAnswer.Trim() -match '^(y|yes)$')
    }
    if (-not $hasLerni -and -not $removeOfficialHex) {
        Write-Ok "Lerni Typist is not installed"
        if ($officialHex) { Write-Warn "Official Hex was kept" $officialHex.Root }
        return
    }
    if (Get-Process -Name hex -ErrorAction SilentlyContinue) {
        throw "Hex is running. Quit Hex from the tray, then run uninstall again."
    }
    if ($hasLerni) {
        foreach ($root in $candidateDirs) {
            if (Test-Path $root) {
                try { Stop-OwnTinyAsrServer $root | Out-Null }
                catch { Write-Warn "Could not stop TinyASR Server" $_.Exception.Message; $leftovers += "TinyASR Server process" }
            }
        }
        foreach ($lnk in $links) {
            if (Test-Path $lnk) {
                if ($lnk -eq "$startup\TinyASR Server.lnk" -and -not (Test-OldStartupShortcutOwned $lnk $candidateDirs)) {
                    Write-Warn "Old Startup shortcut left in place (not recognized as Lerni Typist)" $lnk
                    continue
                }
                try {
                    Remove-Item -LiteralPath $lnk -Force -ErrorAction Stop
                    Write-Ok "Removed shortcut" $lnk
                } catch {
                    Write-Warn "Could not remove shortcut" "$lnk - $($_.Exception.Message)"
                    $leftovers += $lnk
                }
            }
        }
        $menuFolder = "$startMenu\Lerni Typist"
        if (Test-Path $menuFolder) {
            if (@(Get-ChildItem -LiteralPath $menuFolder -Force -ErrorAction SilentlyContinue).Count -eq 0) {
                Remove-Item -LiteralPath $menuFolder -Force -ErrorAction SilentlyContinue
            } else {
                Write-Warn "Start Menu folder not empty; left in place" $menuFolder
                $leftovers += $menuFolder
            }
        }
        $settingsCleaned = Clear-HexLerniSettings
        if (-not $settingsCleaned) { $leftovers += "Hex settings cleanup" }
        $policyMarkers = @()
        foreach ($root in $candidateDirs) {
            $markerFile = Join-Path $root 'lerni-typist-policy.txt'
            if (Test-Path $markerFile) {
                try { $markerPath = (Get-Content -LiteralPath $markerFile -Raw).Trim(); if ($markerPath) { $policyMarkers += $markerPath } } catch { }
            }
        }
        $policyMarkers = @($policyMarkers | Select-Object -Unique)
        if (-not $removeOfficialHex) {
            foreach ($regKey in $policyMarkers) {
                if ($script:AllowedHexPolicyKeys -notcontains $regKey) {
                    Write-Warn "Ignored unrecognized Hex policy marker" $regKey
                    continue
                }
                if (-not (Test-Path $regKey)) { continue }
                $val = $null
                try { $val = (Get-ItemProperty -Path $regKey -Name DisableUpdates -ErrorAction Stop).DisableUpdates } catch { }
                if ($null -ne $val -and $val -eq 1) {
                    try {
                        Remove-ItemProperty -Path $regKey -Name DisableUpdates -ErrorAction Stop
                        Write-Ok "Removed Hex auto-update policy" $regKey
                        Remove-EmptyRegistryKeyIfUnused $regKey
                        Remove-EmptyRegistryKeyIfUnused (Split-Path $regKey -Parent)
                    } catch {
                        Write-Warn "Could not remove Hex auto-update policy" "$regKey - $($_.Exception.Message)"
                        $leftovers += $regKey
                    }
                }
            }
            foreach ($regKey in $script:AllowedHexPolicyKeys) {
                if ($policyMarkers -contains $regKey -or -not (Test-Path $regKey)) { continue }
                $val = $null
                try { $val = (Get-ItemProperty -Path $regKey -Name DisableUpdates -ErrorAction Stop).DisableUpdates } catch { }
                if ($null -ne $val -and $val -eq 1) {
                    Write-Warn "Hex auto-update policy left unchanged (not created by Lerni Typist)" "$regKey\DisableUpdates = 1"
                }
            }
        }
        foreach ($dir in $candidateDirs) {
            if (-not (Test-Path $dir)) { continue }
            $safe = (Test-Path "$dir\tinyasr") -or (Test-Path "$dir\hex") -or (Test-Path "$dir\bin")
            if (-not $safe) { Write-Warn "Skipped unrecognized folder" $dir; $leftovers += $dir; continue }
            try {
                Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction Stop
                Write-Ok "Removed install folder" $dir
            } catch {
                Write-Warn "Could not remove install folder" "$dir - $($_.Exception.Message)"
                $leftovers += $dir
            }
        }
    }
    if ($removeOfficialHex) {
        $officialFailures = @(Remove-OfficialHexInstall -Root $officialHex.Root)
        $leftovers += $officialFailures
    } elseif ($officialHex) {
        Write-Warn "Official Hex left installed" $officialHex.Root
    }
    $tempScript = Join-Path $env:TEMP 'lerni-typist.ps1'
    if (Test-Path $tempScript) { Remove-Item -LiteralPath $tempScript -Force -ErrorAction SilentlyContinue }
    if ($leftovers.Count -eq 0) {
        if ($hasLerni) {
            if (Test-Path -LiteralPath $script:InstallRootPointer) { Remove-Item -LiteralPath $script:InstallRootPointer -Force -ErrorAction SilentlyContinue }
            Write-Ok "Lerni Typist uninstalled cleanly"
        }
    } else { Write-Warn "Uninstall finished with leftovers" ($leftovers -join '; ') }
}

function Show-MainMenu {
    Write-Host ""
    Write-Host "   What do you want to do?" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "     1  Install or update" -ForegroundColor Gray
    Write-Host "     2  Check installation" -ForegroundColor Gray
    Write-Host "     3  Clean uninstall" -ForegroundColor Gray
    Write-Host "     4  Check TinyASR server status" -ForegroundColor Gray
    Write-Host "     5  Stop TinyASR server" -ForegroundColor Gray
    Write-Host ""
}
function Wait-ReturnOrExit {
    $reply = ""
    try { $reply = Read-Host "  Type 0 to go back to the main menu, or press Enter to exit" } catch { return $false }
    return ("$reply".Trim() -eq "0")
}
function Invoke-CheckTinyAsrStatus {
    Write-Host ""
    Write-Host "  TinyASR server status" -ForegroundColor Cyan
    Write-Host ("  " + ("-" * 58)) -ForegroundColor DarkGray
    if (Test-TinyAsrHealthy) {
        Write-Ok "TinyASR server is running" "http://127.0.0.1:8092/health"
    } else {
        Write-Detail "TinyASR server is not answering on port 8092" 2
    }
    $portPid = Get-Port8092OwnerPid
    if ($portPid) {
        $owner = Get-Process -Id $portPid -ErrorAction SilentlyContinue
        $ownerName = if ($owner) { $owner.ProcessName } else { "unknown process" }
        $ownerPath = ""
        if ($owner) { try { $ownerPath = $owner.Path } catch { } }
        Write-Detail "Port 8092 is used by $ownerName (PID $portPid)" 2
        if ($ownerPath) { Write-Detail $ownerPath 4 }
    } else {
        Write-Detail "Port 8092 is free" 2
    }
    $procs = @(Get-Process -Name 'tinyasr-server' -ErrorAction SilentlyContinue)
    if ($procs.Count -eq 0) {
        Write-Detail "No tinyasr-server.exe process found" 2
    } else {
        foreach ($proc in $procs) {
            $procPath = ""
            try { $procPath = $proc.Path } catch { }
            Write-Detail "tinyasr-server.exe running (PID $($proc.Id)) $procPath" 2
        }
    }
}
function Invoke-StopTinyAsrServer {
    Write-Host ""
    Write-Host "  Stop TinyASR server" -ForegroundColor Cyan
    Write-Host ("  " + ("-" * 58)) -ForegroundColor DarkGray
    $stopped = $false
    $roots = @($InstallDir, "$env:LOCALAPPDATA\lerni-typist", "$env:LOCALAPPDATA\hex-tinyasr") | Select-Object -Unique
    foreach ($root in $roots) {
        if (-not (Test-Path $root)) { continue }
        try {
            if (Stop-OwnTinyAsrServer $root) { $stopped = $true }
        } catch {
            Write-Warn "Could not stop TinyASR Server" $_.Exception.Message
        }
    }
    if ($stopped) {
        Write-Ok "TinyASR server stopped"
    } elseif (Test-TinyAsrHealthy) {
        Write-Warn "TinyASR server is running from an unknown folder; not stopped" "Use Task Manager to stop tinyasr-server.exe"
    } else {
        Write-Ok "TinyASR server is not running"
    }
}

# ──────────────────────────────────────────────
# Main menu: install / check / uninstall / server status / stop server
# ──────────────────────────────────────────────
function Resolve-InstalledDir {
    param([string]$Fallback)
    $inferredDir = Get-InstalledDirFromShortcut
    if (-not $inferredDir -and (Test-Path -LiteralPath $script:InstallRootPointer)) {
        try {
            $pointerDir = (Get-Content -LiteralPath $script:InstallRootPointer -Raw).Trim()
            if ($pointerDir) { $inferredDir = $pointerDir }
        } catch { }
    }
    if ($inferredDir -and (Test-Path -LiteralPath $inferredDir)) { return $inferredDir }
    return $Fallback
}
try { $InstallDir = [IO.Path]::GetFullPath($InstallDir) } catch { }
if (-not $PSBoundParameters.ContainsKey('InstallDir')) {
    $InstallDir = Resolve-InstalledDir -Fallback $InstallDir
}
Show-Banner
while ($true) {
    Show-MainMenu
    $mode = $null
    for ($try = 0; $try -lt 3; $try++) {
        $answer = ""
        try { $answer = Read-Host "  Enter a number from the choices above (1 to 5) - press Enter for 1" } catch { break }
        $a = "$answer".Trim()
        if (-not $a -or $a -eq "1") { $mode = "install"; break }
        if ($a -eq "2") { $mode = "check"; break }
        if ($a -eq "3") { $mode = "uninstall"; break }
        if ($a -eq "4") { $mode = "server-status"; break }
        if ($a -eq "5") { $mode = "stop-server"; break }
        Write-Host "  Please enter 1, 2, 3, 4 or 5." -ForegroundColor Yellow
    }
    if (-not $mode) {
        Write-Host "  No valid choice entered. Exiting without changes." -ForegroundColor Yellow
        exit 0
    }
    if ($mode -eq "check") {
        Invoke-CheckInstallation
        if (Wait-ReturnOrExit) { continue }
        exit 0
    }
    if ($mode -eq "uninstall") {
        Invoke-Uninstall
        if (-not $PSBoundParameters.ContainsKey('InstallDir')) {
            $InstallDir = Resolve-InstalledDir -Fallback "$env:LOCALAPPDATA\lerni-typist"
            try { $InstallDir = [IO.Path]::GetFullPath($InstallDir) } catch { }
        }
        if (Wait-ReturnOrExit) { continue }
        exit 0
    }
    if ($mode -eq "server-status") {
        Invoke-CheckTinyAsrStatus
        if (Wait-ReturnOrExit) { continue }
        exit 0
    }
    if ($mode -eq "stop-server") {
        Invoke-StopTinyAsrServer
        if (Wait-ReturnOrExit) { continue }
        exit 0
    }

$script:StepNo = 0
$script:WarnCount = 0
$script:ServerWasRunning = $false
$script:ServerRestarted = $false
$script:RestartRoots = @()
# ──────────────────────────────────────────────
# 1. Pre-flight: Hex must be closed (it rewrites settings.json on exit)
# ──────────────────────────────────────────────
Start-Step "Getting ready"
if (Get-Process -Name hex -ErrorAction SilentlyContinue) {
    throw "Hex is running. Quit Hex from the tray, then re-run this script."
}
Write-Ok "Hex is not running"

$serverWasRunning = $false
foreach ($ownRoot in @($InstallDir, "$env:LOCALAPPDATA\lerni-typist", "$env:LOCALAPPDATA\hex-tinyasr") | Select-Object -Unique) {
    if (-not (Test-Path $ownRoot)) { continue }
    if (Stop-OwnTinyAsrServer $ownRoot) {
        $serverWasRunning = $true
        $script:RestartRoots += $ownRoot
    }
}
$script:ServerWasRunning = $serverWasRunning
for ($i = 0; $i -lt 20; $i++) {
    if (-not (Get-Port8092OwnerPid)) { break }
    Start-Sleep -Milliseconds 250
}
$portPid = Get-Port8092OwnerPid
if ($portPid) { throw "Port 8092 is already in use by another program (PID $portPid). Close it and re-run setup." }
if ($serverWasRunning) {
    Write-Ok "Stopped old TinyASR Server for update" "It will be started again after setup"
} else {
    Write-Ok "Port 8092 is free"
}

Ensure-Dir $InstallDir
Ensure-Dir "$InstallDir\hex"
Ensure-Dir "$InstallDir\tinyasr\models"
foreach ($d in @($InstallDir, "$InstallDir\hex", "$InstallDir\tinyasr\models")) {
    Assert-True (Test-Path $d) "Folder missing: $d"
}
Write-Ok "Install folders ready" $InstallDir
try {
    [IO.File]::WriteAllText($script:InstallRootPointer, $InstallDir, [Text.UTF8Encoding]::new($false))
} catch {
    Write-Warn "Could not save install folder location" "$($script:InstallRootPointer) - $($_.Exception.Message)"
}
$checksumFile = "$InstallDir\lerni-typist-checksums.json"
$oldInstall = "$env:LOCALAPPDATA\hex-tinyasr"
if ($oldInstall -ne $InstallDir -and (Test-Path "$oldInstall\hex\hex.exe")) {
    Write-Warn "Old Lerni Typist folder found (no longer used; safe to delete)" $oldInstall
}

# ──────────────────────────────────────────────
# 2. Fetch Hex manifest (for current URLs + hashes)
# ──────────────────────────────────────────────
Start-Step "Check the latest Hex app"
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
$hexExeSize = if ($winExe.PSObject.Properties['size']) { [long]$winExe.size } else { 0 }
$hexCliSize = if ($winCli.PSObject.Properties['size']) { [long]$winCli.size } else { 0 }
Assert-True ($hexExeUrl -match '^https://' -and $hexExeUrl -ne $manifestUrl) "Hex exe URL did not resolve: $hexExeUrl"
Assert-True ($hexCliUrl -match '^https://' -and $hexCliUrl -ne $manifestUrl) "Hex cli URL did not resolve: $hexCliUrl"
Write-Ok "Hex download info ready" "Hex $ver ($HexChannel) - Windows x64 + command-line, checksums present"

# Existing Hex: Lerni Typist copy first, else the official direct install (%APPDATA%\hex).
$hexDownloadBytes = $hexExeSize + $hexCliSize
$sizeText = if ($hexDownloadBytes -gt 0) { "download $('{0:N1}' -f ($hexDownloadBytes / 1MB)) MB" } else { "size unknown" }
$hexExePath = "$InstallDir\hex\hex.exe"
$hexCliPath = "$InstallDir\hex\hex.com"
$useExistingHex = $false
$foundHex = $null
$existingVer = $null
$hexAlreadyCurrent = $false
if (Test-Path $hexCliPath) {
    try { $existingVer = (& $hexCliPath --version 2>$null) -split '\s+' | Select-Object -Last 1 } catch { }
    if ($existingVer -eq $ver) {
        $hexAlreadyCurrent = $true
        Write-Ok "Lerni Typist Hex is already up to date" "Version $ver"
    } elseif ($existingVer) {
        $foundHex = [pscustomobject]@{ Source = 'Lerni Typist'; Version = $existingVer; Exe = $hexExePath; Cli = $hexCliPath }
    } else {
        Write-Warn "Existing Hex files look unusable; they will be downloaded again" $InstallDir
    }
}
if (-not $foundHex -and -not $existingVer) {
    # Official direct install: %APPDATA%\hex\install.json + current-version + versions\<ver>\hex.exe.
    $appDataHex = "$env:APPDATA\hex"
    if ((Test-Path "$appDataHex\install.json") -and (Test-Path "$appDataHex\current-version")) {
        $officialVer = (Get-Content "$appDataHex\current-version" -Raw).Trim()
        $officialExe = Join-Path $appDataHex "versions\$officialVer\hex.exe"
        if (-not (Test-Path $officialExe)) {
            $latestDir = $null
            foreach ($d in @(Get-ChildItem "$appDataHex\versions" -Directory -ErrorAction SilentlyContinue)) {
                if (-not $latestDir -or (Test-VersionOlder $latestDir.Name $d.Name)) { $latestDir = $d }
            }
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
    if ($foundHex.Version -eq $ver) {
        $useExistingHex = $true
        $hexExePath = $foundHex.Exe
        $hexCliPath = $foundHex.Cli
        Write-Ok "Using existing Hex (already matches setup version)" "$ver at $(Split-Path $foundHex.Exe -Parent)"
    } else {
        $relation = if (Test-VersionOlder $foundHex.Version $ver) { "Older" } else { "Different" }
        $label = if ($foundHex.Source -eq 'Lerni Typist') { "Lerni Typist Hex" } else { "Hex install" }
        Write-Host "  $relation $label found." -ForegroundColor Cyan
        Write-Detail "Installed: $($foundHex.Version) at $(Split-Path $foundHex.Exe -Parent)" 4
        Write-Detail "Setup version: $ver | $sizeText" 4
        $answer = "d"
        try {
            $answer = Read-Host "  Keep existing Hex or download new? Type K to keep, or D to download ($sizeText) - press Enter for D"
        } catch { }
        if ($answer -and ($answer.Trim() -match '^(k|keep)$')) {
            $useExistingHex = $true
            $hexExePath = $foundHex.Exe
            $hexCliPath = $foundHex.Cli
            Write-Warn "Keeping existing Hex; new version not downloaded. Remote Dictation may be missing or outdated in the old version." "Version $($foundHex.Version) kept"
        } else {
            Write-Ok "Will download Hex" "$ver | $sizeText"
            if ($foundHex.Source -ne 'Lerni Typist') {
                Write-Warn "Existing Hex stays installed; Lerni Typist will use its own copy" "Old Hex: $($foundHex.Version) | New copy: $InstallDir"
            }
        }
    }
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
            Write-Ok "Installed Hex matches setup version" "$($app.DisplayName) $installedVer$where"
        } else {
            Write-Warn "Other Hex install found. Lerni Typist uses its own copy - start it from the 'Hex Dictation' shortcut, or uninstall the old Hex to avoid confusion." "$($app.DisplayName) $installedVer$where"
        }
    }
}

# ──────────────────────────────────────────────
# 3. Hex portable + CLI: keep the old copy or download the manifest version
# ──────────────────────────────────────────────
if ($useExistingHex) {
    Start-Step "Use existing Hex"
    Assert-True ((Test-Path $hexExePath) -and (Test-Path $hexCliPath)) "Existing Hex files missing"
    # Probe with hex.com (the console entry point) — hex.exe is GUI-only.
    $rawVersion = & $hexCliPath --version 2>$null
    Assert-True ($LASTEXITCODE -eq 0) "Hex CLI failed to start (exit $LASTEXITCODE)"
    $reported = ($rawVersion -split '\s+' | Select-Object -Last 1)
    Assert-True ($reported -eq $foundHex.Version) "existing Hex reports '$reported', expected '$($foundHex.Version)'"
    Write-Ok "Existing Hex ready (download skipped)" "$reported at $(Split-Path $hexExePath -Parent)"
} else {
    if ($hexAlreadyCurrent) { Start-Step "Verify existing Hex" } else { Start-Step "Download Hex" }
    # hex.com must sit next to hex.exe: it looks for sibling hex.exe and refuses to run otherwise.
    Download-File $hexExeUrl $hexExePath $hexExeSha -ExpectedSize $hexExeSize
    Download-File $hexCliUrl $hexCliPath $hexCliSha -ExpectedSize $hexCliSize

    Assert-True ((Test-Path $hexExePath) -and (Test-Path $hexCliPath)) "Hex files missing after download"
    # Probe with hex.com (the console entry point) — hex.exe is GUI-only.
    $rawVersion = & $hexCliPath --version 2>$null
    Assert-True ($LASTEXITCODE -eq 0) "Hex CLI failed to start (exit $LASTEXITCODE)"
    $reported = ($rawVersion -split '\s+' | Select-Object -Last 1)
    Assert-True ($reported -eq $ver) "downloaded Hex reports '$reported', expected '$ver'"
    Write-Ok "Hex is ready" "Version $reported"
}

# ──────────────────────────────────────────────
# 4. Download TinyASR server + VAD (same files for every language)
# ──────────────────────────────────────────────
Start-Step "Download TinyASR speech server"
$ghHeaders = @{ 'User-Agent' = 'lerni-typist-setup' }

# Server: latest release asset + its sha256/size from the GitHub API.
# shortcut: tracks /latest (auto-upgrades on re-run); pin a release when reproducibility matters
$release = $null
$serverAsset = $null
$releaseError = ""
$tinyasrServerPath = "$InstallDir\tinyasr\tinyasr-server.exe"
try {
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/tikhomirov/tinyasr-server/releases/latest" -Headers $ghHeaders -TimeoutSec 30
    $serverAsset = $release.assets | Where-Object { $_.name -eq 'tinyasr-server-windows-x86_64.exe' } | Select-Object -First 1
} catch {
    $releaseError = $_.Exception.Message
}
if (-not $serverAsset -or "$($serverAsset.digest)" -notmatch '^sha256:[0-9a-fA-F]{64}$') {
    if (Test-SavedFileCurrent -MetadataPath $checksumFile -Name 'tinyasr-server.exe' -Path $tinyasrServerPath) {
        Write-Ok "Using existing TinyASR server verified by saved checksum" $tinyasrServerPath
        $serverKept = $true
        $serverSha = ""
    } else {
        $detail = if ($releaseError) { " ($releaseError)" } else { "" }
        throw "Could not verify the latest TinyASR server download: missing SHA-256 digest from GitHub$detail. Check your internet connection and run setup again."
    }
} else {
    $serverUrl = $serverAsset.browser_download_url
    Assert-True ($serverUrl -match '^https://') "TinyASR server download URL is not HTTPS"
    $serverSha = $serverAsset.digest.Substring(7)
    $serverSize = [long]$serverAsset.size
    $serverTag = if ($release.tag_name) { $release.tag_name } else { "" }
    $serverKept = Resolve-ExistingOrDownload -Label "TinyASR server" -OutPath $tinyasrServerPath -Url $serverUrl -ExpectedSha256 $serverSha -ExpectedSize $serverSize -CurrentVersion $serverTag
    Save-FileChecksum -MetadataPath $checksumFile -Name 'tinyasr-server.exe' -Path $tinyasrServerPath
}

# Models from dkaraush/tinyasr: contents API gives size + git blob SHA-1.
$modelInfo = @{}
try {
    $listing = Invoke-RestMethod -Uri "https://api.github.com/repos/dkaraush/tinyasr/contents/models" -Headers $ghHeaders -TimeoutSec 30
    foreach ($f in $listing) { $modelInfo[$f.name] = $f }
} catch {
    Write-Warn "Could not read TinyASR model info; using saved checksums when available" $_.Exception.Message
}
$modelBase = "https://raw.githubusercontent.com/dkaraush/tinyasr/main/models"
$vadPath = "$InstallDir\tinyasr\models\silero_vad.onnx.gz"
$info = $modelInfo["silero_vad.onnx.gz"]
$vadSha = if ($info) { $info.sha } else { "" }
$vadSize = if ($info) { [long]$info.size } else { 0 }
if (-not $vadSha) {
    if (Test-SavedFileCurrent -MetadataPath $checksumFile -Name 'silero_vad.onnx.gz' -Path $vadPath) {
        Write-Ok "Using existing Silero VAD verified by saved checksum" $vadPath
        $vadKept = $true
    } else {
        throw "Could not verify the Silero VAD download: missing checksum metadata from GitHub. Check your internet connection and run setup again."
    }
} else {
    $vadKept = Resolve-ExistingOrDownload -Label "Silero VAD" -OutPath $vadPath -Url "$modelBase/silero_vad.onnx.gz" -ExpectedGitSha1 $vadSha -ExpectedSize $vadSize
    Save-FileChecksum -MetadataPath $checksumFile -Name 'silero_vad.onnx.gz' -Path $vadPath
}
foreach ($f in @($tinyasrServerPath, $vadPath)) {
    Assert-True ((Test-Path $f) -and (Get-Item $f).Length -gt 0) "Missing or empty: $f"
}
Write-Ok "TinyASR server and Silero VAD ready" "Same files for every language"

# ──────────────────────────────────────────────
# 5. Choose dictation language, download that model pack
# ──────────────────────────────────────────────
Start-Step "Choose your dictation language"
# One TinyASR model pack covers one or more languages; language code is also sent by Hex
# as the request `language` and set as TINYASR_LANG in the launcher.
$languagePacks = @{
    'af'  = @('Afrikaans',   'nl-sv-no-da-is-af.tzf.gz')
    'am'  = @('Amharic',     'am.tzf.gz')
    'ar'  = @('Arabic',      'ar.tzf.gz')
    'as'  = @('Assamese',    'gu-bn-pa-si-or-as.tzf.gz')
    'az'  = @('Azerbaijani', 'tr-az.tzf.gz')
    'ba'  = @('Bashkir',     'tt-ba.tzf.gz')
    'be'  = @('Belarusian',  'be.tzf.gz')
    'bg'  = @('Bulgarian',   'bg-sr-hr-bs-sl-mk.tzf.gz')
    'bn'  = @('Bengali',     'bn.tzf.gz')
    'bs'  = @('Bosnian',     'bg-sr-hr-bs-sl-mk.tzf.gz')
    'cs'  = @('Czech',       'pl-cs-sk.tzf.gz')
    'da'  = @('Danish',      'nl-sv-no-da-is-af.tzf.gz')
    'de'  = @('German',      'fr-de.tzf.gz')
    'el'  = @('Greek',       'el.tzf.gz')
    'en'  = @('English',     'en-ru-uk.tzf.gz')
    'es'  = @('Spanish',     'en-es-it-pt.tzf.gz')
    'et'  = @('Estonian',    'hu-fi-et.tzf.gz')
    'fa'  = @('Persian',     'fa.tzf.gz')
    'fi'  = @('Finnish',     'hu-fi-et.tzf.gz')
    'fr'  = @('French',      'fr-de.tzf.gz')
    'gu'  = @('Gujarati',    'gu-bn-pa-si-or-as.tzf.gz')
    'he'  = @('Hebrew',      'he.tzf.gz')
    'hi'  = @('Hindi',       'hi-mr-ur.tzf.gz')
    'hr'  = @('Croatian',    'bg-sr-hr-bs-sl-mk.tzf.gz')
    'hu'  = @('Hungarian',   'hu-fi-et.tzf.gz')
    'hy'  = @('Armenian',    'ka-hy.tzf.gz')
    'id'  = @('Indonesian',  'id-ms.tzf.gz')
    'is'  = @('Icelandic',   'nl-sv-no-da-is-af.tzf.gz')
    'it'  = @('Italian',     'en-es-it-pt.tzf.gz')
    'ja'  = @('Japanese',    'ja.tzf.gz')
    'ka'  = @('Georgian',    'ka-hy.tzf.gz')
    'kk'  = @('Kazakh',      'kk-ky.tzf.gz')
    'km'  = @('Khmer',       'en-km.tzf.gz')
    'kn'  = @('Kannada',     'ta-te-kn-ml.tzf.gz')
    'ko'  = @('Korean',      'ko.tzf.gz')
    'ku'  = @('Kurdish',     'ku.tzf.gz')
    'ky'  = @('Kyrgyz',      'kk-ky.tzf.gz')
    'lo'  = @('Lao',         'th-lo.tzf.gz')
    'lt'  = @('Lithuanian',  'lt-lv.tzf.gz')
    'lv'  = @('Latvian',     'lt-lv.tzf.gz')
    'mk'  = @('Macedonian',  'bg-sr-hr-bs-sl-mk.tzf.gz')
    'ml'  = @('Malayalam',   'ta-te-kn-ml.tzf.gz')
    'mn'  = @('Mongolian',   'mn.tzf.gz')
    'mr'  = @('Marathi',     'hi-mr-ur.tzf.gz')
    'ms'  = @('Malay',       'id-ms.tzf.gz')
    'my'  = @('Burmese',     'my.tzf.gz')
    'nl'  = @('Dutch',       'nl-sv-no-da-is-af.tzf.gz')
    'no'  = @('Norwegian',   'nl-sv-no-da-is-af.tzf.gz')
    'or'  = @('Odia',        'gu-bn-pa-si-or-as.tzf.gz')
    'pa'  = @('Punjabi',     'gu-bn-pa-si-or-as.tzf.gz')
    'pl'  = @('Polish',      'pl-cs-sk.tzf.gz')
    'pt'  = @('Portuguese',  'en-es-it-pt.tzf.gz')
    'ro'  = @('Romanian',    'ro-sq.tzf.gz')
    'ru'  = @('Russian',     'en-ru-uk.tzf.gz')
    'si'  = @('Sinhala',     'gu-bn-pa-si-or-as.tzf.gz')
    'sk'  = @('Slovak',      'pl-cs-sk.tzf.gz')
    'sl'  = @('Slovenian',   'bg-sr-hr-bs-sl-mk.tzf.gz')
    'sq'  = @('Albanian',    'ro-sq.tzf.gz')
    'sr'  = @('Serbian',     'bg-sr-hr-bs-sl-mk.tzf.gz')
    'sv'  = @('Swedish',     'nl-sv-no-da-is-af.tzf.gz')
    'ta'  = @('Tamil',       'ta-te-kn-ml.tzf.gz')
    'te'  = @('Telugu',      'ta-te-kn-ml.tzf.gz')
    'tg'  = @('Tajik',       'tg.tzf.gz')
    'th'  = @('Thai',        'th-lo.tzf.gz')
    'tk'  = @('Turkmen',     'tk.tzf.gz')
    'tr'  = @('Turkish',     'tr-az.tzf.gz')
    'tt'  = @('Tatar',       'tt-ba.tzf.gz')
    'uk'  = @('Ukrainian',   'en-ru-uk.tzf.gz')
    'ur'  = @('Urdu',        'hi-mr-ur.tzf.gz')
    'uz'  = @('Uzbek',       'uz.tzf.gz')
    'vi'  = @('Vietnamese',  'vi.tzf.gz')
    'yue' = @('Cantonese',   'yue.tzf.gz')
    'zh'  = @('Chinese',     'zh.tzf.gz')
}
Write-Host "  Available languages (type the code, then Enter):" -ForegroundColor Gray
$langCodes = @($languagePacks.Keys | Sort-Object)
for ($i = 0; $i -lt $langCodes.Count; $i += 4) {
    $row = @()
    for ($j = 0; $j -lt 4 -and ($i + $j) -lt $langCodes.Count; $j++) {
        $c = $langCodes[$i + $j]
        $row += ("{0,-3} {1,-14}" -f $c, $languagePacks[$c][0])
    }
    Write-Host ("    " + ($row -join ' ')) -ForegroundColor Gray
}
$langCode = $null
for ($try = 0; $try -lt 3; $try++) {
    $answer = ""
    try { $answer = Read-Host "  Enter a language code from the list above - press Enter for en" } catch { break }
    $c = "$answer".Trim().ToLowerInvariant()
    if (-not $c) { $c = "en" }
    if ($languagePacks.ContainsKey($c)) { $langCode = $c; break }
    Write-Host "  Unknown language '$answer'. Enter one of the codes listed above." -ForegroundColor Yellow
}
if (-not $langCode) { throw "No valid language selected. Run setup again." }
$langName = $languagePacks[$langCode][0]
$langPack = $languagePacks[$langCode][1]
Write-Ok "Language selected: $langName ($langCode)" "Voice model: $langPack"
$modelPackPath = "$InstallDir\tinyasr\models\$langPack"
$info = $modelInfo[$langPack]
$modelSha = if ($info) { $info.sha } else { "" }
$modelSize = if ($info) { [long]$info.size } else { 0 }
if (-not $modelSha) {
    if (Test-SavedFileCurrent -MetadataPath $checksumFile -Name $langPack -Path $modelPackPath) {
        Write-Ok "Existing $langName voice model verified by saved checksum" $modelPackPath
        $modelKept = $true
    } else {
        throw "Could not verify the $langName voice model download: missing checksum metadata from GitHub. Check your internet connection and run setup again."
    }
} else {
    $modelKept = Resolve-ExistingOrDownload -Label "$langName voice model" -OutPath $modelPackPath -Url "$modelBase/$langPack" -ExpectedGitSha1 $modelSha -ExpectedSize $modelSize
    Save-FileChecksum -MetadataPath $checksumFile -Name $langPack -Path $modelPackPath
}
Assert-True ((Test-Path $modelPackPath) -and (Get-Item $modelPackPath).Length -gt 0) "Missing or empty model pack: $langPack"
$otherPacks = @(Get-ChildItem "$InstallDir\tinyasr\models" -Filter '*.tzf.gz' -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne $langPack })
if ($otherPacks.Count -gt 0) {
    Write-Warn "Other language voice models are installed but unused (safe to delete)" (($otherPacks | ForEach-Object { $_.Name }) -join ', ')
}
Write-Ok "$langName voice model ready" "Pack: $langPack"

# ──────────────────────────────────────────────
# 6. Write TinyASR server launchers (visible bat + hidden vbs)
# ──────────────────────────────────────────────
Start-Step "Set up TinyASR launcher"
$serverBat = @"
@echo off
set "TINYASR_MODEL_DIR=%~dp0models"
set "TINYASR_ASR_FILE=$langPack"
set "TINYASR_LANG=$langCode"
set "PORT=8092"
"%~dp0tinyasr-server.exe" > "%~dp0lerni-typist-server.log" 2>&1
"@
$serverHiddenTemplate = @'
Set fso = CreateObject("Scripting.FileSystemObject")
Set shell = CreateObject("WScript.Shell")
quiet = False
For Each arg In WScript.Arguments
    If arg = "--quiet" Then quiet = True
    If arg = "--selftest" Then WScript.Quit 0
Next
scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
Function HasTinyAsrProcess()
    HasTinyAsrProcess = False
    On Error Resume Next
    Set wmi = GetObject("winmgmts:\\.\root\cimv2")
    Set procs = wmi.ExecQuery("SELECT ProcessId FROM Win32_Process WHERE Name = 'tinyasr-server.exe'")
    If Err.Number = 0 Then
        For Each p In procs
            HasTinyAsrProcess = True
            Exit For
        Next
    End If
    Err.Clear
    On Error GoTo 0
End Function
Function IsHealthy()
    IsHealthy = False
    On Error Resume Next
    Set http = CreateObject("MSXML2.XMLHTTP")
    http.Open "GET", "http://127.0.0.1:8092/health", False
    http.Send
    If Err.Number = 0 Then
        If http.Status = 200 Then IsHealthy = HasTinyAsrProcess()
    End If
    Err.Clear
    On Error GoTo 0
End Function
If IsHealthy() Then WScript.Quit 0
Set env = shell.Environment("Process")
env("TINYASR_MODEL_DIR") = scriptDir & "\models"
env("TINYASR_ASR_FILE") = "__PACK__"
env("TINYASR_LANG") = "__LANG__"
env("PORT") = "8092"
On Error Resume Next
shell.Run """" & scriptDir & "\tinyasr-server.exe""", 0, False
runErr = Err.Number
Err.Clear
On Error GoTo 0
If runErr = 0 Then
    For i = 1 To 30
        WScript.Sleep 500
        If IsHealthy() Then WScript.Quit 0
    Next
End If
On Error Resume Next
Set log = fso.OpenTextFile(scriptDir & "\lerni-typist-server.log", 8, True)
log.WriteLine Now & " - TinyASR Server did not answer at http://127.0.0.1:8092/health"
log.Close
If Not quiet Then shell.Popup "TinyASR Server did not start." & vbCrLf & "Check the log: " & scriptDir & "\lerni-typist-server.log", 10, "Lerni Typist", 48
Err.Clear
On Error GoTo 0
WScript.Quit 1
'@
$serverHidden = $serverHiddenTemplate.Replace('__PACK__', $langPack).Replace('__LANG__', $langCode)
$batPath = "$InstallDir\tinyasr\lerni-typist-start-server.bat"
$vbsPath = "$InstallDir\tinyasr\lerni-typist-start-server.vbs"
$legacyBatPath = "$InstallDir\tinyasr\start-server.bat"
$newBatText = ($serverBat -replace "`r`n", "`n").Trim()
$launcherUpdated = $true
if (Test-Path $batPath) {
    $oldBat = Get-Content $batPath -Raw
    $oldBatText = ("$oldBat" -replace "`r`n", "`n").Trim()
    if ($oldBatText -eq $newBatText) {
        $launcherUpdated = $false
        Write-Ok "TinyASR launcher is already up to date" "Pack $langPack | Language $langCode"
    } else {
        $oldLang = [regex]::Match($oldBatText, '(?m)^set "?TINYASR_LANG="?([^"\r\n]+)').Groups[1].Value
        $oldPack = [regex]::Match($oldBatText, '(?m)^set "?TINYASR_ASR_FILE="?([^"\r\n]+)').Groups[1].Value
        $oldPort = [regex]::Match($oldBatText, '(?m)^set "?PORT="?([^"\r\n]+)').Groups[1].Value
        Write-Warn "Older TinyASR launcher found; backing it up and updating" "Old: pack $oldPack, language $oldLang, port $oldPort | New: pack $langPack, language $langCode | Backup: lerni-typist-start-server.bat.bak"
        Copy-Item $batPath "$batPath.bak" -Force
    }
}
if ($launcherUpdated) {
    Set-Content -Path $batPath -Value $serverBat -Encoding ascii
}
$newVbsText = ($serverHidden -replace "`r`n", "`n").Trim()
$hiddenUpdated = $true
if (Test-Path $vbsPath) {
    $oldVbs = Get-Content $vbsPath -Raw
    if (("$oldVbs" -replace "`r`n", "`n").Trim() -eq $newVbsText) {
        $hiddenUpdated = $false
    } else {
        Copy-Item $vbsPath "$vbsPath.bak" -Force
        Write-Warn "Older background launcher found; backing it up and updating" "Backup: lerni-typist-start-server.vbs.bak"
    }
}
if ($hiddenUpdated) {
    Set-Content -Path $vbsPath -Value $serverHidden -Encoding ascii
}
try {
    & (Join-Path $env:SystemRoot 'System32\cscript.exe') //nologo $vbsPath --selftest 2>&1 | Out-Null
    $wshOk = ($LASTEXITCODE -eq 0)
} catch { $wshOk = $false }
Assert-True $wshOk "Windows Script Host is unavailable or disabled; cannot run the background server launcher"
$batText = Get-Content $batPath -Raw
$vbsText = Get-Content $vbsPath -Raw
Assert-True (
    $batText -match 'PORT=8092' -and
    $batText -match 'TINYASR_MODEL_DIR=%~dp0models' -and
    $batText -match "TINYASR_ASR_FILE=$([regex]::Escape($langPack))" -and
    $batText -match "TINYASR_LANG=$langCode"
) "server launcher content wrong"
Assert-True (
    $vbsText -match 'tinyasr-server\.exe' -and
    $vbsText -match '0, False' -and
    $vbsText -match 'health' -and
    $vbsText -match "TINYASR_ASR_FILE.*$([regex]::Escape($langPack))" -and
    $vbsText -match "TINYASR_LANG.*$langCode"
) "background launcher content wrong"
if ($launcherUpdated -or $hiddenUpdated) { Write-Ok "TinyASR launcher ready" "Pack $langPack | Language $langCode - runs in background" }

# ──────────────────────────────────────────────
# 7. Write Hex settings (Remote Dictation → TinyASR)
# ──────────────────────────────────────────────
Start-Step "Connect Hex to TinyASR"
$hexSettingsDir = "$env:APPDATA\hex"
Ensure-Dir $hexSettingsDir
$settingsFile = "$hexSettingsDir\settings.json"

# Hex 2479 reads nested objects from settings.json; dotted keys are only CLI names.
$settings = $script:HexLerniSettings

$merged = [pscustomobject]@{}
$changedSettings = @()
if (Test-Path $settingsFile) {
    if (-not (Test-Path "$settingsFile.bak")) { Copy-Item $settingsFile "$settingsFile.bak" -Force }
    try {
        $existing = Get-Content $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($null -eq $existing -or $existing -isnot [System.Management.Automation.PSCustomObject]) { throw "settings.json root is not a JSON object" }
        $merged = $existing
        foreach ($k in $settings.Keys) {
            $old = Get-JsonPath $merged $k
            $oldDisplay = if ($old.Found) { "'$($old.Value)'" } else { '<missing>' }
            if (-not $old.Found -or "$($old.Value)" -ne "$($settings[$k])") {
                $changedSettings += "${k}: $oldDisplay -> '$($settings[$k])'"
            }
        }
        if ($changedSettings.Count -eq 0) {
            Write-Ok "Existing Hex settings already have Lerni Typist options (other settings kept)" "Backup: $settingsFile.bak"
        } else {
            Write-Host "  Updating Lerni Typist settings in Hex:" -ForegroundColor Cyan
            Write-Detail "Backup: $settingsFile.bak" 4
            foreach ($change in $changedSettings) { Write-Host "    $change" -ForegroundColor DarkGray }
        }
    } catch {
        $merged = [pscustomobject]@{}
        Write-Warn "Existing Hex settings could not be parsed; starting fresh" "Backup: $settingsFile.bak"
    }
}
foreach ($k in $settings.Keys) { Set-JsonPath $merged $k $settings[$k] }

$json = $merged | ConvertTo-Json -Depth 20 -Compress
# WriteAllText = UTF-8 without BOM on every PowerShell version (5.1's Set-Content adds one).
[IO.File]::WriteAllText($settingsFile, $json, [Text.UTF8Encoding]::new($false))

# Verify: readable, no BOM, every nested key stuck.
$bytes = [IO.File]::ReadAllBytes($settingsFile)
Assert-True (-not ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)) "settings.json has a UTF-8 BOM"
$check = Get-Content $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($k in $settings.Keys) {
    $got = Get-JsonPath $check $k
    Assert-True ($got.Found -and "$($got.Value)" -eq "$($settings[$k])") "settings key '$k' did not stick (got '$($got.Value)', want '$($settings[$k])')"
}
Write-Ok "Hex settings saved" "$settingsFile - valid JSON, no BOM, $($settings.Count) keys set"

# ──────────────────────────────────────────────
# 8. Create Start Menu + Startup shortcuts
# ──────────────────────────────────────────────
Start-Step "Set up shortcuts and startup"
$shell = New-Object -ComObject WScript.Shell
$startMenu = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
$startup = "$startMenu\Startup"
Ensure-Dir "$startMenu\Lerni Typist"
Ensure-Dir $startup
$startupShortcutPath = "$startup\lerni-typist-start-server.lnk"
$legacyStartupShortcut = "$startup\TinyASR Server.lnk"
$startMenuServerShortcut = "$startMenu\Lerni Typist\TinyASR Server.lnk"

$startAtLogin = $true
if (-not (Test-Path $startupShortcutPath) -and -not (Test-Path $legacyStartupShortcut) -and (Test-Path $startMenuServerShortcut)) {
    $startAtLogin = $false
}
$defaultWord = if ($startAtLogin) { "yes" } else { "no" }
$startupChosen = $false
for ($try = 0; $try -lt 3; $try++) {
    $answer = ""
    try { $answer = Read-Host "  Start TinyASR Server automatically when Windows starts? Type Y for yes or N for no - press Enter for $defaultWord" } catch { break }
    $a = "$answer".Trim().ToLowerInvariant()
    if (-not $a) { $startupChosen = $true; break }
    if ($a -match '^(y|yes)$') { $startAtLogin = $true; $startupChosen = $true; break }
    if ($a -match '^(n|no)$') { $startAtLogin = $false; $startupChosen = $true; break }
    Write-Host "  Please answer y or n." -ForegroundColor Yellow
}
if (-not $startupChosen) { throw "No valid startup choice entered. Run setup again." }
if ($startAtLogin) {
    Write-Ok "TinyASR Server will start automatically at login" "Runs in the background - no window to keep open"
} else {
    Write-Ok "TinyASR Server will start manually" "Use the 'TinyASR Server' Start Menu shortcut"
}

$wscriptPath = Join-Path $env:SystemRoot 'System32\wscript.exe'
$vbsShortcutArgs = "//nologo `"$vbsPath`""
$shortcutDefs = @(
    [pscustomobject]@{
        Path = "$startMenu\Lerni Typist\Hex Dictation.lnk"
        Target = $hexExePath
        Arguments = 'app'  # mirrors the official installer
        WorkingDirectory = (Split-Path $hexExePath -Parent)
        Description = "Hex voice dictation with TinyASR backend"
        WindowStyle = 1
    },
    [pscustomobject]@{
        Path = $startMenuServerShortcut
        Target = $wscriptPath
        Arguments = $vbsShortcutArgs
        WorkingDirectory = "$InstallDir\tinyasr"
        Description = "Start TinyASR transcription server in the background"
        WindowStyle = 1
    }
)
if ($startAtLogin) {
    $shortcutDefs += [pscustomobject]@{
        Path = $startupShortcutPath
        Target = $wscriptPath
        Arguments = $vbsShortcutArgs
        WorkingDirectory = "$InstallDir\tinyasr"
        Description = "Lerni Typist TinyASR server (runs in background)"
        WindowStyle = 7
    }
}
foreach ($def in $shortcutDefs) {
    if (Test-Path $def.Path) {
        $oldSc = $shell.CreateShortcut($def.Path)
        if ($oldSc.TargetPath -ne $def.Target -or "$($oldSc.Arguments)" -ne $def.Arguments -or $oldSc.WorkingDirectory -ne $def.WorkingDirectory -or $oldSc.WindowStyle -ne $def.WindowStyle) {
            Write-Warn "Older shortcut found; updating: $(Split-Path $def.Path -Leaf)" "$($def.Path) -> '$($oldSc.TargetPath) $($oldSc.Arguments)' (expected '$($def.Target) $($def.Arguments)')"
        } else {
            Write-Ok "Shortcut already up to date" $def.Path
        }
    }
    $sc = $shell.CreateShortcut($def.Path)
    $sc.TargetPath = $def.Target
    $sc.Arguments = $def.Arguments
    $sc.WorkingDirectory = $def.WorkingDirectory
    $sc.Description = $def.Description
    $sc.WindowStyle = $def.WindowStyle
    $sc.Save()
}
foreach ($def in $shortcutDefs) {
    Assert-True (Test-Path $def.Path) "Shortcut missing: $($def.Path)"
    $saved = $shell.CreateShortcut($def.Path)
    Assert-True ($saved.TargetPath -eq $def.Target -and "$($saved.Arguments)" -eq $def.Arguments) "Shortcut target wrong for $($def.Path): '$($saved.TargetPath) $($saved.Arguments)'"
    Assert-True ([bool]$saved.TargetPath -and (Test-Path $saved.TargetPath)) "Shortcut target missing for $($def.Path) -> '$($saved.TargetPath)'"
    Assert-True ($saved.WindowStyle -eq $def.WindowStyle) "Shortcut window style wrong for $($def.Path)"
}

# New shortcuts are verified; now remove/replace old startup and launcher files.
if (-not $startAtLogin -and (Test-Path $startupShortcutPath)) {
    Remove-Item $startupShortcutPath -Force
    Write-Ok "Automatic startup turned off" "Startup shortcut removed"
}
if (Test-Path $legacyStartupShortcut) {
    if (Test-OldStartupShortcutOwned $legacyStartupShortcut @($InstallDir)) {
        Remove-Item $legacyStartupShortcut -Force
        Write-Ok "Old Startup shortcut removed" $legacyStartupShortcut
    } else {
        Write-Warn "Old Startup shortcut left in place (not recognized as Lerni Typist)" $legacyStartupShortcut
    }
}
if (Test-Path $legacyBatPath) {
    Copy-Item $legacyBatPath "$legacyBatPath.bak" -Force
    Remove-Item $legacyBatPath -Force
    Write-Ok "Old server launcher retired" "Backup: start-server.bat.bak"
}
if ($startAtLogin) {
    Write-Ok "Shortcuts ready" "Start Menu + automatic server start at login"
} else {
    Assert-True (-not (Test-Path $startupShortcutPath)) "Startup shortcut still present in manual mode"
    Write-Ok "Shortcuts ready" "Start Menu shortcuts (server starts manually)"
}

# ──────────────────────────────────────────────
# 9. Optional: disable Hex auto-updates (prompts unless -DisableUpdates)
# ──────────────────────────────────────────────
Start-Step "Hex auto-updates"
$existingUpdatePolicy = $null
foreach ($regKey in $script:AllowedHexPolicyKeys) {
    try {
        $val = (Get-ItemProperty -Path $regKey -Name DisableUpdates -ErrorAction Stop).DisableUpdates
        if ($val -eq 1) {
            $existingUpdatePolicy = $regKey
            break
        }
    } catch { }
}
if ($existingUpdatePolicy) {
    Write-Ok "Hex auto-updates are already disabled" "$existingUpdatePolicy\DisableUpdates = 1"
} else {
    $doDisable = $DisableUpdates.IsPresent
    if (-not $doDisable) {
        try {
            $answer = Read-Host "  Disable Hex auto-updates? Type Y for yes or N for no - press Enter for no"
            $doDisable = $answer.Trim() -match '^(y|yes)$'
        } catch {
            # Non-interactive host (e.g. automation): keep default of not touching the registry.
            $doDisable = $false
        }
    }
    if (-not $doDisable) {
        Write-Ok "Hex auto-updates left enabled" "Re-run with -DisableUpdates to turn them off"
    } else {
        $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
            [Security.Principal.WindowsBuiltInRole]::Administrator)
        $key = if ($isAdmin) { $script:AllowedHexPolicyKeys[0] } else { $script:AllowedHexPolicyKeys[1] }
        if (-not $isAdmin) {
            Write-Warn "Not running as Administrator; auto-updates may stay enabled" "HKCU\SOFTWARE\Policies is usually protected; an administrator can disable updates for this PC under HKLM."
        }
        try {
            if (-not (Test-Path -Path $key)) { New-Item -Path $key -Force -ErrorAction Stop | Out-Null }
            New-ItemProperty -Path $key -Name DisableUpdates -Value 1 -PropertyType DWord -Force -ErrorAction Stop | Out-Null
            $val = (Get-ItemProperty -Path $key -Name DisableUpdates -ErrorAction Stop).DisableUpdates
            Assert-True ($val -eq 1) "DisableUpdates value not found in $key after write"
            [IO.File]::WriteAllText("$InstallDir\lerni-typist-policy.txt", $key, [Text.UTF8Encoding]::new($false))
            Write-Ok "Hex auto-updates disabled" $key
        } catch {
            $note = if ($useExistingHex -and $foundHex -and $foundHex.Source -eq 'installed') {
                "Installed Hex can still update itself; an administrator can disable updates for this PC."
            } else {
                "Portable hex.exe has no install receipt to auto-update from; skipping is fine."
            }
            Write-Warn "Could not disable auto-updates" "$key - $($_.Exception.Message). $note"
        }
    }
}

# ──────────────────────────────────────────────
# 10. Final verification
# ──────────────────────────────────────────────
Start-Step "Final check"
$expectedFiles = @(
    $hexExePath,
    $hexCliPath,
    $tinyasrServerPath,
    $modelPackPath,
    $vadPath,
    $batPath,
    $vbsPath,
    $settingsFile
)
foreach ($f in $expectedFiles) {
    Assert-True ((Test-Path $f) -and (Get-Item $f).Length -gt 0) "Missing or empty: $f"
}
# Re-check checksums for files downloaded by this run; kept current/older copies were checked in their step.
if (-not $useExistingHex) {
    Assert-True ((Get-ExistingFileState -Path $hexExePath -ExpectedSha256 $hexExeSha).State -eq 'Current') "Hex exe failed final checksum check"
    Assert-True ((Get-ExistingFileState -Path $hexCliPath -ExpectedSha256 $hexCliSha).State -eq 'Current') "Hex cli failed final checksum check"
}
if (-not $serverKept -and $serverSha) {
    Assert-True ((Get-ExistingFileState -Path $tinyasrServerPath -ExpectedSha256 $serverSha).State -eq 'Current') "TinyASR server failed final checksum check"
}
if (-not $vadKept -and $vadSha) {
    Assert-True ((Get-ExistingFileState -Path $vadPath -ExpectedGitSha1 $vadSha).State -eq 'Current') "Silero VAD failed final checksum check"
}
if (-not $modelKept -and $modelSha) {
    Assert-True ((Get-ExistingFileState -Path $modelPackPath -ExpectedGitSha1 $modelSha).State -eq 'Current') "Model pack failed final checksum check"
}
Write-Ok "Install files present and verified" "$($expectedFiles.Count) required files; checksums verified where available"

$finalHexRaw = & $hexCliPath --version 2>$null
Assert-True ($LASTEXITCODE -eq 0) "Hex CLI failed to start at final check (exit $LASTEXITCODE)"
$finalHexVer = ($finalHexRaw -split '\s+' | Select-Object -Last 1)
$wantHexVer = if ($useExistingHex) { $foundHex.Version } else { $ver }
Assert-True ($finalHexVer -eq $wantHexVer) "Hex reports '$finalHexVer', expected '$wantHexVer'"
Write-Ok "Hex launches correctly" "Version $finalHexVer"
$finalSettings = Get-Content $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($k in $script:HexLerniSettings.Keys) {
    $want = $script:HexLerniSettings[$k]
    $got = Get-JsonPath $finalSettings $k
    Assert-True ($got.Found -and $got.Value -eq $want) "Hex settings do not route dictation to TinyASR ($k = '$($got.Value)')"
}
Write-Ok "Hex is connected to TinyASR" "http://127.0.0.1:8092/v1 | model tinyasr | language $langCode"
$finalBat = Get-Content $batPath -Raw
Assert-True (
    $finalBat -match 'PORT=8092' -and
    $finalBat -match "TINYASR_ASR_FILE=$([regex]::Escape($langPack))" -and
    $finalBat -match "TINYASR_LANG=$langCode"
) "TinyASR launcher does not match selected language/pack"
$finalVbs = Get-Content $vbsPath -Raw
Assert-True (
    $finalVbs -match 'tinyasr-server\.exe' -and
    $finalVbs -match '0, False' -and
    $finalVbs -match 'health' -and
    $finalVbs -match "TINYASR_ASR_FILE.*$([regex]::Escape($langPack))" -and
    $finalVbs -match "TINYASR_LANG.*$langCode"
) "background launcher content wrong"
Write-Ok "TinyASR launcher is ready" "$langPack / $langCode on port 8092 - runs in background"
foreach ($def in $shortcutDefs) {
    Assert-True (Test-Path $def.Path) "Shortcut missing at final check: $($def.Path)"
    $saved = $shell.CreateShortcut($def.Path)
    Assert-True ($saved.TargetPath -eq $def.Target -and "$($saved.Arguments)" -eq $def.Arguments) "Shortcut target wrong at final check: $($def.Path)"
    Assert-True (Test-Path $saved.TargetPath) "Shortcut target missing at final check: $($def.Path)"
}
if ($startAtLogin) {
    Write-Ok "Shortcuts verified" "Start Menu + automatic server start at login"
} else {
    Write-Ok "Shortcuts verified" "Start Menu (server starts manually)"
}
if ($startAtLogin -or $serverWasRunning) {
    Start-TinyAsrBackground -VbsPath $vbsPath -Quiet
    $script:ServerRestarted = $true
    $healthy = $false
    for ($i = 0; $i -lt 30; $i++) {
        if (Test-TinyAsrHealthy) { $healthy = $true; break }
        Start-Sleep -Milliseconds 500
    }
    if ($healthy) {
        Write-Ok "TinyASR Server is running in the background" "http://127.0.0.1:8092/health"
    } else {
        Write-Warn "TinyASR Server did not answer on port 8092 yet" "Run 'TinyASR Server' from the Start Menu or check lerni-typist-server.log"
        throw "TinyASR Server did not start. Dictation will not work until it is running; start 'TinyASR Server' from the Start Menu or check lerni-typist-server.log."
    }
}
if ($script:WarnCount -gt 0) {
    Write-Host "  $($script:WarnCount) warning(s) above - review before relying on this install." -ForegroundColor Yellow
}

$inner = 58
$boxTitle = "LERNI TYPIST $($script:AppVersion)  -  setup complete"
Write-Host ""
Write-Host ("  +" + ("-" * $inner) + "+") -ForegroundColor Green
Write-Host ("  |" + (" " + $boxTitle).PadRight($inner) + "|") -ForegroundColor Green
Write-Host ("  +" + ("-" * $inner) + "+") -ForegroundColor Green
Write-Host ""
Write-Host "  How to use" -ForegroundColor Yellow
if ($startAtLogin) {
    Write-Host "    1. TinyASR Server starts automatically in the background at login" -ForegroundColor Gray
    Write-Host "       (run 'TinyASR Server' from the Start Menu to start it now)" -ForegroundColor DarkGray
} else {
    Write-Host "    1. Run 'TinyASR Server' from the Start Menu before dictating" -ForegroundColor Gray
    Write-Host "       (it runs in the background - no window to keep open)" -ForegroundColor DarkGray
}
Write-Host "    2. Run 'Hex Dictation' from the Start Menu" -ForegroundColor Gray
Write-Host "    3. Hold left Alt, speak, release -> text pastes at your cursor" -ForegroundColor Gray
Write-Host ""
Write-Host "  Install folder  $InstallDir" -ForegroundColor DarkGray
Write-Host "  Hex settings    $settingsFile" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  To update later: quit Hex, then run setup again. Your settings are kept." -ForegroundColor DarkGray
    if (Wait-ReturnOrExit) { continue }
    exit 0
}