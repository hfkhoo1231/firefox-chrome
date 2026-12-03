$ErrorActionPreference = "Stop"

$repoRaw = "https://raw.githubusercontent.com/hfkhoo1231/firefox-chrome/main"
$fxDir   = Join-Path $env:APPDATA "Mozilla\Firefox"
$iniPath = Join-Path $fxDir "profiles.ini"

if (-not (Test-Path $iniPath)) {
    throw "Firefox profiles.ini not found at $iniPath"
}

$ini = Get-Content $iniPath -Raw
$profileRel = $null

# Prefer [Install*] Default= (active Firefox default profile), then *.default-release, then first Path=
if ($ini -match '(?ms)\[Install[^\]]*\].*?^Default=([^\r\n]+)') {
    $profileRel = $Matches[1].Trim()
} elseif ($ini -match '(?m)^Path=([^\r\n]*default-release[^\r\n]*)') {
    $profileRel = $Matches[1].Trim()
} elseif ($ini -match '(?m)^Path=([^\r\n]+)') {
    $profileRel = $Matches[1].Trim()
}

if (-not $profileRel) {
    throw "Could not detect a Firefox profile in $iniPath"
}

$profileDir = if ([System.IO.Path]::IsPathRooted($profileRel)) {
    $profileRel
} else {
    Join-Path $fxDir ($profileRel -replace '/', '\')
}

$chromeDir = Join-Path $profileDir "chrome"
New-Item -ItemType Directory -Path $chromeDir -Force | Out-Null

$cssFiles = @("argon.css", "argon-content.css", "userChrome.css", "userContent.css")
$localMode = $PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot "argon.css"))

foreach ($f in $cssFiles) {
    $dest = Join-Path $chromeDir $f
    if ($localMode) {
        Copy-Item (Join-Path $PSScriptRoot $f) $dest -Force
    } else {
        Invoke-WebRequest -Uri "$repoRaw/$f" -OutFile $dest
    }
}

$userJsDest = Join-Path $profileDir "user.js"
if ($localMode -and (Test-Path (Join-Path $PSScriptRoot "user.js"))) {
    Copy-Item (Join-Path $PSScriptRoot "user.js") $userJsDest -Force
} else {
    Invoke-WebRequest -Uri "$repoRaw/user.js" -OutFile $userJsDest
}

Write-Host "Installed Firefox chrome config to: $profileDir" -ForegroundColor Green
Write-Host "Fully restart Firefox (close all windows, then reopen) to apply."
