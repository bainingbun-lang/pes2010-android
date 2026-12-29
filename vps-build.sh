#!/bin/bash
set -euo pipefail
cd ~/pes2010
[ -x ~/.cargo/bin/cargo ] || curl -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal
source ~/.cargo/env
rustup target add aarch64-linux-android
if [ ! -d android-ndk-r25c ]; then
    curl -sSfo ndk.zip https://dl.google.com/android/repository/android-ndk-r25c-linux.zip
    unzip -q ndk.zip && rm ndk.zip
fi
[ -d /usr/include/boost ] || { sudo apt-get update -qq && sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq libboost-dev; }
NDK=~/pes2010/android-ndk-r25c
T=$NDK/toolchains/llvm/prebuilt/linux-x86_64
export ANDROID_NDK=$NDK ANDROID_NDK_HOME=$NDK ANDROID_NDK_ROOT=$NDK ANDROID_NDK_LATEST_HOME=$NDK CMAKE_POLICY_VERSION_MINIMUM=3.5
export CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER=$T/bin/aarch64-linux-android24-clang
export CC_aarch64_linux_android=$T/bin/aarch64-linux-android24-clang
export CXX_aarch64_linux_android=$T/bin/aarch64-linux-android24-clang++
export AR_aarch64_linux_android=$T/bin/llvm-ar
export CARGO_NDK_SYSROOT_LIBS_PATH=$T/sysroot/usr/lib/aarch64-linux-android
cd HyperHLE-Reborn
mkdir -p vendor/boost target/aarch64-linux-android/release/deps
ln -sfn /usr/include/boost vendor/boost/boost
cargo build --release --lib --target aarch64-linux-android --no-default-features \
    --features touchHLE_openal_soft_wrapper/static,touchHLE_libxml2_wrapper/static,sdl2/bundled -j2
cp $CARGO_NDK_SYSROOT_LIBS_PATH/libc++_shared.so target/aarch64-linux-android/release/
echo BUILD_OK
