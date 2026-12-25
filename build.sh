#!/bin/bash
set -euo pipefail
SDK=${ANDROID_HOME:-$ANDROID_SDK_ROOT}; BT=$(ls -d $SDK/build-tools/3[4-9]* | sort -V | tail -1); PL=$(ls -d $SDK/platforms/android-3[4-9]* | sort -V | head -1)/android.jar; echo "$BT $PL"
mkdir -p out/cls out/dex assets/www
cp -r site/timur-zhanna-* assets/www/; cp -r font assets/www/font
python3 - <<'P'
import glob,re
for f in glob.glob('assets/www/timur-zhanna-*/index.html'):
    s=open(f,encoding='utf-8',newline='').read()
    s,a=re.subn(r'<link rel="preconnect" href="https://fonts\.googleapis\.com">','',s)
    s,n=re.subn(r'<link href="https://fonts\.googleapis\.com/css2[^>]*>','<link href="../font/font.css" rel="stylesheet">',s)
    assert n==1,(f,n); assert 'fonts.googleapis' not in s,f
    open(f,'w',encoding='utf-8',newline='').write(s)
print(len(glob.glob('assets/www/timur-zhanna-*/index.html')),'pages')
P
$BT/aapt2 compile --dir res -o out/res.zip
$BT/aapt2 link -I $PL --manifest AndroidManifest.xml -A assets -o out/base.apk out/res.zip
javac -encoding UTF-8 -source 11 -target 11 -classpath $PL -d out/cls $(find src -name '*.java')
$BT/d8 --release --min-api 24 --lib $PL --output out/dex $(find out/cls -name '*.class')
(cd out/dex && zip -q ../base.apk classes.dex)
$BT/zipalign -f 4 out/base.apk out/al.apk
echo "$KS_B64" | base64 -d > ks.p12
$BT/apksigner sign --ks ks.p12 --ks-type PKCS12 --ks-pass env:KS_PASS --out out/Timur-i-Zhanna.apk out/al.apk; rm ks.p12
$BT/apksigner verify --print-certs -v out/Timur-i-Zhanna.apk | grep -E "Verified|SHA-256 digest" ; $BT/aapt2 dump badging out/Timur-i-Zhanna.apk | head -6; ls -la out/*.apk
