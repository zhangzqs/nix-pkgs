{
  stdenv,
  fetchurl,
  bison,
  flex,
  pkgsCross,
}:
stdenv.mkDerivation {
  pname = "wecom-wine-combase";
  version = "11.20";

  src = fetchurl {
    url = "https://github.com/pujx233/wecom-linux/releases/download/v5.0.13.8035-8-rc12/wine-11.20.tar.gz";
    hash = "sha256-mLIbTr332eK6pKNQhRQoXPRJ9FVgP4LTNksBTA55t5M=";
  };

  patches = [ ./combase-input-sync.patch ];

  nativeBuildInputs = [
    bison
    flex
    pkgsCross.mingw-msvcrt-i686.buildPackages.gcc
    pkgsCross.mingw-msvcrt-x86_64.buildPackages.gcc
  ];

  configureFlags = [
    "--enable-archs=i386,x86_64"
    "--disable-tests"
    "--disable-win16"
    "--without-freetype"
    "--without-x"
    "--without-wayland"
  ];

  buildFlags = [
    "dlls/combase/i386-windows/combase.dll"
    "dlls/combase/x86_64-windows/combase.dll"
  ];
  enableParallelBuilding = true;

  installPhase = ''
    runHook preInstall
    for arch in i386-windows x86_64-windows; do
      install -Dm644 "dlls/combase/$arch/combase.dll" "$out/$arch/combase.dll"
    done
    runHook postInstall
  '';
}
