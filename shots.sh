#!/bin/bash
# проверка на виртуальном телефоне: без интернета, с касаниями
export PATH=$ANDROID_HOME/platform-tools:$PATH; mkdir -p shots
adb shell settings put secure immersive_mode_confirmations confirmed
adb install -r Timur-i-Zhanna.apk; adb shell svc wifi disable; adb shell svc data disable; sleep 3
adb logcat -c; s(){ adb exec-out screencap -p > shots/$1.png; }; tap(){ adb shell input tap $((2400*$1/100)) $((1080*$2/100)); }
A=kz.lovegames.timurzhanna; adb shell am start -W -n $A/.Main; sleep 14; s 1_lobby
tap 50 43; sleep 12; s 2_ch1
tap 50 57; sleep 9; s 3_play; for i in 1 2 3 4; do tap 50 88; sleep 2; done; s 4_play
adb shell dumpsys window | grep -E 'mFrame=|frame=|mCurrentFocus' | sort -u | head -12
adb shell input swipe 300 850 420 850 1800; s 5_walk
adb shell input keyevent 4; sleep 7; s 6_back
adb shell am force-stop $A; adb shell am start -W -n $A/.Main; sleep 9; adb shell input swipe 1200 900 1200 100 300; adb shell input swipe 1200 900 1200 100 300; sleep 2; s 7_scroll
adb logcat -d | grep -E "AndroidRuntime|chromium.*CONSOLE|FATAL|ANR in" | grep -v "VM exit\|START\|Calling main" | tail -40 > shots/log.txt; echo "LOG LINES"; cat shots/log.txt
