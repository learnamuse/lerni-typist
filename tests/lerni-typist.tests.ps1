param(
    [string]$ScriptPath = (Join-Path $PSScriptRoot '..\lib\lerni-typist.ps1')
)

$ErrorActionPreference = 'Stop'

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw "FAIL: $Message" }
}

$source = Get-Content -LiteralPath $ScriptPath -Raw -Encoding UTF8
$tokens = $null
$parseErrors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseInput($source, [ref]$tokens, [ref]$parseErrors)
if ($parseErrors.Count -gt 0) { throw "Script has parse errors: $($parseErrors[0].Message)" }

$needed = @(
    'Get-JsonPath', 'Set-JsonPath', 'Remove-JsonPath', 'Get-GitBlobSha',
    'Show-DownloadProgress', 'Clear-DownloadProgress', 'Get-ExistingFileState',
    'Download-File', 'Clear-HexLerniSettings', 'Get-OfficialHexInfo',
    'Write-Ok', 'Write-Warn', 'Write-Detail'
)
$definitions = $ast.FindAll({
    param($node)
    $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $needed -contains $node.Name
}, $true) | ForEach-Object { $_.Extent.Text }
. ([scriptblock]::Create(($definitions -join "`n`n")))

$settingsAssign = $ast.Find({
    param($node)
    $node -is [System.Management.Automation.Language.AssignmentStatementAst] -and
    $node.Left.Extent.Text -eq '$script:HexLerniSettings'
}, $true)
if (-not $settingsAssign) { throw 'FAIL: HexLerniSettings table not found' }
Invoke-Expression $settingsAssign.Extent.Text

$script:testAnswer = 'n'
function Read-Host {
    param([string]$Prompt)
    return $script:testAnswer
}

$tempRoot = Join-Path ([IO.Path]::GetTempPath()) ('lerni-tests-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempRoot | Out-Null
$oldAppData = $env:APPDATA
try {
    # 1. Settings merge: add Lerni keys, keep existing user settings.
    $merged = [pscustomobject]@{
        theme = 'dark'
        transcription = [pscustomobject]@{ language = 'de' }
    }
    foreach ($k in $script:HexLerniSettings.Keys) {
        Set-JsonPath $merged $k $script:HexLerniSettings[$k]
    }
    Assert-True ($merged.theme -eq 'dark') 'merge changed user setting'
    Assert-True ($merged.transcription.language -eq 'de') 'merge changed unrelated nested setting'
    foreach ($k in $script:HexLerniSettings.Keys) {
        $got = Get-JsonPath $merged $k
        Assert-True ($got.Found -and $got.Value -eq $script:HexLerniSettings[$k]) "merge missing $k"
    }

    # 2. Uninstall cleanup: current settings win over stale backup; Lerni keys removed.
    $env:APPDATA = $tempRoot
    $hexDir = Join-Path $tempRoot 'hex'
    New-Item -ItemType Directory -Path $hexDir -Force | Out-Null
    $settingsFile = Join-Path $hexDir 'settings.json'
    $backupFile = "$settingsFile.bak"
    '{"old":"stale-backup"}' | Set-Content -LiteralPath $backupFile -Encoding UTF8
    ($merged | ConvertTo-Json -Depth 20 -Compress) | Set-Content -LiteralPath $settingsFile -Encoding UTF8
    Clear-HexLerniSettings 6>$null
    $after = Get-Content -LiteralPath $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
    Assert-True ($after.theme -eq 'dark') 'cleanup lost user setting'
    Assert-True (-not $after.PSObject.Properties['labs.remote_dictation']) 'cleanup left flat Lerni key'
    Assert-True ($null -eq $after.remote_transcription) 'cleanup left nested Lerni keys'
    Assert-True ((Get-Content -LiteralPath $backupFile -Raw) -match 'stale-backup') 'cleanup changed backup'

    # 3. Uninstall cleanup falls back to backup only when current settings are unreadable.
    '{broken' | Set-Content -LiteralPath $settingsFile -Encoding UTF8
    '{"user_key":"from-backup","remote_transcription":{"backend":"custom"}}' | Set-Content -LiteralPath $backupFile -Encoding UTF8
    Clear-HexLerniSettings 6>$null
    $after = Get-Content -LiteralPath $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
    Assert-True ($after.user_key -eq 'from-backup') 'unreadable fallback did not restore user settings'
    Assert-True ($null -eq $after.remote_transcription) 'unreadable fallback kept Lerni keys'
    Assert-True (Test-Path -LiteralPath $backupFile) 'unreadable fallback removed backup'

    # 4. Official Hex detection: settings-only folder is not an app install; versions folder is.
    Remove-Item -LiteralPath $settingsFile, $backupFile -Force -ErrorAction SilentlyContinue
    Assert-True ($null -eq (Get-OfficialHexInfo)) 'settings-only folder classified as official Hex'
    New-Item -ItemType Directory -Path (Join-Path $hexDir 'versions') -Force | Out-Null
    $official = Get-OfficialHexInfo
    Assert-True ($official -and $official.Root -eq $hexDir) 'official Hex install not detected'

    # 5. Download cancel, confirm, checksum integrity, and -Confirmed bypass.
    $env:APPDATA = $oldAppData
    $srcFile = Join-Path $tempRoot 'src.bin'
    [IO.File]::WriteAllText($srcFile, 'GOODDATA')
    $url = ([Uri]$srcFile).AbsoluteUri
    $sha = (Get-FileHash -LiteralPath $srcFile -Algorithm SHA256).Hash.ToLower()
    $outFile = Join-Path $tempRoot 'out.bin'

    $script:testAnswer = 'n'
    $cancelled = $false
    try { Download-File -Url $url -OutPath $outFile -ExpectedSha256 $sha -SkipExistingCheck -ExpectedSize 8 6>$null } catch { $cancelled = $true }
    Assert-True ($cancelled -and -not (Test-Path -LiteralPath $outFile)) 'cancel did not stop download'

    $script:testAnswer = 'y'
    Download-File -Url $url -OutPath $outFile -ExpectedSha256 $sha -SkipExistingCheck -ExpectedSize 8 6>$null
    Assert-True ((Get-Content -LiteralPath $outFile -Raw) -eq 'GOODDATA') 'confirmed download content wrong'

    Remove-Item -LiteralPath $outFile -Force
    $script:testAnswer = 'unexpected'
    Download-File -Url $url -OutPath $outFile -ExpectedSha256 $sha -SkipExistingCheck -ExpectedSize 8 -Confirmed 6>$null
    Assert-True ((Get-Content -LiteralPath $outFile -Raw) -eq 'GOODDATA') 'Confirmed download failed'

    $badSha = ('0' * 64)
    $mismatch = $false
    try { Download-File -Url $url -OutPath $outFile -ExpectedSha256 $badSha -SkipExistingCheck -ExpectedSize 8 -Confirmed 6>$null } catch { $mismatch = $true }
    Assert-True $mismatch 'checksum mismatch did not throw'
    Assert-True ((Get-Content -LiteralPath $outFile -Raw) -eq 'GOODDATA') 'checksum mismatch damaged existing file'
    Assert-True (-not (Test-Path "$outFile.partial")) 'checksum mismatch left partial file'

    Write-Host 'ALL TESTS PASSED'
} finally {
    $env:APPDATA = $oldAppData
    Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
}