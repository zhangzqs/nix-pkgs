{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  at-spi2-core,
  dbus,
  expat,
  freetype,
  fribidi,
  fuse3,
  gtk3,
  libayatana-appindicator,
  libglvnd,
  libpulseaudio,
  libsecret,
  libx11,
  libxcb,
  libxcursor,
  libxext,
  libxfixes,
  libxft,
  libxi,
  libxinerama,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxtst,
  libxv,
  pipewire,
  systemdLibs,
  wayland,
  zlib,
}:
let
  dependencies = [
    alsa-lib
    at-spi2-core
    dbus
    expat
    freetype
    fribidi
    fuse3
    gtk3
    libayatana-appindicator
    libglvnd
    libpulseaudio
    libsecret
    libx11
    libxcb
    libxcursor
    libxext
    libxfixes
    libxft
    libxi
    libxinerama
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    libxtst
    libxv
    pipewire
    stdenv.cc.cc.lib
    systemdLibs
    wayland
    zlib
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "crossdesk";
  version = "1.7.14-1-20261228";

  src = fetchurl {
    url = "https://github.com/kunkundi/crossdesk/releases/download/v${finalAttrs.version}/crossdesk-linux-amd64-v${finalAttrs.version}.deb";
    hash = "sha256-iqHvQHgmfk3+naTkpHVMz1Rz/9/SdhArUSEgR2cZjFk=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = dependencies;

  # 主程序通过 dlopen 加载以下可选库。
  runtimeDependencies = map lib.getLib [
    alsa-lib
    fuse3
    gtk3
    libayatana-appindicator
    libsecret
    pipewire
  ];

  # winit 位于 libslint_cpp.so 内，会通过 dlopen 加载 X11/EGL 等库；
  # RUNPATH 不具备传递性，必须把依赖路径同时写入该共享库。
  appendRunpaths = [ "$ORIGIN" ] ++ map (pkg: "${pkg}/lib") dependencies;
  autoPatchelfIgnoreMissingDeps = [ "libslint_cpp.so" ];

  unpackPhase = ''
    runHook preUnpack

    dpkg -x $src .

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib/crossdesk $out/share
    install -Dm755 usr/lib/crossdesk/crossdesk-bin $out/lib/crossdesk/crossdesk-bin
    install -Dm755 usr/lib/crossdesk/libslint_cpp.so $out/lib/crossdesk/libslint_cpp.so

    # 未知包标记会让客户端把更新入口指向 GitHub Releases，而不是下载 .deb
    # 或尝试通过 pkexec/apt 自更新；Nix 包的升级应走 nixpkgs。
    printf '%s\n' nixpkgs > $out/lib/crossdesk/package-name

    cp -r usr/share/icons $out/share/icons
    install -Dm644 usr/share/applications/crossdesk.desktop $out/share/applications/crossdesk.desktop
    install -Dm644 usr/share/applications/crossdesk-remote-control.desktop $out/share/applications/crossdesk-remote-control.desktop
    substituteInPlace $out/share/applications/crossdesk.desktop \
      --replace-fail "/usr/bin/crossdesk" "crossdesk"
    substituteInPlace $out/share/applications/crossdesk-remote-control.desktop \
      --replace-fail "/usr/bin/crossdesk" "crossdesk"

    makeWrapper $out/lib/crossdesk/crossdesk-bin $out/bin/crossdesk \
      --prefix LD_LIBRARY_PATH : "$out/lib/crossdesk" \
      --set-default FONTCONFIG_FILE /etc/fonts/fonts.conf \
      --set-default FONTCONFIG_PATH /etc/fonts
    ln -s crossdesk $out/bin/CrossDesk

    runHook postInstall
  '';

  meta = {
    description = "Lightweight cross-platform remote desktop client";
    homepage = "https://github.com/kunkundi/crossdesk";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "crossdesk";
  };
})
