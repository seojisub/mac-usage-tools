#!/bin/bash
LANGX=$(defaults read -g AppleLanguages 2>/dev/null | sed -n 2p | grep -q "ko" && echo ko || echo en)
say(){ if [ "$LANGX" = ko ]; then echo "$1"; else echo "$2"; fi; }
# 맥 사용시간 수집기 — 더블클릭하면 이 Mac의 사용 기록을 모아 대시보드를 엽니다.
# 관리자 암호·외부 전송 없음. 결과는 이 파일이 있는 폴더의 data/<컴퓨터이름>/ 에 저장됩니다.
cd "$(dirname "$0")"
HOST=$(scutil --get ComputerName 2>/dev/null || hostname)
SAFE=$(echo "$HOST" | tr ' /' '__')
FINAL="data/$SAFE"; OUT="$(mktemp -d -t macusage_out)"
say "[$HOST] 사용 기록 모으는 중..." "[$HOST] Collecting usage records..."

# 1) 잠자기·깨우기·화면 켜짐/꺼짐 기록 (pmset 로그, 보통 최근 몇 주)
say " - 전원 기록 읽는 중(1분 정도 걸려요)" " - Reading the power log (about a minute)"
TMP="$(mktemp -t macusage)"
pmset -g log > "$TMP" 2>/dev/null
LC_ALL=C awk '/^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9] / && ($4 ~ /^(Sleep|Wake|DarkWake|Start|Shutdown|ShutdownCause)$/ || /Display is turned/) { print substr($0,1,160) }' "$TMP" > "$OUT/pmset.txt"
rm -f "$TMP"
N=$(wc -l < "$OUT/pmset.txt" | tr -d ' '); say " - 전원 기록 ${N}줄" " - ${N} power-log lines"
# 2) 재시동·종료 기록
last reboot shutdown 2>/dev/null | head -200 > "$OUT/last.txt"
# 3) 현재 부팅 시각
sysctl -n kern.boottime > "$OUT/boottime.txt" 2>/dev/null
date "+%Y-%m-%d %H:%M:%S %z" > "$OUT/collected_at.txt"
# 4) 기기 정보 (일련번호 제외)
{ sw_vers; system_profiler SPHardwareDataType 2>/dev/null | grep -E "Model Name|Model Identifier|Chip|Memory|모델 이름|모델 식별자|칩|메모리"; } > "$OUT/device.txt"
# 5) 배터리 (맥북만)
ioreg -rn AppleSmartBattery 2>/dev/null | grep -E '"(CycleCount|DesignCapacity|AppleRawMaxCapacity|NominalChargeCapacity|DesignCycleCount9C)" =' > "$OUT/battery.txt"
# 6) SSD 누적 사용시간 (smartmontools가 설치돼 있을 때만)
SC=$(command -v smartctl || ls /opt/homebrew/bin/smartctl /opt/homebrew/sbin/smartctl /usr/local/bin/smartctl /usr/local/sbin/smartctl 2>/dev/null | head -1)
if [ -n "$SC" ]; then "$SC" -a disk0 > "$OUT/smart.txt" 2>&1; else echo "NOT_INSTALLED" > "$OUT/smart.txt"; fi
diskutil info disk0 2>/dev/null | grep -E "SMART|Device / Media Name|Disk Size|디스크 크기" > "$OUT/disk.txt"
# 7) 상시 기록기(설치한 경우)의 활동 로그
[ -f "$HOME/Library/Application Support/MacUsage/activity.log" ] && tail -200000 "$HOME/Library/Application Support/MacUsage/activity.log" > "$OUT/activity.txt" || : > "$OUT/activity.txt"

# 대시보드용 데이터 파일 만들기 (base64로 감싸 그대로 전달)
b64() { base64 < "$1" | tr -d '\n'; }
{
  echo "window.MAC_DATA = window.MAC_DATA || {};"
  printf 'window.MAC_DATA[%s] = {' "\"$SAFE\""
  printf 'host:"%s",' "$(echo "$HOST" | sed 's/"/ /g')"
  for k in pmset last boottime collected_at device battery smart disk activity; do printf '%s:"%s",' "$k" "$(b64 "$OUT/$k.txt")"; done
  echo '};'
} > "$OUT/data.js"
# 원드라이브 폴더로 한 번에 복사(동기화와 부딪히지 않게)
mkdir -p "$FINAL"; cp -f "$OUT"/*.txt "$OUT/data.js" "$FINAL"/ ; rm -rf "$OUT"
# 컴퓨터 목록 갱신
LT="$(mktemp -t macusage_list)"; { echo "window.MAC_LIST = ["; for d in data/*/; do n=$(basename "$d"); [ -f "$d/data.js" ] && echo "\"$n\","; done; echo "];"; } > "$LT"; cp -f "$LT" data/list.js; rm -f "$LT"
say "완료. 대시보드를 엽니다." "Done. Opening the dashboard."
open "mac_usage_dashboard.html"
