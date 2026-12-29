#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")" && pwd)
SRC=$ROOT/HyperHLE-Reborn
MAIN=$SRC/android/app/src/main
REL=${LIBS:-$ROOT/libs}
JAR=${ANDROID_JAR:-$HOME/space2/tools/android.jar}
IPA=${1:-}
: "${KS_PASS:?define KS_PASS con la contraseña del keystore (mínimo 6 caracteres)}"
export KS_PASS
OUT=$ROOT/out
rm -rf "$OUT" && mkdir -p "$OUT"/{classes,lib/arm64-v8a}

javac -nowarn --release 11 -cp "$JAR" -d "$OUT/classes" \
    "$MAIN"/java/org/libsdl/app/*.java "$MAIN"/java/org/touchhle/android/*.java
d8 --min-api 24 --lib "$JAR" --output "$OUT" $(find "$OUT/classes" -name '*.class')

cp "$REL/libtouchHLE.so" "$OUT/lib/arm64-v8a/"
cp "$REL/libSDL2.so" "$OUT/lib/arm64-v8a/"
cp "$REL/libc++_shared.so" "$OUT/lib/arm64-v8a/"
cp "$SRC"/android/app/jniLibs/arm64-v8a/*.so "$OUT/lib/arm64-v8a/"

aapt2 link --manifest "$ROOT/AndroidManifest.xml" -I "$JAR" -A "$MAIN/assets" -o "$OUT/base.apk"
python3 -I - "$OUT" "$IPA" <<'PY'
import os, sys, zipfile
out, ipa = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(f'{out}/base.apk', 'a', zipfile.ZIP_DEFLATED) as z:
    z.write(f'{out}/classes.dex', 'classes.dex')
    for name in sorted(os.listdir(f'{out}/lib/arm64-v8a')):
        z.write(f'{out}/lib/arm64-v8a/{name}', f'lib/arm64-v8a/{name}')
    if ipa:
        z.write(ipa, 'assets/pes2010.ipa', zipfile.ZIP_STORED)
PY
zipalign -f 4 "$OUT/base.apk" "$OUT/aligned.apk"
[ -f "$ROOT/key.jks" ] || keytool -genkeypair -keystore "$ROOT/key.jks" -storepass:env KS_PASS -keypass:env KS_PASS \
    -alias pes -keyalg RSA -validity 10000 -dname CN=pes2010
apksigner sign --ks "$ROOT/key.jks" --ks-pass env:KS_PASS --out "$ROOT/PES2010.apk" "$OUT/aligned.apk"
apksigner verify "$ROOT/PES2010.apk"
ls -lh "$ROOT/PES2010.apk"
[ -n "$IPA" ] || echo "AVISO: APK sin IPA (solo infraestructura)."
