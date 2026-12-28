{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  wrapGAppsHook3,
  alsa-lib,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  libcap,
  libgbm,
  libnotify,
  libsecret,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  libxt,
  libxtst,
  nspr,
  nss,
  pango,
  systemdLibs,
  xdg-utils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qwenwork";
  version = "2.5.0-26121701";

  src = fetchurl {
    name = "qwenworkcn-${finalAttrs.version}-linux-amd64.deb";
    url = "https://assets.qwenwork.cn/release/latest/qwenworkcn-linux-amd64.deb?version=${finalAttrs.version}";
    hash = "sha256-eX0yabl8cGWdCQZIDwdw5cpLFwC3F/fEUphWTIwTDGk=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    glib
    gtk3
    libcap
    libgbm
    libnotify
    libsecret
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    libxt
    libxtst
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    systemdLibs
  ];

  runtimeDependencies = [ libnotify ];

  dontConfigure = true;
  dontBuild = true;
  dontWrapGApps = true;

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/opt" "$out/bin" "$out/share"
    mv opt/apps/QwenWorkCN "$out/opt/qwenwork"
    chmod u-s "$out/opt/qwenwork/chrome-sandbox"
    cp -r usr/share/{applications,icons} "$out/share/"

    substituteInPlace "$out/share/applications/qwen-work-cn.desktop" \
      --replace-fail '/opt/apps/QwenWorkCN/qwen-work-cn' "$out/bin/qwen-work-cn"

    runHook postInstall
  '';

  preFixup = ''
    makeWrapper "$out/opt/qwenwork/qwen-work-cn" "$out/bin/qwen-work-cn" \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --add-flags --disable-setuid-sandbox
  '';

  meta = {
    description = "QwenWork AI office desktop client";
    homepage = "https://qwenwork.cn/";
    downloadPage = "https://qwenwork.cn/download";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "qwen-work-cn";
    platforms = [ "x86_64-linux" ];
  };
})
