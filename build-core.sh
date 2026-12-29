#!/data/data/com.termux/files/usr/bin/bash
set -o pipefail
ROOT=$(cd "$(dirname "$0")" && pwd)
cd "$ROOT/HyperHLE-Reborn"
export CMAKE_POLICY_VERSION_MINIMUM=3.5
NDKLIB=$PREFIX/opt/ndk-multilib/aarch64-linux-android/lib
export LDFLAGS="-L$NDKLIB" RUSTFLAGS="-L native=$NDKLIB"
export ANDROID_NDK_HOME=${ANDROID_NDK_HOME:-$HOME/fca-v3/fca/engine/compat/ndk} CARGO_NDK_SYSROOT_LIBS_PATH=$PREFIX/lib
cargo fetch -q
sed -i "s/ALooper_pollAll(/ALooper_pollOnce(/" "$HOME"/.cargo/git/checkouts/rust-sdl2-*/b67f98f/sdl2-sys/SDL/src/sensor/android/SDL_androidsensor.c
mkdir -p target/aarch64-linux-android/release/deps
cargo build --release --lib --target aarch64-linux-android --no-default-features \
    --features touchHLE_openal_soft_wrapper/static,touchHLE_libxml2_wrapper/static,sdl2/bundled -j3 > "$ROOT/build.log" 2>&1
rc=$?
grep -E "^error|^CMake Error|panicked at|Finished" -A10 "$ROOT/build.log" | head -40
exit $rc
