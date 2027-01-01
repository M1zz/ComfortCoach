#!/bin/bash
# 스토어 그림에 쓸 원본 화면을 찍는다. 시뮬레이터는 새로 만들고 끝나면 지운다.
# 사용법: scripts/take_screenshots.sh <ComfortCoach.app 경로> [기기] [언어]   (디버그 빌드, 예: … ipad ko)
set -u
APP=$1; ROOT=$(cd "$(dirname "$0")/.." && pwd); B=com.leeo.comfortcoach
RT=com.apple.CoreSimulator.SimRuntime.iOS-27-0; T=com.apple.CoreSimulator.SimDeviceType; missed=0; ID=
trap '[ -n "$ID" ] && { xcrun simctl shutdown $ID; xcrun simctl delete $ID; } 2>/dev/null' EXIT
open_app() { xcrun simctl launch --terminate-running-process $ID $B -AppleLanguages "($L)" "$@" >/dev/null; sleep 7; }
shot() { f=$ROOT/docs/screenshots/raw/$D/$L/$1.png; shift; rm -f "$f"; open_app "$@"; xcrun simctl io $ID screenshot "$f" 2>/dev/null; [ -s "$f" ] || { echo "못 찍음: $f"; missed=1; }; }
for D in ${2:-iphone ipad}; do
  [ $D = iphone ] && DT=$T.iPhone-17-Pro-Max || DT=$T.iPad-Pro-13-inch-M5-12GB
  ID=$(xcrun simctl create comfort-shots-$D $DT $RT) || exit 1
  for L in ${3:-ko en}; do
    # 아이패드 상태 막대에는 날짜가 나온다. 기기 언어까지 맞춘다.
    xcrun simctl bootstatus $ID -b >/dev/null
    xcrun simctl spawn $ID defaults write -g AppleLanguages -array $L
    xcrun simctl spawn $ID defaults write -g AppleLocale $([ $L = ko ] && echo ko_KR || echo en_US)
    xcrun simctl shutdown $ID; xcrun simctl bootstatus $ID -b >/dev/null
    xcrun simctl status_bar $ID override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularMode active --cellularBars 4
    mkdir -p "$ROOT/docs/screenshots/raw/$D/$L"
    xcrun simctl uninstall $ID $B 2>/dev/null; xcrun simctl install $ID "$APP"
    if [ $L = ko ]; then
      HURT="울지 마. 괜찮아질 거야. 그냥 옆에 있을게."
      PAST=("failure-exam|힘내. 다음엔 잘될 거야." "loss-miscarried-plan|힘들겠다. 그래도 다른 길이 있을 거야." "loss-parent|많이 힘드셨겠어요. 지금은 어떠세요?" "loss-pet|13년이면 가족인데. 마지막이 아팠던 게 계속 남는구나. 그 장면이 자꾸 떠올라?")
    else
      HURT="Don't cry. It'll be okay. I'm here for you."
      PAST=("failure-exam|Stay strong. You'll do better next time." "loss-miscarried-plan|That sounds so hard. But everything happens for a reason." "loss-parent|That sounds really hard. How are you feeling today?" "loss-pet|Thirteen years. She was family. It sounds like those last days keep coming back to you. Do you want to tell me about her?")
    fi
    shot practice -case loss-pet
    shot cases -tab 1
    for p in "${PAST[@]}"; do open_app -case "${p%%|*}" -answer "${p#*|}"; done
    shot history -tab 2
    shot feedback -case loss-pet -answer "$HURT"
    shot words -case loss-pet -answer "$HURT" -words 1
  done
  xcrun simctl shutdown $ID; xcrun simctl delete $ID; ID=
done
exit $missed
