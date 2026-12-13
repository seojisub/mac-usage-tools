# Mac Usage Tools

**[한국어](#한국어) · [English](#english)**

Double-click tools that show how much a Mac has been used — from macOS's own logs and the SSD's lifetime counters. No app install, no account, nothing leaves your Mac.

---

## 한국어

맥이 얼마나 쓰였는지 macOS 기록과 SSD 자체 기록으로 보여 주는 더블클릭 도구예요. 설치형 앱이 아니고, 데이터는 내 맥 밖으로 나가지 않아요. 대시보드는 한국어/English 전환이 됩니다.

### 1. 맥 사용시간 (`mac_usage/`)
| 파일 | 하는 일 |
|---|---|
| `collect_mac_usage.command` | 전원 기록(`pmset -g log`), 재시동 기록, 배터리·SSD 정보를 모아 대시보드를 열어요 |
| `mac_usage_dashboard.html` | 오늘·최근 7일 사용시간, 날짜별 막대, 시간대별 타임라인 |
| `install_activity_logger.command` | (선택) 1분마다 키보드·마우스 입력 여부만 기록해 '실제 사용' 시간을 셉니다 |
| `uninstall_activity_logger.command` | 상시 기록기 끄기 |

- **화면 켜짐**: 디스플레이 켜짐~꺼짐 구간. macOS가 보통 최근 1~2주만 남겨요.
- **실제 사용**: 상시 기록기를 설치한 뒤부터, 5분 안에 입력이 있던 분만 셉니다.
- 여러 맥에서 실행하면 기기별 탭으로 함께 보여요.

### 2. SSD 자체 기록 (`ssd_check/`)
| 파일 | 하는 일 |
|---|---|
| `install_smartmontools.command` | smartmontools 공식 설치 파일을 받아 MD5 검증 후 설치 화면을 열어요(관리자 암호는 직접 입력) |
| `ssd_check.command` | SSD의 S.M.A.R.T. 기록(누적 전원 시간·켜진 횟수·쓰기/읽기량·수명 사용률)을 읽어 대시보드를 열어요 |
| `ssd_dashboard.html` | 수명·누적 사용량 카드, 실행할 때마다 쌓이는 변화 기록 |

- **처음 쓴 날**은 macOS 첫 설정 시각(`/private/var/db/.AppleSetupDone`)으로 자동 표시하고, 직접 고칠 수도 있어요.
- 일련번호 등 기기 식별 정보는 저장하지 않아요.

### 사용법
1. 이 저장소를 내려받아(Code → Download ZIP) 압축을 풉니다.
2. `.command` 파일을 더블클릭. 처음엔 macOS가 막을 수 있어요 → **우클릭 › 열기**, 또는 터미널에서 `xattr -dr com.apple.quarantine <폴더>`.
3. 결과는 같은 폴더의 `data/`에 쌓여요(저장소에는 올라가지 않음).

---

## English

Double-click tools for macOS. Dashboards switch between Korean and English.

### 1. Mac usage (`mac_usage/`)
- `collect_mac_usage.command` — reads the power log (`pmset -g log`), restarts, battery and SSD info, then opens the dashboard.
- `mac_usage_dashboard.html` — today / 7-day averages, daily bars, time-of-day timeline. Multiple Macs show as tabs.
- `install_activity_logger.command` *(optional)* — a LaunchAgent that records, once a minute, only whether there was keyboard/mouse input in the last 5 minutes, for true "active use".
- `uninstall_activity_logger.command` — removes it.

macOS keeps only about 1–2 weeks of display events, so history before that is empty.

### 2. SSD self-record (`ssd_check/`)
- `install_smartmontools.command` — downloads the official smartmontools package, verifies MD5, and opens the installer (you type the admin password).
- `ssd_check.command` — reads S.M.A.R.T. (power-on hours, power cycles, data written/read, percentage used) and opens the dashboard. Each run adds a history row.
- **First-use date** defaults to the macOS first-setup time (`/private/var/db/.AppleSetupDone`) and can be edited.
- Serial numbers and other identifiers are stripped.

### Usage
1. Download (Code → Download ZIP) and unzip.
2. Double-click a `.command`. If Gatekeeper blocks it: **right-click › Open**, or `xattr -dr com.apple.quarantine <folder>`.
3. Results go to `data/` next to the scripts (git-ignored).

### Requirements
macOS 12+ (tested on macOS 27, Apple silicon). SSD tools need [smartmontools](https://www.smartmontools.org) (GPL-2.0), installed separately — not bundled.

## License
MIT
