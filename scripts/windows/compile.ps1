$ErrorActionPreference = "Stop"

$APP=$PWD
mkdir -Force $APP\build, $APP\ninja | Out-Null

$VERSION=(curl -sILo NUL -w '%{url_effective}' https://github.com/ninja-build/ninja/releases/latest).Split('/')[-1]
cmd /c "curl -sSL https://github.com/ninja-build/ninja/archive/refs/tags/$VERSION.tar.gz | tar xz --strip-components=1 -C $APP\ninja"

$TOOLCHAINS=@(
  @('x86_64-windows-msvc', "$($args[0])\vcvars64.bat"),
  @('aarch64-windows-msvc', "$($args[0])\vcvarsamd64_arm64.bat")
)

foreach ($toolchain in $TOOLCHAINS) {
& {
  echo $VERSION
  cmd /c "`"$($toolchain[1])`" && set" | % { if ($_ -match '([^=]+)=(.*)') { si "env:$($Matches[1])" $Matches[2] } }

  cd $APP\ninja && rm -r -Force build -ea SilentlyContinue
  cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release `
    -DCMAKE_INSTALL_PREFIX=build\install `
    -DCMAKE_INSTALL_BINDIR='.' `
    -DBUILD_TESTING=OFF
  cmake --build build -j $env:NUMBER_OF_PROCESSORS
  cmake --install build --strip

  cd build\install && tar czf $APP\build\ninja-$($toolchain[0]).tar.gz ninja.exe
} 2>&1 | tee $APP\build\ninja-$($toolchain[0]).txt
}
