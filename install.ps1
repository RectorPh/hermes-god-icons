# Greek-god icons for Hermes on Windows:
#   1. the Aether theme (github.com/melinenguyen/hermes-aether-meline-customized),
#   2. the "agent-avatar" plugin: pick Aether's sidebar avatar from 70 bundled icons,
#   3. a "Hermes" shortcut on the Desktop with the icon you choose.
# Safe to re-run: replaced files go to <HERMES_HOME>\backups\ first.
#
#   irm https://raw.githubusercontent.com/RectorPh/hermes-god-icons/main/install.ps1 | iex
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/RectorPh/hermes-god-icons/main/install.ps1))) -Icon zeus-storm
#
# Options: -Icon <name>  -List  -NoAether  -NoShortcut  -Uninstall
param(
  [string]$Icon = 'apollo-sun-mono',
  [switch]$List,
  [switch]$NoAether,
  [switch]$NoShortcut,
  [switch]$Uninstall
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'  # the progress bar makes Invoke-WebRequest very slow on Windows PowerShell 5.1
function J { [IO.Path]::Combine([string[]]$args) }

$RepoRaw = 'https://raw.githubusercontent.com/RectorPh/hermes-god-icons/main'
$AetherZip = 'https://github.com/melinenguyen/hermes-aether-meline-customized/archive/refs/heads/main.zip'
$OnWindows = [Environment]::OSVersion.Platform -eq 'Win32NT'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

# Local clone (script run from its folder) or download from GitHub (irm | iex).
$Local = $null
if ($PSScriptRoot -and (Test-Path -LiteralPath (J $PSScriptRoot 'desktop-plugins' 'agent-avatar' 'plugin.js'))) { $Local = $PSScriptRoot }
$Tmp = J ([IO.Path]::GetTempPath()) ('hermes-god-icons-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $Tmp | Out-Null

function Get-RepoFile([string]$Rel) {
  if ($Local) { return [IO.Path]::Combine([string[]](@($Local) + ($Rel -split '/'))) }
  $out = J $Tmp (($Rel -split '/')[-1])
  Invoke-WebRequest -UseBasicParsing -Uri "$RepoRaw/$Rel" -OutFile $out
  return $out
}

if ($List) {
  $names = if ($Local) { Get-ChildItem -LiteralPath (J $Local 'ico') -Filter *.ico | ForEach-Object { $_.BaseName } }
           else { (Invoke-WebRequest -UseBasicParsing -Uri "$RepoRaw/icons.txt").Content -split "`n" | Where-Object { $_.Trim() } }
  $names | ForEach-Object { $_.Trim() }
  return
}

if ($env:HERMES_HOME) { $HH = $env:HERMES_HOME }
elseif ($env:LOCALAPPDATA) { $HH = J $env:LOCALAPPDATA 'hermes' }
else { $HH = J $HOME '.hermes' }
if (-not (Test-Path -LiteralPath $HH -PathType Container)) {
  Write-Error "Hermes home not found: $HH (install Hermes first, or set HERMES_HOME)."
  return
}
$Plugins = J $HH 'desktop-plugins'
$IconDir = J $HH 'app-icon'
$Backup = J $HH 'backups' ('hermes-god-icons-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
$Desktop = if ($OnWindows) { [Environment]::GetFolderPath('Desktop') } else { $null }
$LinkPath = if ($Desktop) { J $Desktop 'Hermes.lnk' } else { $null }

function Backup-Item([string]$Path, [string]$Name) {
  if (-not (Test-Path -LiteralPath $Path)) { return }
  $dst = J $Backup $Name
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
  Copy-Item -LiteralPath $Path -Destination $dst -Recurse -Force
  Write-Output "backup  $Name -> $Backup"
}

if ($Uninstall) {
  foreach ($p in @('agent-avatar', 'athena-theme')) {
    $d = J $Plugins $p
    if (Test-Path -LiteralPath $d) { Backup-Item $d (J 'desktop-plugins' $p); Remove-Item -LiteralPath $d -Recurse -Force; Write-Output "removed plugin $p" }
  }
  if ($LinkPath -and (Test-Path -LiteralPath $LinkPath)) {
    $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($LinkPath)
    if ($lnk.IconLocation -like "$IconDir*") { Remove-Item -LiteralPath $LinkPath -Force; Write-Output 'removed Desktop shortcut Hermes' }
  }
  if (Test-Path -LiteralPath $IconDir) { Remove-Item -LiteralPath $IconDir -Recurse -Force; Write-Output "removed $IconDir" }
  Write-Output 'Done. Quit Hermes fully and reopen it, then pick another theme in Settings -> Appearance.'
  return
}

New-Item -ItemType Directory -Force -Path $Plugins | Out-Null

# 1. Aether theme: same files as its install.sh copies (rename-app.sh is macOS-only and left out).
if (-not $NoAether) {
  Write-Output 'Downloading the Aether theme ...'
  $zip = J $Tmp 'aether.zip'
  Invoke-WebRequest -UseBasicParsing -Uri $AetherZip -OutFile $zip
  Expand-Archive -LiteralPath $zip -DestinationPath $Tmp -Force
  $src = J $Tmp 'hermes-aether-meline-customized-main'
  $dst = J $Plugins 'athena-theme'
  Backup-Item $dst (J 'desktop-plugins' 'athena-theme')
  if (Test-Path -LiteralPath $dst) { Remove-Item -LiteralPath $dst -Recurse -Force }
  New-Item -ItemType Directory -Force -Path $dst | Out-Null
  foreach ($x in @('plugin.js', 'src', 'docs')) { Copy-Item -LiteralPath (J $src $x) -Destination $dst -Recurse -Force }
  if ((Get-FileHash (J $src 'plugin.js')).Hash -ne (Get-FileHash (J $dst 'plugin.js')).Hash) { throw 'Aether plugin.js copy does not match the download.' }
  Write-Output 'plugin  athena-theme (Aether)'
}

# 2. Avatar picker plugin.
$dst = J $Plugins 'agent-avatar'
$pluginJs = Get-RepoFile 'desktop-plugins/agent-avatar/plugin.js'
Backup-Item $dst (J 'desktop-plugins' 'agent-avatar')
New-Item -ItemType Directory -Force -Path $dst | Out-Null
Copy-Item -LiteralPath $pluginJs -Destination (J $dst 'plugin.js') -Force
Write-Output 'plugin  agent-avatar'

# 3. Desktop shortcut with the chosen icon. Hermes for Windows is an MSIX app: its taskbar and Start icons
#    live inside the signed package, so only a shortcut can carry a custom icon.
if (-not $NoShortcut) {
  if (-not $OnWindows) {
    Write-Output 'shortcut skipped (not Windows)'
  } else {
    $ico = $null
    try { $ico = Get-RepoFile "ico/$Icon.ico" } catch {}
    if (-not $ico -or -not (Test-Path -LiteralPath $ico)) { throw "Unknown icon '$Icon'. List the names with -List." }
    New-Item -ItemType Directory -Force -Path $IconDir | Out-Null
    $icoDst = J $IconDir "$Icon.ico"
    Copy-Item -LiteralPath $ico -Destination $icoDst -Force

    $appId = $null
    try { $appId = (Get-StartApps | Where-Object { $_.Name -match '^Hermes' } | Select-Object -First 1).AppID } catch {}
    if (-not $appId) {
      try {
        $pkg = Get-AppxPackage | Where-Object { $_.Name -match 'Hermes' } | Select-Object -First 1
        if ($pkg) {
          $app = (Get-AppxPackageManifest $pkg).Package.Applications.Application | Select-Object -First 1
          $appId = "$($pkg.PackageFamilyName)!$($app.Id)"
        }
      } catch {}
    }
    $sh = New-Object -ComObject WScript.Shell
    if ($appId) {
      Backup-Item $LinkPath 'Hermes.lnk'
      $lnk = $sh.CreateShortcut($LinkPath)
      $lnk.TargetPath = J $env:WINDIR 'explorer.exe'
      $lnk.Arguments = "shell:AppsFolder\$appId"
    } else {
      # Not an MSIX install: point the shortcut at the Hermes executable if one is found.
      $exe = Get-ChildItem -Path (J $env:LOCALAPPDATA 'Programs'), $env:ProgramFiles -Filter 'Hermes.exe' -Recurse -Depth 3 -ErrorAction SilentlyContinue | Select-Object -First 1
      if (-not $exe) { throw 'Hermes desktop app not found (no Start menu entry, no Hermes.exe). Install it, or re-run with -NoShortcut.' }
      Backup-Item $LinkPath 'Hermes.lnk'
      $lnk = $sh.CreateShortcut($LinkPath)
      $lnk.TargetPath = $exe.FullName
    }
    $lnk.IconLocation = "$icoDst,0"
    $lnk.Description = 'Hermes'
    $lnk.Save()
    Write-Output "shortcut Desktop\Hermes ($Icon)"
  }
}

Remove-Item -LiteralPath $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output @'

Done. Next steps:
  1. Quit Hermes fully (tray icon -> Quit, or close every window) and open it again.
     Aether turns itself on. If not: Settings -> Appearance -> Aether.
  2. Press Ctrl+K -> "Agent avatar" and click an icon. The sidebar avatar changes at once.
  3. Open Hermes from the new "Hermes" shortcut on the Desktop. The taskbar keeps the standard Hermes icon.
'@
