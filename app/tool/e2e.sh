#!/usr/bin/env bash
# Roda o teste E2E (integration_test) num PC com pouca RAM, UM processo pesado por vez:
#   1. desliga o emulador  2. compila o APK de teste  3. desliga o Gradle
#   4. liga o emulador com teto de memória  5. instala, roda e lê o resultado no logcat
# Pré-requisito: API rodando (cd backend && npm run dev). Uso: tool/e2e.sh
set -u
cd "$(dirname "$0")/.."
export JAVA_HOME=$HOME/development/jdk-21 ANDROID_HOME=$HOME/Android/Sdk
export PATH=$JAVA_HOME/bin:$HOME/development/flutter/bin:$ANDROID_HOME/platform-tools:$PATH
AVD=cofre_leve
PKG=br.upf.cofre.cofre_mobile
LOG=${TMPDIR:-/tmp}/cofre-emu.log

curl -sf localhost:3000/ >/dev/null || { echo "API fora do ar: cd backend && npm run dev"; exit 1; }

echo "1/5 desligando emulador"
adb emu kill >/dev/null 2>&1
while pgrep -x qemu-system-x86 >/dev/null; do sleep 1; done  # nome truncado em 15 chars

echo "2/5 compilando APK de teste"
flutter build apk --debug -t integration_test/fluxo_completo_test.dart \
  --dart-define=API_URL=http://10.0.2.2:3000 2>&1 | tail -1 || exit 1

echo "3/5 desligando Gradle"
(cd android && ./gradlew --stop >/dev/null 2>&1); pkill -f KotlinCompileDaemon

echo "4/5 ligando emulador (teto 2,5 GB)"
QT_QPA_PLATFORM=xcb systemd-run --user --scope -q -p MemoryMax=2500M -p MemorySwapMax=500M \
  "$ANDROID_HOME/emulator/emulator" -avd $AVD -no-snapshot -no-audio -no-boot-anim -gpu host >"$LOG" 2>&1 &
adb wait-for-device
until [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do sleep 2; done

echo "5/5 rodando teste"
adb install -r build/app/outputs/flutter-apk/app-debug.apk >/dev/null
adb logcat -c
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
for _ in $(seq 1 100); do
  adb logcat -d -s flutter:I | grep -qE "All tests passed|Some tests failed" && break; sleep 3
done
adb logcat -d -s flutter:I | sed 's/^.* I flutter : //' > "${TMPDIR:-/tmp}/cofre-e2e.log"
if grep -q "All tests passed" "${TMPDIR:-/tmp}/cofre-e2e.log"; then
  echo "✅ E2E passou"
else
  echo "❌ E2E falhou — log completo em ${TMPDIR:-/tmp}/cofre-e2e.log"
  grep -A14 "EXCEPTION CAUGHT" "${TMPDIR:-/tmp}/cofre-e2e.log" | head -20
  exit 1
fi
