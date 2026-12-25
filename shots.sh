#!/bin/bash
# проверка на виртуальном телефоне: без интернета, с касаниями
export PATH=$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH; mkdir -p shots
adb install -r Timur-i-Zhanna.apk; adb shell svc wifi disable; adb shell svc data disable; sleep 3
adb logcat -c; s(){ adb exec-out screencap -p > shots/$1.png; }
adb shell am start -W -n kz.lovegames.timurzhanna/.Main; sleep 15; s 1_lobby
W=$(python3 -c "import struct;d=open('shots/1_lobby.png','rb').read(24);print(*struct.unpack('>II',d[16:24]))"); echo "screen $W"; set -- $W
python3 - <<'P'
P
for y in 30 36 42 48; do adb shell input tap $(($1/2)) $(($2*y/100)); sleep 2; if adb logcat -d | grep -q XX; then :; fi; done; sleep 12; s 2_ch1
for y in 55 60; do adb shell input tap $(($1/2)) $(($2*y/100)); sleep 1; done; sleep 12; s 3_play
for i in 1 2 3 4 5; do adb shell input tap $(($1/2)) $(($2*85/100)); sleep 2; done; s 4_play
adb shell input keyevent 4; sleep 7; s 5_back
adb logcat -d | grep -iE "chromium|AndroidRuntime|kz.lovegames" | tail -60 > shots/log.txt; adb shell dumpsys package kz.lovegames.timurzhanna | grep -E "versionName|targetSdk" 
