#!/bin/bash
LANGX=$(defaults read -g AppleLanguages 2>/dev/null | sed -n 2p | grep -q "ko" && echo ko || echo en)
say(){ if [ "$LANGX" = ko ]; then echo "$1"; else echo "$2"; fi; }
OLD="$HOME/Library/LaunchAgents/kr.seojisub.macusage.plist"; [ -f "$OLD" ] && { launchctl unload "$OLD" 2>/dev/null; rm -f "$OLD"; }
PL="$HOME/Library/LaunchAgents/io.github.seojisub.macusage.plist"
launchctl unload "$PL" 2>/dev/null; rm -f "$PL"
say "상시 기록기를 껐어요. 지금까지 쌓인 기록은 ~/Library/Application Support/MacUsage/ 에 남아 있어요(필요 없으면 직접 지우세요)." "Activity logger removed. Existing records stay in ~/Library/Application Support/MacUsage/ (delete them yourself if not needed)."
