#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
SDK=/usr/lib/android-sdk/platforms/android-23/android.jar
OUT=build; rm -rf $OUT; mkdir -p $OUT/gen $OUT/classes $OUT/assets/www
cp -r web/. $OUT/assets/www/
aapt package -f -m -J $OUT/gen -M android/AndroidManifest.xml -S android/res -I $SDK -F $OUT/res.apk -A $OUT/assets
javac -nowarn -source 8 -target 8 -encoding UTF-8 -bootclasspath $SDK -classpath $SDK -d $OUT/classes $(find android/src $OUT/gen -name '*.java') 2>&1 | grep -v "bootstrap\|warning: \[options\]" || true
ls $OUT/classes/com/wonjoong/travelagent/MainActivity.class >/dev/null
dalvik-exchange --dex --output=$OUT/classes.dex $OUT/classes
cp $OUT/res.apk $OUT/unsigned.apk
(cd $OUT && zip -q -j unsigned.apk classes.dex)
zipalign -f 4 $OUT/unsigned.apk $OUT/aligned.apk
KS=${KEYSTORE:-keystore/release.jks}
apksigner sign --ks "$KS" --ks-pass pass:${KS_PASS:-travelagent} --out $OUT/travel-agent.apk $OUT/aligned.apk
apksigner verify $OUT/travel-agent.apk && ls -la $OUT/travel-agent.apk
# RELEASE=1 이면 앱 자동 업데이트용으로 게시: releases/ 에 넣고 version.json 에 sha256·크기 기록.
# (main 에 push 하면 Pages 의 version.json 이 바뀌고, 앱이 와이파이에서 받아 검증 후 설치를 권한다)
if [ "${RELEASE:-}" = "1" ]; then
  NAME=$(grep -o 'versionName="[^"]*"' android/AndroidManifest.xml | cut -d'"' -f2)
  mkdir -p releases
  find releases -name 'travel-agent-*.apk' ! -name "travel-agent-$NAME.apk" -delete
  cp $OUT/travel-agent.apk "releases/travel-agent-$NAME.apk"
  python3 - "$NAME" <<'PY'
import hashlib, json, os, sys
name = sys.argv[1]; f = f'releases/travel-agent-{name}.apk'
v = json.load(open('web/version.json', encoding='utf-8'))
assert v['apk']['versionName'] == name, 'version.json apk 버전이 매니페스트와 다름: bump.py --apk 먼저'
v['apk']['sha256'] = hashlib.sha256(open(f, 'rb').read()).hexdigest()
v['apk']['size'] = os.path.getsize(f)
json.dump(v, open('web/version.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('released', f, v['apk']['sha256'][:12])
PY
fi
