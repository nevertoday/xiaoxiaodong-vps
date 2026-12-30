# Check and set this Windows PC up as a Los Angeles user for check.xiaoxiaodong.ai. Nothing here talks to the network.
# Only 'status verge' reads legacy Clash Verge settings.
# Run with: powershell -NoProfile -ExecutionPolicy Bypass -File windows.ps1 <command>
#   status [verge]                  read-only report, one line per item
#   profiles <browser>              list a browser's profiles and their languages (chrome, edge, brave, firefox)
#   fix-system                      time zone, automatic time zone, IPv6 on the adapters in use (one Windows admin prompt)
#   fix-lang <browser> [profile]    English first in one profile (default: the last used one); the browser must be closed
#   open-location | open-clash      open the Location settings page / Clash Verge
# Keep this file ASCII: Windows PowerShell 5.1 reads files without a BOM in the local code page.
param(
  [Parameter(Position = 0)][string]$Command = 'status',
  [Parameter(Position = 1)][string]$Arg1 = '',
  [Parameter(Position = 2)][string]$Arg2 = ''
)
$ErrorActionPreference = 'Continue'
$WantTz = 'Pacific Standard Time'
$Verge = Join-Path $env:APPDATA 'io.github.clash-verge-rev.clash-verge-rev'
# List local clients so users can check for overlapping routes.
$ProxyNames = '^(clash for windows|clash-win\d*|clashx|mihomo-party|flclash|v2rayn|v2rayu|shadowsocks|qv2ray|nekoray|nekobox|hiddify|sing-box|karing|expressvpn.*|nordvpn.*|surfshark.*|protonvpn.*|mullvad.*|astrill.*|letsvpn|psiphon.*|lantern|uu|uubooster|xunyou.*|leigod.*|qiyou.*)$'
# Work and mesh VPNs may conflict too, but they are the user's business: only mention them.
$WorkNames = '^(vpnui|vpnagent|pangps|pangpa|forticlient|fortitray|tailscale.*|zerotier.*|wireguard|openvpn.*)$'

function Line($State, $Item, $Text) { '{0,-5} {1,-14} {2}' -f $State, $Item, $Text }

# --- Clash Verge: reads single settings by key, never prints the files (they hold node passwords) ---

function Top-Key($File, $Key) {
  foreach ($l in [IO.File]::ReadAllLines($File)) {
    if ($l -match ('^{0}:\s*(.*)$' -f [regex]::Escape($Key))) { return $Matches[1].Trim() }
  }
  ''
}

function Block-Key($File, $Block, $Key) {
  $in = $false
  foreach ($l in [IO.File]::ReadAllLines($File)) {
    if ($l -match ('^{0}:' -f [regex]::Escape($Block))) { $in = $true; continue }
    if ($in -and $l -match '^\S') { $in = $false }
    if ($in -and $l -match ('^\s+{0}:\s*(.*)$' -f [regex]::Escape($Key))) { return $Matches[1].Trim() }
  }
  ''
}

function Clash-Exe {
  foreach ($p in @("$env:ProgramFiles\Clash Verge\clash-verge.exe", "$env:LOCALAPPDATA\Programs\Clash Verge\clash-verge.exe", "${env:ProgramFiles(x86)}\Clash Verge\clash-verge.exe")) {
    if ($p -and (Test-Path $p)) { return $p }
  }
  ''
}

function Clash-Status {
  $rt = Join-Path $Verge 'clash-verge.yaml'
  $v = Join-Path $Verge 'verge.yaml'
  if (-not (Clash-Exe) -and -not (Test-Path $Verge)) { Line FIX clash-verge 'Clash Verge Rev is not installed'; return }
  if (Get-Process -Name 'clash-verge' -ErrorAction SilentlyContinue) { Line OK clash-verge ((Clash-Version) + ' installed and running') }
  else { Line FIX clash-verge 'installed but not running (open-clash)' }
  if (-not (Test-Path $rt)) { Line FIX clash-config 'no config yet: import the Clash subscription'; return }
  if ((Block-Key $rt 'tun' 'enable') -eq 'true') { Line OK tun 'virtual network card mode (TUN) is on' } else { Line FIX tun 'TUN is off' }
  if ((Block-Key $rt 'tun' 'strict-route') -eq 'true') { Line OK strict-route 'strict route is on' } else { Line FIX strict-route 'strict route is off (TUN settings)' }
  if ((Top-Key $rt 'ipv6') -eq 'false') { Line OK clash-ipv6 'Clash IPv6 switch is off' } else { Line FIX clash-ipv6 'Clash IPv6 switch is on' }
  $dnsOn = $false
  if (Test-Path $v) {
    $dnsOn = (Top-Key $v 'enable_dns_settings') -eq 'true'
    $in = $false
    foreach ($l in [IO.File]::ReadAllLines($v)) {
      if ($l -match '^profile_dns_settings:') { $in = $true; continue }
      if ($in -and $l -match '^\S') { $in = $false }
      if ($in -and $l -match 'enabled:\s*true') { $dnsOn = $true }
    }
  }
  if ($dnsOn) { Line FIX dns-override 'DNS override is on' } else { Line OK dns-override 'DNS override is off' }
  $mode = Top-Key $rt 'mode'
  if ($mode -eq 'rule') { Line OK clash-mode 'rule mode' } else { Line FIX clash-mode "mode is $mode, not rule" }
  if ((Block-Key $rt 'dns' 'enhanced-mode') -eq 'fake-ip') { Line OK clash-dns 'DNS is fake-ip (from the subscription)' }
  else { Line FIX clash-dns 'DNS is not fake-ip: update the subscription' }
  Sub-Status
}

function Host-Of($Url) { if ($Url -match '^[A-Za-z]+://([^/?:]+)') { $Matches[1] } else { '' } }

# Host of the subscription Clash Verge has selected (never the whole address).
function Active-Sub-Host {
  $f = Join-Path $Verge 'profiles.yaml'
  if (-not (Test-Path $f)) { return '' }
  $cur = ''; $uid = ''
  foreach ($l in [IO.File]::ReadAllLines($f)) {
    if (-not $cur -and $l -match '^current:\s*[''"]?([^''"\s]+)') { $cur = $Matches[1] }
  }
  if (-not $cur) { return '' }
  foreach ($l in [IO.File]::ReadAllLines($f)) {
    if ($l -match '^- uid:\s*[''"]?([^''"\s]+)') { $uid = $Matches[1] }
    if ($l -match '^  url:\s*[''"]?([^''"\s]+)' -and $uid -eq $cur) { return (Host-Of $Matches[1]) }
  }
  ''
}

function Sub-Status {
  $files = @(Sub-Files)
  if ($files.Count -ne 1) { return }
  $want = Host-Of (Sub-Url $files[0])
  if (-not $want) { return }
  $have = Active-Sub-Host
  if (-not $have) { Line FIX clash-sub 'no subscription is selected' }
  elseif ($have -eq $want) { Line OK clash-sub "the selected subscription is this server's" }
  else { Line FIX clash-sub 'the selected subscription is not from this server' }
}

function Others-Status {
  $names = Get-Process -ErrorAction SilentlyContinue | Select-Object -ExpandProperty ProcessName -Unique
  $proxy = @($names | Where-Object { $_ -match $ProxyNames -and $_ -notmatch 'clash-verge|verge-mihomo' })
  $work = @($names | Where-Object { $_ -match $WorkNames })
  $work += @(Get-VpnConnection -ErrorAction SilentlyContinue | Where-Object ConnectionStatus -eq 'Connected' | Select-Object -ExpandProperty Name)
  if ($proxy.Count) { Line INFO other-proxy ('running: ' + ($proxy -join ', ')) }
  else { Line OK other-proxy 'no other proxy client or game booster running' }
  if ($work.Count) { Line INFO work-vpn ('running: ' + ($work -join ', ')) }
}

# --- IPv6: the physical adapters that are up right now ---

function Active-Adapters { @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object Status -eq 'Up') }

function Ipv6-Status {
  $bad = @(foreach ($a in Active-Adapters) {
    $b = Get-NetAdapterBinding -Name $a.Name -ComponentID ms_tcpip6 -ErrorAction SilentlyContinue
    if ($b -and $b.Enabled) { $a.Name }
  })
  $addr = @(Get-NetIPAddress -AddressFamily IPv6 -PrefixOrigin RouterAdvertisement, Dhcp -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -notmatch '^(fe80|fd|fc|2001:0:|2002:)' } | ForEach-Object { "$($_.InterfaceAlias) $($_.IPAddress)" })
  if ($bad.Count) { Line FIX system-ipv6 ('IPv6 is on for: ' + ($bad -join ', ')) }
  elseif ($addr.Count) { Line FIX system-ipv6 ('public IPv6 address on ' + ($addr -join ', ')) }
  else { Line OK system-ipv6 'IPv6 is off on the adapters in use' }
}

function Tz-Status {
  $id = (Get-TimeZone).Id
  $dstOff = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\TimeZoneInformation' -ErrorAction SilentlyContinue).DynamicDaylightTimeDisabled
  $auto = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\tzautoupdate' -ErrorAction SilentlyContinue).Start
  if ($id -ne $WantTz) { Line FIX timezone $id }
  elseif ($dstOff -eq 1) { Line FIX timezone "$id, but daylight saving is off (browsers see Etc/GMT+8)" }
  elseif ($auto -ne 4) { Line FIX timezone "$id, but set automatically (can change by itself)" }
  else { Line OK timezone "$id, daylight saving on, set by hand" }
}

function Location-Status {
  $v = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location' -ErrorAction SilentlyContinue).Value
  if ($v -eq 'Deny') { Line OK location 'location services are off' }
  elseif ($v -eq 'Allow') { Line FIX location 'location services are on (open-location)' }
  else { Line INFO location 'could not read it: open-location and let the user look' }
}

# --- Browsers ---------------------------------------------------------------

function Browser($Key) {
  switch ($Key) {
    'chrome' { @{ Name = 'Google Chrome'; Proc = 'chrome'; Dir = "$env:LOCALAPPDATA\Google\Chrome\User Data" } }
    'edge' { @{ Name = 'Microsoft Edge'; Proc = 'msedge'; Dir = "$env:LOCALAPPDATA\Microsoft\Edge\User Data" } }
    'brave' { @{ Name = 'Brave'; Proc = 'brave'; Dir = "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data" } }
    'firefox' { @{ Name = 'Firefox'; Proc = 'firefox'; Dir = "$env:APPDATA\Mozilla\Firefox" } }
    default { $null }
  }
}

# Parses JSON with case-sensitive keys (Chrome's files can hold keys that differ only in case).
function Parse-Json($Text) {
  try {
    Add-Type -AssemblyName System.Web.Extensions -ErrorAction Stop
    $s = New-Object System.Web.Script.Serialization.JavaScriptSerializer
    $s.MaxJsonLength = [int]::MaxValue
    $s.RecursionLimit = 10000
    return $s.DeserializeObject($Text)
  } catch {
    return $null
  }
}

function Get-Key($Dict, $Key) { if ($Dict -is [System.Collections.IDictionary] -and $Dict.Contains($Key)) { $Dict[$Key] } else { $null } }

function Read-Text($Path) { [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8) }

function Chrome-Langs($Text) {
  $intl = Get-Key (Parse-Json $Text) 'intl'
  $v = Get-Key $intl 'selected_languages'
  if (-not $v) { $v = Get-Key $intl 'accept_languages' }
  if ($v -is [string]) { $v } else { '' }
}

function Is-En($v) { $v -match '^en(-|,|$)' }

# One object per profile: Folder, Name, Last, Langs
function Profile-Rows($Key) {
  $b = Browser $Key
  if (-not $b -or -not (Test-Path $b.Dir)) { return @() }
  if ($Key -eq 'firefox') {
    $last = ''
    $ini = Join-Path $b.Dir 'profiles.ini'
    if (Test-Path $ini) {
      $inInstall = $false
      foreach ($l in [IO.File]::ReadAllLines($ini)) {
        if ($l -match '^\[Install') { $inInstall = $true; continue }
        if ($l -match '^\[') { $inInstall = $false }
        if ($inInstall -and $l -match '^Default=(.*)$') { $last = $Matches[1].Trim() -replace '\\', '/'; break }
      }
    }
    return @(Get-ChildItem (Join-Path $b.Dir 'Profiles') -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName 'prefs.js') } | ForEach-Object {
      $langs = ''
      foreach ($f in @('prefs.js', 'user.js')) {
        $p = Join-Path $_.FullName $f
        if (Test-Path $p) { foreach ($l in [IO.File]::ReadAllLines($p)) { if ($l -match '"intl\.accept_languages",\s*"([^"]*)"') { $langs = $Matches[1] } } }
      }
      [pscustomobject]@{ Folder = "Profiles/$($_.Name)"; Name = $_.Name; Last = ("Profiles/$($_.Name)" -eq $last); Langs = $langs }
    })
  }
  $ls = Join-Path $b.Dir 'Local State'
  if (-not (Test-Path $ls)) { return @() }
  $state = Get-Key (Parse-Json (Read-Text $ls)) 'profile'
  $cache = Get-Key $state 'info_cache'
  $lastUsed = Get-Key $state 'last_used'
  if (-not $cache) { return @() }
  return @(foreach ($d in $cache.Keys) {
    $pref = Join-Path (Join-Path $b.Dir $d) 'Preferences'
    if (-not (Test-Path $pref)) { continue }
    $name = Get-Key $cache[$d] 'name'
    [pscustomobject]@{ Folder = $d; Name = $(if ($name) { $name } else { $d }); Last = ($d -eq $lastUsed); Langs = (Chrome-Langs (Read-Text $pref)) }
  })
}

function Lang-Status {
  foreach ($key in @('chrome', 'edge', 'brave', 'firefox')) {
    $b = Browser $key
    $rows = @(Profile-Rows $key)
    if (-not $rows.Count) { continue }
    $last = @($rows | Where-Object Last)[0]
    if (-not $last) { $last = $rows[0] }
    if (Is-En $last.Langs) { Line OK lang ('{0}, profile "{1}": {2}' -f $b.Name, $last.Name, $last.Langs) }
    else { Line FIX lang ('{0}, profile "{1}": {2} (fix-lang {3})' -f $b.Name, $last.Name, $(if ($last.Langs) { $last.Langs } else { 'not set, follows the app language' }), $key) }
    if ($rows.Count -gt 1) {
      $others = @($rows | Where-Object { $_.Folder -ne $last.Folder -and -not (Is-En $_.Langs) }).Count
      Line INFO lang ('{0} has {1} profiles; {2} other(s) not English first (profiles {3})' -f $b.Name, $rows.Count, $others, $key)
    }
  }
}

# Sets one key inside "intl" and leaves the rest of the text as it was.
function Put-Intl($Text, $Key, $Want) {
  $m = [regex]::Match($Text, '("intl"\s*:\s*\{[^{}]*?"' + $Key + '"\s*:\s*")[^"]*"')
  if ($m.Success) { $g = $m.Groups[1]; return $Text.Substring(0, $g.Index + $g.Length) + $Want + '"' + $Text.Substring($m.Index + $m.Length) }
  $m = [regex]::Match($Text, '"intl"\s*:\s*\{\s*\}')
  if ($m.Success) { return $Text.Substring(0, $m.Index) + '"intl":{"' + $Key + '":"' + $Want + '"}' + $Text.Substring($m.Index + $m.Length) }
  $m = [regex]::Match($Text, '"intl"\s*:\s*\{')
  if ($m.Success) { $e = $m.Index + $m.Length; return $Text.Substring(0, $e) + '"' + $Key + '":"' + $Want + '",' + $Text.Substring($e) }
  $m = [regex]::Match($Text, '^\s*\{')
  $e = $m.Index + $m.Length
  return $Text.Substring(0, $e) + '"intl":{"' + $Key + '":"' + $Want + '"},' + $Text.Substring($e)
}

function English-First($Now) {
  $rest = @(($Now -split ',') | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -notmatch '^en(-|$)' })
  (@('en-US', 'en') + $rest) -join ','
}

function Fix-Lang($Key, $Want) {
  $b = Browser $Key
  if (-not $b) { Write-Error 'usage: fix-lang chrome|edge|brave|firefox [profile folder]'; return }
  if (Get-Process -Name $b.Proc -ErrorAction SilentlyContinue) {
    Line SKIP lang ('{0} is still running (closed windows can keep it in the tray or as Startup boost): the user quits it fully, then run fix-lang again' -f $b.Name)
    return
  }
  $rows = @(Profile-Rows $Key)
  if ($Want) { $row = @($rows | Where-Object { $_.Folder -eq $Want -or $_.Name -eq $Want })[0] }
  else { $row = @($rows | Where-Object Last)[0]; if (-not $row) { $row = $rows[0] } }
  if (-not $row) { Line FAIL lang ('{0}: profile not found (profiles {1})' -f $b.Name, $Key); return }
  $keep = (Get-Culture).Name
  $utf8 = New-Object Text.UTF8Encoding($false)
  if ($Key -eq 'firefox') {
    $u = Join-Path (Join-Path $b.Dir $row.Folder) 'user.js'
    $langs = (English-First $(if ($row.Langs) { $row.Langs } else { $keep })) -replace ',', ', '
    $lines = @()
    if (Test-Path $u) { if (-not (Test-Path "$u.xxd-backup")) { Copy-Item $u "$u.xxd-backup" }; $lines = @([IO.File]::ReadAllLines($u) | Where-Object { $_ -notmatch '"intl\.accept_languages"' }) }
    $lines += ('user_pref("intl.accept_languages", "{0}");' -f $langs)
    [IO.File]::WriteAllLines($u, [string[]]$lines, $utf8)
    Line DONE lang ('{0}, profile "{1}": {2}' -f $b.Name, $row.Name, $langs)
    return
  }
  $pref = Join-Path (Join-Path $b.Dir $row.Folder) 'Preferences'
  $text = Read-Text $pref
  $langs = English-First $(if ($row.Langs) { $row.Langs } else { $keep })
  $out = Put-Intl $text 'selected_languages' $langs
  $acc = Get-Key (Get-Key (Parse-Json $text) 'intl') 'accept_languages'
  if ($acc) { $out = Put-Intl $out 'accept_languages' $langs }
  try { $check = Chrome-Langs $out } catch { $check = '' }
  if ($check -ne $langs) { Line FAIL lang ('{0}, profile "{1}": could not edit the file; left unchanged' -f $b.Name, $row.Name); return }
  if (-not (Test-Path "$pref.xxd-backup")) { Copy-Item $pref "$pref.xxd-backup" }
  [IO.File]::WriteAllText($pref, $out, $utf8)
  Line DONE lang ('{0}, profile "{1}": {2} (backup: Preferences.xxd-backup)' -f $b.Name, $row.Name, $langs)
}

function Show-Profiles($Key) {
  if (-not (Browser $Key)) { Write-Error 'usage: profiles chrome|edge|brave|firefox'; return }
  $rows = @(Profile-Rows $Key)
  if (-not $rows.Count) { 'no profiles found'; return }
  $rows | Format-Table Folder, Name, Last, Langs -AutoSize | Out-String -Width 200
}

# --- The login-info file xiaoxiaodong-vps saved: only its host is compared, the address is never printed ---

function Sub-Files {
  $seen = @{}
  foreach ($d in @([Environment]::GetFolderPath('Desktop'), $env:USERPROFILE)) {
    if (-not $d -or $seen[$d]) { continue }
    $seen[$d] = $true
    Get-ChildItem -Path $d -File -ErrorAction SilentlyContinue | Where-Object {
      $_.Name -like 'my-server-*-subscriptions-and-accounts*.md' -or $_.Name -match '^\u6211\u7684\u670d\u52a1\u5668-.*-\u8ba2\u9605\u548c\u8d26\u53f7\.md$'
    } | ForEach-Object { $_.FullName }
  }
}

# The Clash subscription in the login-info file. Read here and passed on, never printed.
function Sub-Url($File) {
  foreach ($l in [IO.File]::ReadAllLines($File, [Text.Encoding]::UTF8)) {
    if (($l.Contains('| OpenClash / Mihomo (Clash YAML) |') -or $l.Contains('| Clash Verge Rev / OpenClash / Mihomo |')) -and $l -match '`(https?://[^`]+)`') { return $Matches[1] }
  }
  ''
}

function Clash-Version {
  $e = Clash-Exe
  if ($e) { $v = (Get-Item $e).VersionInfo.ProductVersion; if ($v) { return ($v -replace '\s', '') } }
  foreach ($k in @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*')) {
    $hit = Get-ItemProperty $k -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -eq 'Clash Verge' } | Select-Object -First 1
    if ($hit) { return $hit.DisplayVersion }
  }
  ''
}

# --- System changes: this script re-runs itself elevated for the part that needs an admin ---

function Fix-SystemAdmin($Out) {
  $log = New-Object System.Collections.Generic.List[string]
  try {
    Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\tzautoupdate' -Name Start -Value 4 -ErrorAction Stop
    & tzutil.exe /s $WantTz
    if ($LASTEXITCODE -ne 0) { throw "tzutil failed ($LASTEXITCODE)" }
    foreach ($a in Active-Adapters) {
      Disable-NetAdapterBinding -Name $a.Name -ComponentID ms_tcpip6 -Confirm:$false -ErrorAction Stop
      $log.Add(('{0,-5} {1,-14} {2}' -f 'DONE', 'system-ipv6', "turned off on $($a.Name)"))
    }
  } catch {
    $log.Add(('{0,-5} {1,-14} {2}' -f 'FAIL', 'fix-system', $_.Exception.Message))
  }
  [IO.File]::WriteAllLines($Out, [string[]]$log)
}

function Fix-System {
  $out = Join-Path $env:TEMP ('xxd-fix-{0}.txt' -f [guid]::NewGuid())
  $argList = '-NoProfile -ExecutionPolicy Bypass -File "{0}" fix-system-admin "{1}"' -f $PSCommandPath, $out
  try { Start-Process powershell.exe -Verb RunAs -Wait -WindowStyle Hidden -ArgumentList $argList -ErrorAction Stop }
  catch { Line FAIL fix-system 'the Windows admin prompt was declined: nothing changed'; return }
  if (Test-Path $out) { Get-Content $out; Remove-Item $out -Force }
  else { Line FAIL fix-system 'the elevated run produced no result (skill folder on a network drive, or scripts blocked by policy); current state:' }
  Tz-Status
  Ipv6-Status
}

switch ($Command) {
  'status' {
    Line INFO os ('Windows ' + [Environment]::OSVersion.Version)
    if ($Arg1 -eq 'verge') { Clash-Status }
    elseif (Get-Process -Name 'clash-verge' -ErrorAction SilentlyContinue) {
      Line INFO clash-verge 'running: check for overlap with the router or other clients'
    }
    Others-Status; Ipv6-Status; Tz-Status; Location-Status; Lang-Status
  }
  'profiles' { Show-Profiles $Arg1 }
  'fix-system' { Fix-System }
  'fix-system-admin' { Fix-SystemAdmin $Arg1 }
  'fix-lang' { Fix-Lang $Arg1 $Arg2 }
  'open-location' { Start-Process 'ms-settings:privacy-location' }
  'open-clash' { $e = Clash-Exe; if ($e) { Start-Process $e } else { Line FAIL clash-verge 'Clash Verge is not installed' } }
  default { Write-Error 'usage: windows.ps1 status [verge] | profiles <browser> | fix-system | fix-lang <browser> [profile] | open-location | open-clash' }
}
