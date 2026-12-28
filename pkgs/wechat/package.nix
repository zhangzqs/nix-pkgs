{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  glib,
  systemd,
  zlib,
  dbus,
  fontconfig,
  alsa-lib,
  libGL,
  libxkbcommon,
  nss,
  nspr,
  libpulseaudio,
  libjack2,
  cups,
  mesa,
  pango,
  cairo,
  gdk-pixbuf,
  atk,
  at-spi2-atk,
  at-spi2-core,
  libx11,
  libxext,
  libxcb,
  wayland,
  libglvnd,
  libdrm,
  libxrandr,
  libxfixes,
  libxdamage,
  libxcomposite,
  libsm,
  libice,
  xcbutilkeysyms,
  xkeyboard-config,
}:

stdenv.mkDerivation {
  pname = "wechat";
  version = "4.1.13.29";

  src = fetchurl {
    url = "https://dldir1v6.qq.com/weixin/Universal/Linux/WeChatLinux_x86_64.deb";
    hash = "sha256-1bIcbiEYaliywv1BcSpO+Q+UUnNZMaa4UA6FxbCROws=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    glib
    systemd
    zlib
    dbus
    fontconfig
    alsa-lib
    libGL
    libxkbcommon
    stdenv.cc.cc.lib
    nss
    nspr
    libpulseaudio
    libjack2
    cups
    mesa
    pango
    cairo
    gdk-pixbuf
    atk
    at-spi2-atk
    at-spi2-core
    libx11
    libxext
    libxcb
    wayland
    libglvnd
    libdrm
    libxrandr
    libxfixes
    libxdamage
    libxcomposite
    libsm
    libice
    xcbutilkeysyms
  ];

  runtimeDependencies = [
    wayland
    libglvnd
    libdrm
    xkeyboard-config
    mesa
    alsa-lib
    libpulseaudio
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb --fsys-tarfile $src | tar -x -f - --no-same-permissions --no-same-owner
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -a opt $out/opt
    cp -a usr/. $out/

    mkdir -p $out/bin
    makeWrapper $out/opt/wechat/wechat $out/bin/wechat \
      --set APPDIR $out/opt/wechat \
      --set XKB_CONFIG_ROOT ${xkeyboard-config}/share/X11/xkb

    substituteInPlace $out/share/applications/wechat.desktop \
      --replace-fail "Exec=/usr/bin/wechat" "Exec=wechat" \
      --replace-fail "Icon=/usr/share/icons/hicolor/512x512/apps/wechat.png" "Icon=wechat" \
      --replace-fail "Name=wechat" "Name=WeChat" \
      --replace-fail "Comment=Wechat Desktop" "Comment=WeChat Desktop"

    runHook postInstall
  '';

  dontPatchShebangs = true;

  meta = {
    description = "WeChat desktop client (official Tencent Linux build)";
    homepage = "https://linux.weixin.qq.com";
    downloadPage = "https://linux.weixin.qq.com";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "wechat";
    platforms = [ "x86_64-linux" ];
  };
}
