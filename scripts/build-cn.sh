#!/usr/bin/env bash
# 口袋NT：在 PocketNT 之上做的自有品牌构建。
#   应用名 口袋NT、包名 com.zooluis.pocketnt（可与官方版共存）、版本号 0.2.5-cn1。
# 用法：
#   ./scripts/build-cn.sh                 # 出 build-apk/PocketNT.apk（包名 com.zooluis.pocketnt）
#   POCKETNT_RELEASE=1 ./scripts/build-cn.sh
#   POCKETNT_CN_NAME=「随便什么」 POCKETNT_APP_ID=com.example.x ./scripts/build-cn.sh
# 依赖与上游一致：JDK 21、build-tools 36、platforms android-37、NDK 29、zig 0.17。
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

NAME="${POCKETNT_CN_NAME:-口袋NT}"
ID="${POCKETNT_APP_ID:-com.zooluis.pocketnt}"
VER="${POCKETNT_CN_VERSION:-0.2.5-cn1}"

python3 - "$NAME" "$VER" <<'PY'
import re, sys, pathlib
name, ver = sys.argv[1], sys.argv[2]
s = pathlib.Path("app/res/values/strings.xml")
t = s.read_text(encoding="utf-8")
t2, n = re.subn(r'(<string name="app_name"[^>]*>)[^<]*(</string>)', lambda m: m.group(1) + name + m.group(2), t)
s.write_text(t2, encoding="utf-8")
print(f"[cn] app_name -> {name} ({n} replacement)")

m = pathlib.Path("app/AndroidManifest.xml")
t = m.read_text(encoding="utf-8")
t2, n = re.subn(r'android:versionName="[^"]*"', f'android:versionName="{ver}"', t)
m.write_text(t2, encoding="utf-8")
print(f"[cn] versionName -> {ver} ({n} replacement)")
PY

echo "[cn] package ${ID}, app ${NAME}, version ${VER}"
POCKETNT_APP_ID="$ID" "$ROOT/scripts/build_apk.sh"
echo "[cn] done: $ROOT/build-apk/PocketNT.apk"
