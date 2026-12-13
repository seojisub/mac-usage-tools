#!/bin/bash
LANGX=$(defaults read -g AppleLanguages 2>/dev/null | sed -n 2p | grep -q "ko" && echo ko || echo en)
say(){ if [ "$LANGX" = ko ]; then echo "$1"; else echo "$2"; fi; }
# SSD 자체 기록 확인 — 더블클릭하면 이 Mac 내장 SSD의 SMART 기록을 읽어 대시보드를 엽니다.
# 외부로 보내는 것 없음. 일련번호는 저장하지 않습니다.
cd "$(dirname "$0")"
HOST=$(scutil --get ComputerName 2>/dev/null || hostname); SAFE=$(echo "$HOST" | tr ' /' '__')
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/local/sbin:$PATH"
SC=$(command -v smartctl)
if [ -z "$SC" ]; then
  say "SSD 기록을 읽는 도구(smartmontools)가 아직 없어요." "smartmontools (needed to read the SSD log) is not installed."
  if command -v brew >/dev/null; then
    if [ "$LANGX" = ko ]; then read -r -p "Homebrew로 smartmontools를 설치할까요? (y/n) " a; else read -r -p "Install smartmontools with Homebrew? (y/n) " a; fi
    if [ "$a" = "y" ] || [ "$a" = "Y" ]; then brew install smartmontools; SC=$(command -v smartctl); fi
  else
    say "Homebrew가 없어요. 같은 폴더의 install_smartmontools.command 를 실행해 설치해 주세요." "Homebrew not found. Run install_smartmontools.command in this folder to install."
  fi
fi
say "[$HOST] SSD 기록 읽는 중..." "[$HOST] Reading the SSD log..."
W="$(mktemp -d -t ssdcheck)"
# macOS 기본 정보(도구 없이도 볼 수 있는 것)
system_profiler SPNVMeDataType 2>/dev/null | grep -vE "Serial|일련" > "$W/basic.txt"
if [ -n "$SC" ]; then "$SC" -a -j disk0 > "$W/raw.json" 2>/dev/null; else echo '{}' > "$W/raw.json"; say " - smartmontools가 없어 기본 정보만 보여 줘요." " - smartmontools not found; showing basic info only."; fi
# 일련번호 지우기
LC_ALL=C sed -E 's/"serial_number": *"[^"]*"/"serial_number": ""/; s/"(eui64|wwn)": *\{[^}]*\}/"\1": {}/' "$W/raw.json" > "$W/smart.json"
date "+%Y-%m-%d %H:%M:%S %z" > "$W/at.txt"
# 처음 설정한 날(.AppleSetupDone 생성일) / 홈 폴더 생성일
SETUP=$(stat -f "%SB" -t "%Y-%m-%d" /private/var/db/.AppleSetupDone 2>/dev/null)
HOMEB=$(stat -f "%SB" -t "%Y-%m-%d" "$HOME" 2>/dev/null)
F="data/$SAFE"; mkdir -p "$F"
# 기록 누적: 날짜, 전원시간, 쓰기단위, 읽기단위, 수명%, 전원횟수, 비정상종료
LINE=$(LC_ALL=C awk -v d="$(cat "$W/at.txt")" '
 function g(k,  r){ if(match(all,"\""k"\": *[0-9]+")){ r=substr(all,RSTART,RLENGTH); gsub(/[^0-9]/,"",r); return r } return "" }
 {all=all" "$0} END{print d"|"g("power_on_hours")"|"g("data_units_written")"|"g("data_units_read")"|"g("percentage_used")"|"g("power_cycles")"|"g("unsafe_shutdowns")}' "$W/smart.json")
[ -f "$F/history.txt" ] && cp "$F/history.txt" "$W/history.txt" || : > "$W/history.txt"
[ -n "$SC" ] && echo "$LINE" >> "$W/history.txt"
b64() { base64 < "$1" | tr -d '\n'; }
{ echo "window.SSD = window.SSD || {};"
  printf 'window.SSD["%s"] = {host:"%s", at:"%s", smart:"%s", history:"%s", basic:"%s", tool:%s, setup:"%s", homeb:"%s"};\n' "$SAFE" "$(echo "$HOST" | sed 's/"/ /g')" "$(cat "$W/at.txt")" "$(b64 "$W/smart.json")" "$(b64 "$W/history.txt")" "$(b64 "$W/basic.txt")" "$([ -n "$SC" ] && echo true || echo false)" "$SETUP" "$HOMEB"
} > "$W/data.js"
cp -f "$W/smart.json" "$W/history.txt" "$W/basic.txt" "$W/data.js" "$F"/
LT="$W/list.js"; { echo "window.SSD_LIST = ["; for d in data/*/; do [ -f "$d/data.js" ] && echo "\"$(basename "$d")\","; done; echo "];"; } > "$LT"; cp -f "$LT" data/list.js
rm -rf "$W"
say "완료. 대시보드를 엽니다." "Done. Opening the dashboard."
open "ssd_dashboard.html"
