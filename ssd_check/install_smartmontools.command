#!/bin/bash
LANGX=$(defaults read -g AppleLanguages 2>/dev/null | sed -n 2p | grep -q "ko" && echo ko || echo en)
say(){ if [ "$LANGX" = ko ]; then echo "$1"; else echo "$2"; fi; }
# smartmontools 공식 설치 파일(7.5)을 받아 macOS 설치 화면을 엽니다. 관리자 암호는 설치 화면에서 직접 입력하세요.
V=7.5; F="smartmontools-$V.dmg"; T="$(mktemp -d -t smartinst)"
say "smartmontools $V 내려받는 중..." "Downloading smartmontools $V..."
curl -fL --retry 3 -o "$T/$F" "https://sourceforge.net/projects/smartmontools/files/smartmontools/$V/$F/download" || { say "내려받기 실패" "Download failed"; exit 1; }
curl -fsL -o "$T/$F.md5" "https://sourceforge.net/projects/smartmontools/files/smartmontools/$V/$F.md5/download"
WANT=$(awk '{print $1}' "$T/$F.md5" 2>/dev/null); GOT=$(md5 -q "$T/$F")
if [ -n "$WANT" ] && [ "$WANT" != "$GOT" ]; then say "파일 검증 실패(MD5 불일치). 중단합니다." "Verification failed (MD5 mismatch). Stopping."; exit 1; fi
[ -n "$WANT" ] && say "파일 검증 통과(MD5 일치)" "Verified (MD5 matches)"
shasum -a 256 "$T/$F"
MNT=$(hdiutil attach -nobrowse "$T/$F" 2>&1 | tee /dev/stderr | grep -o '/Volumes/.*' | tail -1)
[ -z "$MNT" ] && { say "설치 이미지를 열지 못했어요." "Could not open the disk image."; exit 1; }
PKG=$(find "$MNT" -maxdepth 2 -name "*.pkg" | head -1)
[ -z "$PKG" ] && { say "설치 패키지를 찾지 못했어요: $MNT" "Installer package not found: $MNT"; exit 1; }
say "패키지: $PKG" "Package: $PKG"
pkgutil --check-signature "$PKG" | head -4
say "설치 화면을 엽니다. 안내에 따라 진행하고, 마지막에 관리자 암호를 입력하세요." "Opening the installer. Follow the steps and enter your admin password at the end."
open -W "$PKG"
hdiutil detach "$MNT" -quiet
if [ -x /usr/local/sbin/smartctl ] || command -v smartctl >/dev/null; then say "설치 완료: $(command -v smartctl || echo /usr/local/sbin/smartctl)" "Installed: $(command -v smartctl || echo /usr/local/sbin/smartctl)"; else say "smartctl을 찾지 못했어요. 설치가 끝났는지 확인해 주세요." "smartctl not found. Please check the installation finished."; fi
