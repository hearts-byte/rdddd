#!/bin/bash
set -e
repo=$PWD
mkdir -p /tmp/w && cd /tmp/w
echo "== تنزيل الأدوات =="
wget -qO jdk.tgz https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse
mkdir -p jdk && tar xzf jdk.tgz -C jdk --strip-components=1
export JAVA_HOME=/tmp/w/jdk
wget -qO g.zip https://services.gradle.org/distributions/gradle-8.9-bin.zip && unzip -qo g.zip
wget -qO c.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip && unzip -qo c.zip
export ANDROID_HOME=/tmp/w/sdk
yes | cmdline-tools/bin/sdkmanager --sdk_root=$ANDROID_HOME --licenses >/dev/null || true
echo "== كتابة المشروع =="
pip install -q pyyaml
rm -rf p && mkdir p && cd p
python3 -c "import yaml,sys;print(yaml.safe_load(open(sys.argv[1]))['jobs']['apk']['steps'][2]['run'])" "$repo/.github/workflows/build.yml" > write.sh
bash write.sh
echo "== البناء =="
/tmp/w/gradle-8.9/bin/gradle :app:assembleDebug
cp app/build/outputs/apk/debug/app-debug.apk "$repo/reply.apk"
cd "$repo"
gh release create v$(date +%s) reply.apk -t reply -n apk
