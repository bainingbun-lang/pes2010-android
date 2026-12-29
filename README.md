# PES 2010 (iOS) en Android

Parche sobre HyperHLE-Reborn para arrancar directamente tu copia de PES 2010 de iOS en Android (arm64, Android 7 o posterior). **No incluye el juego**: necesitas tu propio IPA descifrado.

## APK desde GitHub Actions

1. Actions → **APK** → *Run workflow* (también se ejecuta al subir cambios a `main`).
2. Descarga `PES2010-sin-juego.apk` de la Release `apk` e instálalo.
3. Abre la app y elige tu IPA en el selector; la app lo copia y arranca el juego. Solo lo pide la primera vez.

Sin los secretos `KEYSTORE_B64` (keystore en base64, alias `pes`) y `KS_PASS`, cada ejecución firma con una clave nueva: hay que desinstalar la versión anterior antes de instalar.

## Compilar a mano

Requisitos: Linux x86_64, JDK 11 o posterior, Python 3, `android.jar` y `aapt2`, `d8`, `zipalign`, `apksigner` en el `PATH`.

```bash
mkdir -p ~/pes2010 && cd ~/pes2010
git clone https://github.com/KlugKlugTG/HyperHLE-Reborn
cd HyperHLE-Reborn
git checkout 016eae5b338a5a8b5a1ca0c196b906db4324b2df
git submodule update --init --recursive
git apply /ruta/a/este-repo/pes2010.patch
bash /ruta/a/este-repo/vps-build.sh

cd /ruta/a/este-repo
mkdir -p libs
cp ~/pes2010/HyperHLE-Reborn/target/aarch64-linux-android/release/{libtouchHLE,libSDL2,libc++_shared}.so libs/
ln -s ~/pes2010/HyperHLE-Reborn HyperHLE-Reborn
KS_PASS=tu_contraseña ANDROID_JAR=/ruta/android.jar bash build-apk.sh /ruta/juego.ipa
```

Con la ruta del IPA, el juego queda dentro del APK; sin ella, la app lo pide al abrirse.

## Archivos

| Archivo | Para qué |
|---|---|
| `pes2010.patch` | Selector de IPA, arranque directo y ajuste para Termux |
| `AndroidManifest.xml` | Manifiesto de la app |
| `vps-build.sh` | Compila el núcleo en Linux x86_64 |
| `build-core.sh` | Compila el núcleo en Termux |
| `build-apk.sh` | Empaqueta y firma el APK |
| `.github/workflows/apk.yml` | Compila el APK en un runner |

## Estado

- Compilación en VPS Linux x86_64: funcionó.
- Compilación en Termux: pendiente.

## Créditos y licencia

[HyperHLE-Reborn](https://github.com/KlugKlugTG/HyperHLE-Reborn), fork de [HyperHLE](https://github.com/HyperHLE/HyperHLE), basado en [touchHLE](https://github.com/touchHLE/touchHLE). El parche se distribuye bajo MPL-2.0 (ver `LICENSE`); las dependencias conservan sus licencias. PES 2010 es propiedad de Konami.
Si vas a distribuir el codigo o apk, Por favor dame créditos.
