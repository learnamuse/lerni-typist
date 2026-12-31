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
    'Download-File', 'Clear-HexLerniSettings', 'Get-SavedFileChecksum',
    'Test-SavedFileCurrent', 'Save-FileChecksum', 'Get-ShortcutTargetPath',
    'Test-OldStartupShortcutOwned', 'Get-OfficialHexShortcutPaths',
    'Test-OfficialHexShortcutOwned', 'Test-OfficialHexUninstallEntry',
    'Get-OfficialHexInfo', 'Remove-EmptyRegistryKeyIfUnused',
    'Remove-OfficialHexInstall', 'Write-Ok', 'Write-Warn', 'Write-Detail'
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
$script:readHostCalls = 0
function Read-Host {
    param([string]$Prompt)
    $script:readHostCalls++
    return $script:testAnswer
}

$tempRoot = Join-Path ([IO.Path]::GetTempPath()) ('lerni-tests-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempRoot | Out-Null
$oldAppData = $env:APPDATA
$testRegBase = "HKCU:\Software\LerniTypistTest_$([guid]::NewGuid().ToString('N'))"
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
    $cleaned = Clear-HexLerniSettings 6>$null
    Assert-True $cleaned 'cleanup did not report success'
    $after = Get-Content -LiteralPath $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
    Assert-True ($after.theme -eq 'dark') 'cleanup lost user setting'
    Assert-True (-not $after.PSObject.Properties['labs.remote_dictation']) 'cleanup left flat Lerni key'
    Assert-True ($null -eq $after.remote_transcription) 'cleanup left nested Lerni keys'
    Assert-True ((Get-Content -LiteralPath $backupFile -Raw) -match 'stale-backup') 'cleanup changed backup'

    # 3. Uninstall cleanup falls back to backup only when current settings are unreadable.
    '{broken' | Set-Content -LiteralPath $settingsFile -Encoding UTF8
    '{"user_key":"from-backup","remote_transcription":{"backend":"custom"}}' | Set-Content -LiteralPath $backupFile -Encoding UTF8
    $cleaned = Clear-HexLerniSettings 6>$null
    Assert-True $cleaned 'backup fallback did not report success'
    $after = Get-Content -LiteralPath $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
    Assert-True ($after.user_key -eq 'from-backup') 'unreadable fallback did not restore user settings'
    Assert-True ($null -eq $after.remote_transcription) 'unreadable fallback kept Lerni keys'
    Assert-True (Test-Path -LiteralPath $backupFile) 'unreadable fallback removed backup'

    # 4. Unreadable current settings with no valid backup must report failure.
    '{broken' | Set-Content -LiteralPath $settingsFile -Encoding UTF8
    Remove-Item -LiteralPath $backupFile -Force
    $cleaned = Clear-HexLerniSettings 6>$null
    Assert-True (-not $cleaned) 'unreadable settings cleanup did not report failure'

    # 5. Official Hex detection: settings-only folder is not an app install; versions folder is.
    Remove-Item -LiteralPath $settingsFile -Force -ErrorAction SilentlyContinue
    Assert-True ($null -eq (Get-OfficialHexInfo)) 'settings-only folder classified as official Hex'
    New-Item -ItemType Directory -Path (Join-Path $hexDir 'versions') -Force | Out-Null
    $official = Get-OfficialHexInfo
    Assert-True ($official -and $official.Root -eq $hexDir) 'official Hex install not detected'

    # 6. Saved checksum sidecar verifies existing files when GitHub metadata is unavailable.
    $metaData = Join-Path $tempRoot 'meta.bin'
    [IO.File]::WriteAllText($metaData, 'META')
    $metaFile = Join-Path $tempRoot 'meta.json'
    Save-FileChecksum -MetadataPath $metaFile -Name 'model.tzf.gz' -Path $metaData
    Assert-True ((Get-SavedFileChecksum -MetadataPath $metaFile -Name 'model.tzf.gz').sha256.Length -eq 64) 'saved checksum hash missing'
    Assert-True (Test-SavedFileCurrent -MetadataPath $metaFile -Name 'model.tzf.gz' -Path $metaData) 'saved checksum did not verify file'
    [IO.File]::WriteAllText($metaData, 'CHANGED')
    Assert-True (-not (Test-SavedFileCurrent -MetadataPath $metaFile -Name 'model.tzf.gz' -Path $metaData)) 'saved checksum accepted changed file'

    # 7. Official ownership checks reject foreign Hex/TinyASR shortcuts and uninstall entries.
    $startMenuTemp = Join-Path $tempRoot 'Microsoft\Windows\Start Menu\Programs'
    New-Item -ItemType Directory -Path $startMenuTemp -Force | Out-Null
    $officialExe = Join-Path $hexDir 'versions\0.0.0-dev-1\hex.exe'
    New-Item -ItemType Directory -Path (Split-Path $officialExe -Parent) -Force | Out-Null
    [IO.File]::WriteAllText($officialExe, 'x')
    $sh = New-Object -ComObject WScript.Shell
    $officialLnk = Join-Path $startMenuTemp 'Hex.lnk'
    $sc = $sh.CreateShortcut($officialLnk)
    $sc.TargetPath = $officialExe
    $sc.Save()
    Assert-True (Test-OfficialHexShortcutOwned -Path $officialLnk -Root $hexDir) 'official Hex shortcut rejected'
    $foreignLnk = Join-Path $startMenuTemp 'Hex Editor.lnk'
    $sc = $sh.CreateShortcut($foreignLnk)
    $sc.TargetPath = 'C:\Program Files\Hex Editor\hex.exe'
    $sc.Description = 'Hex Editor'
    $sc.Save()
    Assert-True (-not (Test-OfficialHexShortcutOwned -Path $foreignLnk -Root $hexDir)) 'foreign Hex Editor shortcut accepted'
    $official = Get-OfficialHexInfo
    Assert-True ($official -and $official.Shortcuts -contains $officialLnk) 'official Hex shortcut not detected'
    $foreignProps = [pscustomobject]@{ DisplayName = 'Hex Editor'; UninstallString = 'C:\Program Files\Hex Editor\uninst.exe'; InstallLocation = 'C:\Program Files\Hex Editor'; DisplayIcon = '' }
    Assert-True (-not (Test-OfficialHexUninstallEntry -Properties $foreignProps -KeyName 'HexEditor' -Root $hexDir)) 'foreign uninstall entry matched'
    $officialProps = [pscustomobject]@{ DisplayName = 'Hex'; UninstallString = 'C:\uninst.exe'; InstallLocation = ''; DisplayIcon = '' }
    Assert-True (Test-OfficialHexUninstallEntry -Properties $officialProps -KeyName 'Hex' -Root $hexDir) 'official uninstall entry not matched'
    $pathProps = [pscustomobject]@{ DisplayName = 'Something'; UninstallString = "`"$hexDir\uninst.exe`""; InstallLocation = ''; DisplayIcon = '' }
    Assert-True (Test-OfficialHexUninstallEntry -Properties $pathProps -KeyName 'Other' -Root $hexDir) 'uninstall entry pointing at Hex root not matched'

    $foreignStartupLnk = Join-Path $tempRoot 'TinyASR Server.lnk'
    $sc = $sh.CreateShortcut($foreignStartupLnk)
    $sc.TargetPath = 'C:\Other\app.exe'
    $sc.Description = 'TinyASR helper'
    $sc.Save()
    Assert-True (-not (Test-OldStartupShortcutOwned -Path $foreignStartupLnk -Roots @($hexDir))) 'foreign TinyASR startup shortcut accepted'
    $ownedStartupLnk = Join-Path $tempRoot 'OwnTinyASR.lnk'
    $sc = $sh.CreateShortcut($ownedStartupLnk)
    $sc.TargetPath = Join-Path $hexDir 'tinyasr\start-server.bat'
    $sc.Save()
    Assert-True (Test-OldStartupShortcutOwned -Path $ownedStartupLnk -Roots @($hexDir)) 'owned TinyASR startup shortcut rejected'
    $vbsTemp = Join-Path $hexDir 'tinyasr\lerni-typist-start-server.vbs'
    New-Item -ItemType Directory -Path (Split-Path $vbsTemp -Parent) -Force | Out-Null
    [IO.File]::WriteAllText($vbsTemp, '')
    $wscriptLnk = Join-Path $tempRoot 'wscript.lnk'
    $sc = $sh.CreateShortcut($wscriptLnk)
    $sc.TargetPath = Join-Path $env:SystemRoot 'System32\wscript.exe'
    $sc.Arguments = "//nologo `"$vbsTemp`""
    $sc.Save()
    Assert-True ((Get-ShortcutTargetPath $wscriptLnk) -eq $vbsTemp) 'wscript shortcut argument not resolved'

    # 8. Isolated official cleanup removes only matching files/registry entries.
    $testPolicyKey = "$testRegBase\Policy\Hex"
    $testUninstallRoot = "$testRegBase\Uninstall"
    $testRunKey = "$testRegBase\Run"
    New-Item -Path $testPolicyKey -Force | Out-Null
    New-ItemProperty -Path $testPolicyKey -Name DisableUpdates -Value 1 -PropertyType DWord -Force | Out-Null
    New-Item -Path "$testUninstallRoot\Hex" -Force | Out-Null
    New-ItemProperty -Path "$testUninstallRoot\Hex" -Name DisplayName -Value 'Hex' -Force | Out-Null
    New-Item -Path "$testUninstallRoot\HexEditor" -Force | Out-Null
    New-ItemProperty -Path "$testUninstallRoot\HexEditor" -Name DisplayName -Value 'Hex Editor' -Force | Out-Null
    New-ItemProperty -Path "$testUninstallRoot\HexEditor" -Name UninstallString -Value 'C:\Program Files\Hex Editor\uninst.exe' -Force | Out-Null
    New-Item -Path $testRunKey -Force | Out-Null
    New-ItemProperty -Path $testRunKey -Name HexAuto -Value "`"$officialExe`" --auto" -Force | Out-Null
    New-ItemProperty -Path $testRunKey -Name OtherApp -Value 'C:\Other\app.exe' -Force | Out-Null
    $failures = @(Remove-OfficialHexInstall -Root $hexDir -PolicyKeys @($testPolicyKey) -UninstallRoots @($testUninstallRoot) -RunKeys @($testRunKey) 6>$null)
    Assert-True ($failures.Count -eq 0) "official cleanup reported failures: $($failures -join ', ')"
    Assert-True (-not (Test-Path -LiteralPath $hexDir)) 'official Hex folder not removed'
    Assert-True (-not (Test-Path -LiteralPath $officialLnk)) 'official Hex shortcut not removed'
    Assert-True (Test-Path -LiteralPath $foreignLnk) 'foreign Hex Editor shortcut removed'
    Assert-True (-not (Test-Path -LiteralPath $testPolicyKey)) 'test policy key not removed'
    Assert-True (-not (Test-Path -LiteralPath "$testUninstallRoot\Hex")) 'official uninstall entry not removed'
    Assert-True (Test-Path -LiteralPath "$testUninstallRoot\HexEditor") 'foreign uninstall entry removed'
    Assert-True (-not (Get-ItemProperty -Path $testRunKey -Name HexAuto -ErrorAction SilentlyContinue)) 'Hex startup value not removed'
    Assert-True ([bool](Get-ItemProperty -Path $testRunKey -Name OtherApp -ErrorAction SilentlyContinue)) 'other startup value removed'

    # 9. Download cancel, confirm, checksum integrity, and -Confirmed bypass.
    $env:APPDATA = $oldAppData
    $srcFile = Join-Path $tempRoot 'src.bin'
    [IO.File]::WriteAllText($srcFile, 'GOODDATA')
    $url = ([Uri]$srcFile).AbsoluteUri
    $sha = (Get-FileHash -LiteralPath $srcFile -Algorithm SHA256).Hash.ToLower()
    $outFile = Join-Path $tempRoot 'out.bin'

    $script:testAnswer = 'n'
    $script:readHostCalls = 0
    $cancelled = $false
    try { Download-File -Url $url -OutPath $outFile -ExpectedSha256 $sha -SkipExistingCheck -ExpectedSize 8 6>$null } catch { $cancelled = $true }
    Assert-True ($cancelled -and -not (Test-Path -LiteralPath $outFile)) 'cancel did not stop download'
    Assert-True ($script:readHostCalls -eq 1) 'cancel did not ask for confirmation'

    $script:testAnswer = 'y'
    $script:readHostCalls = 0
    Download-File -Url $url -OutPath $outFile -ExpectedSha256 $sha -SkipExistingCheck -ExpectedSize 8 6>$null
    Assert-True ((Get-Content -LiteralPath $outFile -Raw) -eq 'GOODDATA') 'confirmed download content wrong'
    Assert-True ($script:readHostCalls -eq 1) 'confirm did not ask once'

    Remove-Item -LiteralPath $outFile -Force
    $script:testAnswer = 'n'
    $script:readHostCalls = 0
    Download-File -Url $url -OutPath $outFile -ExpectedSha256 $sha -SkipExistingCheck -ExpectedSize 8 -Confirmed 6>$null
    Assert-True ((Get-Content -LiteralPath $outFile -Raw) -eq 'GOODDATA') 'Confirmed download failed'
    Assert-True ($script:readHostCalls -eq 0) '-Confirmed still prompted'

    $badSha = ('0' * 64)
    $mismatch = $false
    try { Download-File -Url $url -OutPath $outFile -ExpectedSha256 $badSha -SkipExistingCheck -ExpectedSize 8 -Confirmed 6>$null } catch { $mismatch = $true }
    Assert-True $mismatch 'checksum mismatch did not throw'
    Assert-True ((Get-Content -LiteralPath $outFile -Raw) -eq 'GOODDATA') 'checksum mismatch damaged existing file'
    Assert-True (-not (Test-Path "$outFile.partial")) 'checksum mismatch left partial file'

    Write-Host 'ALL TESTS PASSED'
} finally {
    $env:APPDATA = $oldAppData
    if (Test-Path -LiteralPath $testRegBase) { Remove-Item -LiteralPath $testRegBase -Recurse -Force -ErrorAction SilentlyContinue }
    Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
}