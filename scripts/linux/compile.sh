#!/bin/bash
set -eo pipefail

APP=$(pwd)
mkdir -p $APP/build /tmp/ninja

VERSION=$(basename $(curl -sILo /dev/null -w '%{url_effective}' https://github.com/ninja-build/ninja/releases/latest))
curl -sSL https://github.com/ninja-build/ninja/archive/refs/tags/$VERSION.tar.gz | tar xz --strip-components=1 -C /tmp/ninja

TOOLCHAINS=(
  'x86_64-linux-gnu'
  'x86_64-linux-musl'
  'aarch64-linux-gnu'
  'aarch64-linux-musl'
  'arm-linux-gnueabi'
  'arm-linux-musleabi'
  'riscv64-linux-gnu'
  'riscv64-linux-musl'
)

for toolchain in "${TOOLCHAINS[@]}"; do
{
  echo $VERSION
  export CXX=/opt/$toolchain/bin/$toolchain-g++

  LINKER_FLAGS=$([[ $toolchain == *musl* ]] && echo '-static' || true)

  cd /tmp/ninja && rm -rf build
  cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=build/install \
    -DCMAKE_INSTALL_BINDIR='.' \
    -DCMAKE_EXE_LINKER_FLAGS="-static-libstdc++ -static-libgcc $LINKER_FLAGS" \
    -DBUILD_TESTING=OFF
  cmake --build build -j$(nproc)
  cmake --install build --strip

  cd build/install && tar czf $APP/build/ninja-$toolchain.tar.gz ninja
} 2>&1 | tee $APP/build/ninja-$toolchain.txt
done
