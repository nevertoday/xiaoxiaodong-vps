#!/bin/bash
# Check and set this Mac up as a Los Angeles user for check.xiaoxiaodong.ai. Nothing here talks to the network.
# Only 'status verge' reads legacy Clash Verge settings.
#   status [verge]                  read-only report, one line per item
#   profiles <browser>              list a browser's profiles and their languages (chrome, edge, brave, firefox)
#   fix-system [--prompt TEXT]      time zone, automatic time zone, IPv6 on the networks in use (one admin password dialog)
#   fix-lang <browser> [profile]    English first in one profile (default: the last used one); the browser must be closed
#   open-location | open-clash      open the Location Services pane / Clash Verge
set -u

HERE=$(cd "$(dirname "$0")" && pwd)
WANT_TZ=America/Los_Angeles
VERGE="$HOME/Library/Application Support/io.github.clash-verge-rev.clash-verge-rev"
SUPPORT="$HOME/Library/Application Support"
FIREFOX="$SUPPORT/Firefox"
# List local clients so users can check for overlapping routes.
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
  if [ -n "$proxy" ]; then line INFO other-proxy "running: $proxy"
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

# --- The login-info file xiaoxiaodong-vps saved: only its host is compared, the address is never printed ---

sub_files() {
  local f
  for f in "$HOME"/Desktop/我的服务器-*-订阅和账号.md "$HOME"/Desktop/my-server-*-subscriptions-and-accounts*.md \
           "$HOME"/我的服务器-*-订阅和账号.md "$HOME"/my-server-*-subscriptions-and-accounts*.md; do
    [ -f "$f" ] && printf '%s\n' "$f"
  done
}

# The Clash subscription in the login-info file. Read here and passed on, never printed.
sub_url() {
  grep -F -e '| OpenClash / Mihomo (Clash YAML) |' -e '| Clash Verge Rev / OpenClash / Mihomo |' "$1" 2>/dev/null | head -1 | sed -n 's/.*`\(https\{0,1\}:[^`]*\)`.*/\1/p'
}

# --- Commands ---------------------------------------------------------------

status() {
  line INFO os "macOS $(sw_vers -productVersion)"
  if [ "${1:-}" = verge ]; then
    clash_status
  elif pgrep -x clash-verge >/dev/null; then
    line INFO clash-verge "running: check for overlap with the router or other clients"
  fi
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
  status) status "${2:-}" ;;
  profiles) profiles "${2:-}" ;;
  fix-system) shift; fix_system "$@" ;;
  fix-lang) fix_lang "${2:-}" "${3:-}" ;;
  open-location) open "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices" ;;
  open-clash) open -a "Clash Verge" ;;
  *) echo "usage: mac.sh status [verge] | profiles <browser> | fix-system [--prompt TEXT] | fix-lang <browser> [profile] | open-location | open-clash" >&2; exit 2 ;;
esac
