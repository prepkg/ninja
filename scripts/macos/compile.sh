#!/bin/bash
set -eo pipefail

APP=$(pwd)
mkdir -p $APP/build /tmp/ninja

VERSION=$(basename $(curl -sILo /dev/null -w '%{url_effective}' https://github.com/ninja-build/ninja/releases/latest))
curl -sSL https://github.com/ninja-build/ninja/archive/refs/tags/$VERSION.tar.gz | tar xz --strip-components=1 -C /tmp/ninja

{
  echo $VERSION

  cd /tmp/ninja && rm -rf build
  cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=build/install \
    -DCMAKE_INSTALL_BINDIR='.' \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0 \
    -DBUILD_TESTING=OFF
  cmake --build build -j$(sysctl -n hw.logicalcpu)
  cmake --install build --strip

  cd build/install && tar czf $APP/build/ninja-aarch64-macos-clang.tar.gz ninja
} 2>&1 | tee $APP/build/ninja-aarch64-macos-clang.txt
