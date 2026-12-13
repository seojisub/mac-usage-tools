#!/bin/bash
LANGX=$(defaults read -g AppleLanguages 2>/dev/null | sed -n 2p | grep -q "ko" && echo ko || echo en)
say(){ if [ "$LANGX" = ko ]; then echo "$1"; else echo "$2"; fi; }
# 상시 기록기 설치 — 1분마다 '마지막 입력 후 경과 초'만 기록합니다(앱 이름·화면·키 입력 내용은 기록하지 않음).
DIR="$HOME/Library/Application Support/MacUsage"; mkdir -p "$DIR"
cat > "$DIR/log_idle.sh" <<'SH'
#!/bin/bash
idle=$(ioreg -c IOHIDSystem | awk '/HIDIdleTime/ {print int($NF/1000000000); exit}')
echo "$(date +%s) ${idle:-0}" >> "$HOME/Library/Application Support/MacUsage/activity.log"
SH
chmod +x "$DIR/log_idle.sh"
OLD="$HOME/Library/LaunchAgents/kr.seojisub.macusage.plist"; [ -f "$OLD" ] && { launchctl unload "$OLD" 2>/dev/null; rm -f "$OLD"; }
PL="$HOME/Library/LaunchAgents/io.github.seojisub.macusage.plist"; mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PL" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>io.github.seojisub.macusage</string>
<key>ProgramArguments</key><array><string>/bin/bash</string><string>$DIR/log_idle.sh</string></array>
<key>StartInterval</key><integer>60</integer>
<key>RunAtLoad</key><true/>
</dict></plist>
PLIST
launchctl unload "$PL" 2>/dev/null; launchctl load "$PL"
say "상시 기록기를 설치했어요. 1분마다 기록이 쌓입니다." "Activity logger installed. It records once a minute."
say "기록 위치: $DIR/activity.log" "Log file: $DIR/activity.log"
