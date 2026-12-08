#!/bin/bash
# Check and set this Mac up as a Los Angeles user for check.xiaoxiaodong.ai. Only prepare-clash and reset-clash use
# the network (GitHub, the user's own subscription, and api.openai.com to see that the AI can get out).
#   status                          read-only report, one line per item
#   profiles <browser>              list a browser's profiles and their languages (chrome, edge, brave, firefox)
#   fix-system [--prompt TEXT]      time zone, automatic time zone, IPv6 on the networks in use (one admin password dialog)
#   fix-lang <browser> [profile]    English first in one profile (default: the last used one); the browser must be closed
#   prepare-clash [login-info file] find the subscription, download the latest Clash Verge, keep a copy of the old one
#   reset-clash                     install / upgrade Clash Verge with clean settings and import the subscription;
#                                   rolls back by itself if the network does not come back. reset-result: what it did
#   open-location | open-clash      open the Location Services pane / Clash Verge
set -u

HERE=$(cd "$(dirname "$0")" && pwd)
WANT_TZ=America/Los_Angeles
VERGE="$HOME/Library/Application Support/io.github.clash-verge-rev.clash-verge-rev"
SUPPORT="$HOME/Library/Application Support"
FIREFOX="$SUPPORT/Firefox"
# Other proxy clients fight Clash Verge for the network: ask the user to quit them.
PROXY='clashx|clash for|mihomo.party|mihomo-party|flclash|surge|stash|quantumult|shadowrocket|v2rayu|v2rayx|v2rayn|shadowsocks|qv2ray|nekoray|nekobox|hiddify|sing-box|karing|expressvpn|nordvpn|surfshark|protonvpn|mullvad|astrill|letsvpn|快连|psiphon|lantern|uu加速|uubooster|xunyou|迅游|leigod|雷神|qiyou|奇游'
# Work and mesh VPNs may conflict too, but they are the user's business: only mention them.
WORKVPN='anyconnect|globalprotect|forticlient|tailscale|zerotier|wireguard|openvpn|tunnelblick'

line() { printf '%-5s %-14s %s\n' "$1" "$2" "$3"; }

# --- Clash Verge: reads single settings by key, never prints the files (they hold node passwords) ---

top_key() { awk -v k="$2:" 'index($0,k)==1 {print $2; exit}' "$1" 2>/dev/null; }
block_key() { awk -v b="^$2:" -v k="$3:" '$0~b{t=1;next} t&&/^[^ ]/{t=0} t&&$1==k{print $2; exit}' "$1" 2>/dev/null; }

clash_status() {
  local app="" rt="$VERGE/clash-verge.yaml" v="$VERGE/verge.yaml"
  for a in "/Applications/Clash Verge.app" "$HOME/Applications/Clash Verge.app"; do [ -d "$a" ] && app=$a; done
  if [ -z "$app" ]; then line FIX clash-verge "Clash Verge Rev is not installed"; return; fi
  if pgrep -x clash-verge >/dev/null; then line OK clash-verge "$(defaults read "$app/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null) installed and running"
  else line FIX clash-verge "installed but not running (open-clash)"
  fi
  if [ ! -f "$rt" ]; then line FIX clash-config "no config yet: import the Clash subscription"; return; fi
  case "$(block_key "$rt" tun enable)" in
    true) line OK tun "virtual network card mode (TUN) is on" ;;
    *) line FIX tun "TUN is off" ;;
  esac
  case "$(top_key "$rt" ipv6)" in
    false) line OK clash-ipv6 "Clash IPv6 switch is off" ;;
    *) line FIX clash-ipv6 "Clash IPv6 switch is on" ;;
  esac
  if grep -Eq '^enable_dns_settings: *true' "$v" 2>/dev/null ||
     awk '/^profile_dns_settings:/{p=1;next} p&&/^[^ ]/{p=0} p&&/enabled: *true/{f=1} END{exit !f}' "$v" 2>/dev/null; then
    line FIX dns-override "DNS override is on"
  else
    line OK dns-override "DNS override is off"
  fi
  case "$(top_key "$rt" mode)" in
    rule) line OK clash-mode "rule mode" ;;
    *) line FIX clash-mode "mode is $(top_key "$rt" mode), not rule" ;;
  esac
  case "$(block_key "$rt" dns enhanced-mode)" in
    fake-ip) line OK clash-dns "DNS is fake-ip (from the subscription)" ;;
    *) line FIX clash-dns "DNS is not fake-ip: update the subscription" ;;
  esac
  sub_status
}

host_of() { sed 's#^[A-Za-z]*://##; s#[/?].*##; s#:[0-9]*$##'; }

# Host of the subscription Clash Verge has selected (never the whole address).
active_sub_host() {
  local f="$VERGE/profiles.yaml" cur
  cur=$(awk '/^current:/{print $2; exit}' "$f" 2>/dev/null | tr -d "\"'")
  [ -n "$cur" ] || return 0
  awk -v c="$cur" '/^- uid:/{u=$3; gsub(/["\047]/,"",u)} /^  url:/{v=$2; gsub(/["\047]/,"",v); if (u==c) {print v; exit}}' "$f" | host_of
}

sub_status() {
  local files want have
  files=$(sub_files)
  [ "$(printf '%s' "$files" | grep -c .)" -eq 1 ] || return 0
  want=$(sub_url "$files" | host_of); have=$(active_sub_host)
  [ -n "$want" ] || return 0
  if [ -z "$have" ]; then line FIX clash-sub "no subscription is selected"
  elif [ "$have" = "$want" ]; then line OK clash-sub "the selected subscription is this server's"
  else line FIX clash-sub "the selected subscription is not from this server"
  fi
}

others_status() {
  local names proxy work vpn
  names=$(ps -axo comm= | grep -Ev '^/(System|usr|sbin|bin)/' | sed 's#.*/\([^/]*\.app\)/.*#\1#; s#.*/##' | sort -u)
  proxy=$(printf '%s\n' "$names" | grep -Ei "$PROXY" | grep -Eiv 'clash.verge|verge-mihomo' | paste -sd, - | sed 's/,/, /g')
  work=$(printf '%s\n' "$names" | grep -Ei "$WORKVPN" | paste -sd, - | sed 's/,/, /g')
  vpn=$(scutil --nc list 2>/dev/null | awk -F'"' '/\(Connected\)/{print $2}' | paste -sd, - | sed 's/,/, /g')
  if [ -n "$proxy" ]; then line FIX other-proxy "also running: $proxy"
  else line OK other-proxy "no other proxy client or game booster running"
  fi
  [ -n "$work$vpn" ] && line INFO work-vpn "running: ${work}${work:+${vpn:+, }}${vpn}"
  return 0
}

# --- IPv6: the network services that have an address right now ---

active_services() {
  local s
  networksetup -listallnetworkservices 2>/dev/null | sed 1d | grep -v '^\*' | while IFS= read -r s; do
    networksetup -getinfo "$s" 2>/dev/null | grep -Eq '^IP address: [0-9]' && printf '%s\n' "$s"
  done
}

ipv6_status() {
  local s mode bad="" addr
  while IFS= read -r s; do
    [ -n "$s" ] || continue
    mode=$(networksetup -getinfo "$s" 2>/dev/null | sed -n 's/^IPv6: //p' | head -1)
    case "$mode" in Automatic|Manual) bad="$bad${bad:+, }$s" ;; esac
  done <<EOF
$(active_services)
EOF
  addr=$(ifconfig | awk '/^[a-z]/{i=$1} $1=="inet6" && i!~/^(utun|lo|bridge|awdl|llw|gif|stf|anpi|ap)/ && $2!~/^(fe80|fd|fc|::1|2001:0:|2002:)/ {print i, $2}' | paste -sd, - | sed 's/,/, /g')
  if [ -n "$bad" ]; then line FIX system-ipv6 "IPv6 is on for: $bad"
  elif [ -n "$addr" ]; then line FIX system-ipv6 "public IPv6 address on $addr"
  else line OK system-ipv6 "IPv6 is off on the networks in use"
  fi
}

tz_status() {
  local tz auto
  tz=$(readlink /etc/localtime | sed 's#.*/zoneinfo/##')
  auto=$(defaults read /Library/Preferences/com.apple.timezone.auto Active 2>/dev/null)
  if [ "$tz" != "$WANT_TZ" ]; then line FIX timezone "$tz"
  elif [ "$auto" != 0 ]; then line FIX timezone "$tz, but automatic time zone is not confirmed off"
  else line OK timezone "$tz, set by hand"
  fi
}

# --- Browsers ---------------------------------------------------------------

browser() { # key -> "App Name|data dir"
  case "$1" in
    chrome) echo "Google Chrome|$SUPPORT/Google/Chrome" ;;
    edge) echo "Microsoft Edge|$SUPPORT/Microsoft Edge" ;;
    brave) echo "Brave Browser|$SUPPORT/BraveSoftware/Brave-Browser" ;;
    firefox) echo "Firefox|$FIREFOX" ;;
    *) return 1 ;;
  esac
}

is_en() { case "$1" in en|en-*|en,*) return 0 ;; *) return 1 ;; esac; }
locale_tag() { defaults read -g AppleLocale 2>/dev/null | sed 's/_/-/; s/@.*//'; }

# key -> "folder<TAB>name<TAB>last<TAB>languages", one per profile
profile_rows() {
  local key=$1 nd name dir d n last v
  nd=$(browser "$key") || return 1
  name=${nd%%|*}; dir=${nd#*|}
  [ -d "$dir" ] || return 0
  if [ "$key" = firefox ]; then
    last=$(awk '/^\[Install/{i=1;next} /^\[/{i=0} i&&/^Default=/{sub(/^Default=/,""); print; exit}' "$dir/profiles.ini" 2>/dev/null)
    for d in "$dir"/Profiles/*/; do
      d=${d%/}; [ -f "$d/prefs.js" ] || continue
      v=$(cat "$d/prefs.js" "$d/user.js" 2>/dev/null | sed -n 's/.*"intl.accept_languages", *"\([^"]*\)".*/\1/p' | tail -1)
      printf '%s\t%s\t%s\t%s\n' "Profiles/${d##*/}" "${d##*/}" "$([ "Profiles/${d##*/}" = "$last" ] && echo last)" "$v"
    done
    return 0
  fi
  [ -f "$dir/Local State" ] || return 0
  osascript -l JavaScript "$HERE/chrome-lang.js" profiles "$dir/Local State" 2>/dev/null | while IFS="$(printf '\t')" read -r d n last; do
    [ -f "$dir/$d/Preferences" ] || continue
    v=$(osascript -l JavaScript "$HERE/chrome-lang.js" read "$dir/$d/Preferences" 2>/dev/null)
    printf '%s\t%s\t%s\t%s\n' "$d" "$n" "$last" "$v"
  done
}

lang_status() {
  local key nd name rows total last others v
  for key in chrome edge brave firefox; do
    nd=$(browser "$key"); name=${nd%%|*}
    rows=$(profile_rows "$key")
    [ -n "$rows" ] || continue
    total=$(printf '%s\n' "$rows" | grep -c .)
    last=$(printf '%s\n' "$rows" | awk -F'\t' '$3=="last"' | head -1)
    [ -n "$last" ] || last=$(printf '%s\n' "$rows" | head -1)
    v=$(printf '%s' "$last" | cut -f4)
    others=$(printf '%s\n' "$rows" | awk -F'\t' -v l="$(printf '%s' "$last" | cut -f1)" '$1!=l && $4!~/^en(-|,|$)/' | grep -c .)
    if is_en "$v"; then
      line OK lang "$name, profile \"$(printf '%s' "$last" | cut -f2)\": $v"
    else
      line FIX lang "$name, profile \"$(printf '%s' "$last" | cut -f2)\": ${v:-not set, follows the app language} (fix-lang $key)"
    fi
    [ "$total" -gt 1 ] && line INFO lang "$name has $total profiles; $others other(s) not English first (profiles $key)"
  done
  v=$(defaults read -g AppleLanguages 2>/dev/null | sed -n '2s/[ ",]//gp')
  if is_en "$v"; then line OK lang "Safari follows the system: $v"
  else line INFO lang "Safari follows the system language ($v); test in Chrome instead"
  fi
}

# --- Installing, upgrading or resetting Clash Verge ---------------------------
# prepare-clash only downloads and checks; reset-clash is one run with no AI turn in it: the AI is offline while Clash
# Verge is down, so the run must bring the network back by itself or put the old app and settings back.

APP="/Applications/Clash Verge.app"
CACHE="$HOME/Library/Caches/xxd-computer"
RESULT="$CACHE/reset-result.txt"

sub_files() {
  local f
  for f in "$HOME"/Desktop/我的服务器-*-订阅和账号.md "$HOME"/Desktop/my-server-*-subscriptions-and-accounts*.md \
           "$HOME"/我的服务器-*-订阅和账号.md "$HOME"/my-server-*-subscriptions-and-accounts*.md; do
    [ -f "$f" ] && printf '%s\n' "$f"
  done
}

# The Clash subscription in the login-info file. Read here and passed on, never printed.
sub_url() {
  grep -F '| Clash Verge Rev / OpenClash / Mihomo |' "$1" 2>/dev/null | head -1 | sed -n 's/.*`\(https\{0,1\}:[^`]*\)`.*/\1/p'
}

pick_sub() { # [file] -> chosen file, or a FAIL line
  local files n
  if [ -n "${1:-}" ]; then [ -f "$1" ] && { printf '%s\n' "$1"; return 0; }; line FAIL subscription "file not found: $1" >&2; return 1; fi
  files=$(sub_files); n=$(printf '%s' "$files" | grep -c .)
  if [ "$n" -eq 1 ]; then printf '%s\n' "$files"; return 0; fi
  if [ "$n" -eq 0 ]; then line FAIL subscription "no login-info file (我的服务器-名称-订阅和账号.md) on the Desktop or in the home folder: ask the user where it is, then run prepare-clash <path>" >&2; return 1; fi
  line FAIL subscription "several login-info files, ask the user which server, then run prepare-clash <path>:" >&2
  printf '%s\n' "$files" | sed 's#.*/#      #' >&2
  return 1
}

# curl through the system proxy when one is set: before the reset, the network may come only through it.
syscurl() {
  local host port
  if [ "$(scutil --proxy | awk '$1=="HTTPSEnable"{print $3}')" = 1 ]; then
    host=$(scutil --proxy | awk '$1=="HTTPSProxy"{print $3}'); port=$(scutil --proxy | awk '$1=="HTTPSPort"{print $3}')
    curl -x "http://$host:$port" "$@"
  else
    curl "$@"
  fi
}

clash_version() { defaults read "$APP/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null; }

service_installed() {
  ls /Library/LaunchDaemons/io.github.clash-verge-rev*.plist /Library/LaunchDaemons/io.github.clashverge.helper.plist \
     /Library/PrivilegedHelperTools/io.github.clashverge.helper >/dev/null 2>&1
}

arch_tag() { [ "$(uname -m)" = arm64 ] && echo aarch64 || echo x64; }

urlenc() { osascript -l JavaScript -e 'function run(a){return encodeURIComponent(a[0])}' "$1"; }

# Can the AI reach its own service? Straight out (TUN on) or through the mixed port. 401 (no key) means it got there.
online() {
  local port code
  code=$(curl --noproxy '*' -s -o /dev/null -w '%{http_code}' --max-time 8 https://api.openai.com/v1/models)
  case "$code" in 401|200) return 0 ;; esac
  port=$(top_key "$VERGE/clash-verge.yaml" mixed-port); port=${port:-7897}
  code=$(curl -x "http://127.0.0.1:$port" -s -o /dev/null -w '%{http_code}' --max-time 8 https://api.openai.com/v1/models)
  case "$code" in 401|200) return 0 ;; *) return 1 ;; esac
}

# The new Clash Verge has this server's subscription selected and the AI can get out through it.
ready() { [ "$(active_sub_host)" = "$(sub_url "$1" | host_of)" ] && online; }

log() { line "$1" "$2" "$3"; printf '%s %-5s %-14s %s\n' "$(date '+%H:%M:%S')" "$1" "$2" "$3" >> "$RESULT"; }

prepare_clash() {
  local file url code tag dmg size
  [ "${1:-}" = --sub-file ] && shift
  file=$(pick_sub "${1:-}") || return 1
  url=$(sub_url "$file")
  [ -n "$url" ] || { line FAIL subscription "no Clash subscription line in $(basename "$file")"; return 1; }
  code=$(curl --noproxy '*' -s -o /dev/null -w '%{http_code}' --max-time 20 "$url")
  [ "$code" = 200 ] || { line FAIL subscription "the subscription does not answer directly (HTTP $code): Clash Verge could not import it after a reset"; return 1; }
  line OK subscription "found in $(basename "$file") and reachable"
  tag=$(syscurl -s --max-time 20 https://api.github.com/repos/clash-verge-rev/clash-verge-rev/releases/latest | sed -n 's/.*"tag_name": *"v\{0,1\}\([^"]*\)".*/\1/p' | head -1)
  [ -n "$tag" ] || { line FAIL download "could not read the latest version from GitHub"; return 1; }
  mkdir -p "$CACHE"
  dmg="$CACHE/Clash.Verge_${tag}_$(arch_tag).dmg"
  if [ ! -s "$dmg" ]; then
    syscurl -fL --max-time 900 -o "$dmg.part" "https://github.com/clash-verge-rev/clash-verge-rev/releases/download/v$tag/Clash.Verge_${tag}_$(arch_tag).dmg" && mv "$dmg.part" "$dmg"
  fi
  size=$(stat -f %z "$dmg" 2>/dev/null || echo 0)
  if [ "$size" -lt 10000000 ] || ! hdiutil imageinfo "$dmg" >/dev/null 2>&1; then
    rm -f "$dmg" "$dmg.part"; line FAIL download "download of Clash Verge $tag failed: try again"; return 1
  fi
  line OK download "Clash Verge $tag ready"
  if [ -d "$APP" ]; then
    rm -rf "$CACHE/old"; mkdir -p "$CACHE/old" && ditto "$APP" "$CACHE/old/Clash Verge.app" || { line FAIL backup "could not copy the installed app aside"; return 1; }
    line OK installed "Clash Verge $(clash_version) (a copy is kept for rollback)"
  else
    rm -rf "$CACHE/old"; line INFO installed "not installed yet"
  fi
  if service_installed; then line OK service "installed: TUN can come up by itself after the reset"
  else line INFO service "not installed: after the reset the network comes back through the system proxy, then the user turns TUN on once"
  fi
  printf '%s\n%s\n' "$file" "$tag" > "$CACHE/prepared"
}

quit_clash() {
  pgrep -x clash-verge >/dev/null && osascript -e 'quit app "Clash Verge"' >/dev/null 2>&1
  for _ in 1 2 3 4 5; do pgrep -x clash-verge >/dev/null || break; sleep 1; done
  pkill -x clash-verge 2>/dev/null; pkill -x verge-mihomo 2>/dev/null; pkill -x verge-mihomo-alpha 2>/dev/null
  sleep 2
}

q() { printf '%q' "$1"; }

run_admin() { # shell command, run as root behind the admin password dialog
  local f rc
  f=$(mktemp -t xxd-admin) || return 1
  printf '%s\n' "$1" > "$f"
  osascript -e "do shell script \"/bin/bash \" & quoted form of \"$f\" with administrator privileges" >/dev/null 2>&1 &
  local pid=$! n=0
  while kill -0 "$pid" 2>/dev/null && [ "$n" -lt 120 ]; do sleep 1; n=$((n + 1)); done
  if kill -0 "$pid" 2>/dev/null; then kill "$pid" 2>/dev/null; rm -f "$f"; return 1; fi
  wait "$pid"; rc=$?
  rm -f "$f"; return $rc
}

# Swaps an app bundle into /Applications: copy beside it first, then rename, so a failure leaves the old app whole.
# macOS can refuse with "Operation not permitted" when the AI's app lacks App Management permission.
put_app() { # source.app
  local new="/Applications/.Clash Verge.xxd-new.app" old="/Applications/.Clash Verge.xxd-old.app" cmd
  cmd="rm -rf $(q "$new") $(q "$old") && ditto $(q "$1") $(q "$new") && { [ ! -e $(q "$APP") ] || mv $(q "$APP") $(q "$old"); } && mv $(q "$new") $(q "$APP") || { [ -e $(q "$old") ] && [ ! -e $(q "$APP") ] && mv $(q "$old") $(q "$APP"); rm -rf $(q "$new"); exit 1; }; rm -rf $(q "$old"); exit 0"
  if [ -w /Applications ] && { [ ! -e "$APP" ] || [ -w "$APP" ]; }; then /bin/bash -c "$cmd"; else run_admin "$cmd"; fi
}

wait_until() { # seconds command...
  local end=$(( $(date +%s) + $1 )); shift
  while [ "$(date +%s)" -lt "$end" ]; do "$@" && return 0; sleep 5; done
  return 1
}

LOCK="$CACHE/reset.lock"
locked() { [ -d "$LOCK" ] && [ -z "$(find "$LOCK" -maxdepth 0 -mmin +20 2>/dev/null)" ]; }

# Starts the worker in its own session, so a command timeout in the AI tool cannot stop it halfway, then waits for it.
reset_clash() {
  [ -f "$CACHE/prepared" ] || { line FAIL reset "run prepare-clash first"; return 1; }
  if locked; then line WAIT reset "a reset is already running: run reset-result, do not start another"; return 1; fi
  : > "$RESULT"
  if [ -x /usr/bin/perl ]; then
    nohup /usr/bin/perl -MPOSIX -e 'POSIX::setsid(); exec @ARGV' /bin/bash "$HERE/mac.sh" reset-worker >/dev/null 2>&1 &
  else
    nohup /bin/bash "$HERE/mac.sh" reset-worker >/dev/null 2>&1 &
  fi
  local end=$(( $(date +%s) + 540 ))
  while [ "$(date +%s)" -lt "$end" ]; do
    grep -q ' END ' "$RESULT" 2>/dev/null && break
    sleep 3
  done
  reset_result
}

reset_result() {
  [ -s "$RESULT" ] || { echo "no reset has run"; return 0; }
  grep -v ' END ' "$RESULT" | sed 's/^[0-9:]* //'
  grep -q ' END ' "$RESULT" || line WAIT reset "still running in the background: run reset-result again in a minute, do not start another"
}

reset_worker() {
  mkdir -p "$CACHE"
  if ! mkdir "$LOCK" 2>/dev/null; then
    locked && { log INFO reset "another reset is already running"; return 0; }
    rm -rf "$LOCK"; mkdir "$LOCK" 2>/dev/null || { log INFO reset "another reset is already running"; return 0; }
  fi
  STEPS_DONE=""
  trap '[ -n "$STEPS_DONE" ] || log FAIL reset "the reset stopped unexpectedly: check Clash Verge"; log END reset finished; rm -rf "$LOCK"' EXIT
  reset_steps
  STEPS_DONE=1
}

reset_steps() {
  local file tag dmg url mnt stamp backup="" tun=false
  file=$(sed -n 1p "$CACHE/prepared"); tag=$(sed -n 2p "$CACHE/prepared")
  dmg="$CACHE/Clash.Verge_${tag}_$(arch_tag).dmg"; url=$(sub_url "$file")
  [ -s "$dmg" ] && [ -n "$url" ] || { log FAIL reset "prepared files are missing: run prepare-clash again"; return 1; }
  stamp=$(date +%Y%m%d-%H%M%S)
  service_installed && tun=true

  log STEP reset "quitting Clash Verge (the network drops now)"
  quit_clash
  if [ -d "$VERGE" ]; then
    backup="$VERGE.xxd-backup-$stamp"
    if ! mv "$VERGE" "$backup"; then
      log FAIL reset "could not set the old settings aside: nothing changed"; [ -d "$APP" ] && open -a "$APP"; return 1
    fi
    log STEP reset "old settings moved to $(basename "$backup")"
  fi

  mnt=$(mktemp -d /tmp/xxd-cv.XXXXXX)
  if hdiutil attach -nobrowse -quiet -mountpoint "$mnt" "$dmg" && put_app "$mnt/Clash Verge.app"; then
    hdiutil detach -quiet "$mnt"; log STEP reset "Clash Verge $tag installed"
  else
    hdiutil detach -quiet "$mnt" 2>/dev/null
    log FAIL reset "could not install the new app (password cancelled, or macOS App Management blocked it)"
    rollback "$backup"; return 1
  fi
  rmdir "$mnt" 2>/dev/null

  mkdir -p "$VERGE"
  printf 'enable_tun_mode: %s\nenable_system_proxy: true\nenable_dns_settings: false\n' "$tun" > "$VERGE/verge.yaml"
  printf 'ipv6: false\nmode: rule\n' > "$VERGE/config.yaml"
  open -a "$APP"
  for _ in $(seq 1 30); do pgrep -x clash-verge >/dev/null && break; sleep 1; done
  sleep 6
  open "clash://install-config?url=$(urlenc "$url")&name=XXD"
  log STEP reset "subscription sent to Clash Verge; waiting for the network (up to 4 minutes)"

  if wait_until 240 ready "$file"; then
    log DONE reset "network is back through the new Clash Verge $tag$([ "$tun" = true ] && echo ' (TUN on)' || echo ' (system proxy; turn TUN on next)')"
    return 0
  fi
  log FAIL reset "the network did not come back: putting the old Clash Verge and settings back"
  rollback "$backup"
  return 1
}

rollback() { # backup dir or ""
  quit_clash
  if [ -n "${1:-}" ] && [ -d "$1" ]; then
    [ -d "$VERGE" ] && mv "$VERGE" "$VERGE.xxd-failed-$(date +%Y%m%d-%H%M%S)"
    mv "$1" "$VERGE"
  fi
  [ -d "$CACHE/old/Clash Verge.app" ] && [ "$(clash_version)" != "$(defaults read "$CACHE/old/Clash Verge.app/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null)" ] && put_app "$CACHE/old/Clash Verge.app"
  [ -d "$APP" ] && open -a "$APP"
  if [ -z "${1:-}" ] && [ ! -d "$CACHE/old/Clash Verge.app" ]; then
    log INFO rollback "Clash Verge was not installed before: the new one stays, with empty settings"
  fi
  if wait_until 120 online; then log DONE rollback "back to the state before the reset, network is back"
  else log FAIL rollback "old app and settings are back but the network is not: the user opens Clash Verge and checks it, or restarts the computer"
  fi
}

# --- Commands ---------------------------------------------------------------

status() {
  line INFO os "macOS $(sw_vers -productVersion)"
  clash_status
  others_status
  ipv6_status
  tz_status
  lang_status
  line INFO location "cannot be read without an admin password: open-location and let the user look"
}

profiles() {
  local key=${1:-} rows
  browser "$key" >/dev/null || { echo "usage: mac.sh profiles chrome|edge|brave|firefox" >&2; return 2; }
  rows=$(profile_rows "$key")
  [ -n "$rows" ] || { echo "no profiles found"; return 0; }
  printf 'folder\tname\tlast used\tlanguages\n%s\n' "$rows"
}

fix_system() {
  local prompt="XXD: set the time zone to Los Angeles and turn IPv6 off" s tmp
  [ "${1:-}" = --prompt ] && prompt=${2:-$prompt}
  prompt=$(printf '%s' "$prompt" | tr -d '"\\')
  tmp=$(mktemp -t xxd-fix) || return 1
  {
    echo 'defaults write /Library/Preferences/com.apple.timezone.auto Active -bool false'
    echo "systemsetup -settimezone $WANT_TZ >/dev/null 2>&1"
    echo "readlink /etc/localtime | grep -q '/$WANT_TZ\$' || ln -sf /var/db/timezone/zoneinfo/$WANT_TZ /etc/localtime"
    while IFS= read -r s; do
      [ -n "$s" ] && printf 'networksetup -setv6LinkLocal %q\n' "$s"
    done <<EOF
$(active_services)
EOF
  } > "$tmp"
  if osascript -e "do shell script \"/bin/bash \" & quoted form of \"$tmp\" with administrator privileges with prompt \"$prompt\"" >/dev/null 2>&1; then
    rm -f "$tmp"; tz_status; ipv6_status
  else
    rm -f "$tmp"; line FAIL fix-system "password dialog cancelled, or a step failed; current state:"; tz_status; ipv6_status; return 1
  fi
}

fix_lang() {
  local key=${1:-} want=${2:-} nd name dir row d n v keep rest u
  nd=$(browser "$key") || { echo "usage: mac.sh fix-lang chrome|edge|brave|firefox [profile folder]" >&2; return 2; }
  name=${nd%%|*}; dir=${nd#*|}
  if pgrep -x "$name" >/dev/null || { [ "$key" = firefox ] && pgrep -x firefox >/dev/null; }; then
    line SKIP lang "$name is open: the user quits it (Command+Q), then run fix-lang again"; return 1
  fi
  if [ -z "$want" ]; then
    row=$(profile_rows "$key" | awk -F'\t' '$3=="last"' | head -1)
    [ -n "$row" ] || row=$(profile_rows "$key" | head -1)
  else
    row=$(profile_rows "$key" | awk -F'\t' -v w="$want" '$1==w || $2==w' | head -1)
  fi
  [ -n "$row" ] || { line FAIL lang "$name: profile not found (profiles $key)"; return 1; }
  d=$(printf '%s' "$row" | cut -f1); n=$(printf '%s' "$row" | cut -f2)
  keep=$(locale_tag)
  if [ "$key" = firefox ]; then
    u="$dir/$d/user.js"
    v=$(printf '%s' "$row" | cut -f4)
    rest=$(printf '%s' "${v:-$keep}" | tr -d ' ' | tr ',' '\n' | grep -Eiv '^en(-|$)' | paste -sd, - | sed 's/,/, /g')
    if [ -f "$u" ]; then
      [ -e "$u.xxd-backup" ] || cp -p "$u" "$u.xxd-backup"
      grep -v '"intl.accept_languages"' "$u" > "$u.tmp"; mv "$u.tmp" "$u"
    fi
    echo "user_pref(\"intl.accept_languages\", \"en-US, en${rest:+, $rest}\");" >> "$u"
    line DONE lang "$name, profile \"$n\": en-US, en${rest:+, $rest}"
    return 0
  fi
  [ -e "$dir/$d/Preferences.xxd-backup" ] || cp -p "$dir/$d/Preferences" "$dir/$d/Preferences.xxd-backup" || return 1
  if v=$(osascript -l JavaScript "$HERE/chrome-lang.js" write "$dir/$d/Preferences" "$keep" 2>&1); then
    line DONE lang "$name, profile \"$n\": $v (backup: Preferences.xxd-backup)"
  else
    line FAIL lang "$name, profile \"$n\": $v"; return 1
  fi
}

case "${1:-status}" in
  status) status ;;
  profiles) profiles "${2:-}" ;;
  fix-system) shift; fix_system "$@" ;;
  fix-lang) fix_lang "${2:-}" "${3:-}" ;;
  prepare-clash) shift; prepare_clash "$@" ;;
  reset-clash) reset_clash ;;
  reset-worker) reset_worker >/dev/null 2>&1 ;;
  reset-result) reset_result ;;
  open-location) open "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices" ;;
  open-clash) open -a "Clash Verge" ;;
  *) echo "usage: mac.sh status | profiles <browser> | fix-system [--prompt TEXT] | fix-lang <browser> [profile] | prepare-clash [file] | reset-clash | reset-result | open-location | open-clash" >&2; exit 2 ;;
esac
