{
  lib,
  stdenv,
  fetchurl,
  asar,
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
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libsecret,
  libuuid,
  libx11,
  libxcb,
  libxcomposite,
  libxcrypt-legacy,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  libxscrnsaver,
  libxtst,
  nspr,
  nss,
  openssl,
  pango,
  systemdLibs,
  vulkan-loader,
  xdg-utils,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "deepseek-harness-desktop";
  version = "0.2.2-rc.1.9";

  src = fetchurl {
    url = "https://github.com/openviewmobile/dshd-linux/releases/download/v${finalAttrs.version}/deepseek-harness-${finalAttrs.version}-linux-amd64-unsigned.deb";
    hash = "sha256-SIbWqdOVmP01CjTiRdKj4wM+zUb3EHk47zElhzMaiQo=";
  };

  nativeBuildInputs = [
    asar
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
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libgbm
    libglvnd
    libnotify
    libsecret
    libuuid
    libx11
    libxcb
    libxcomposite
    libxcrypt-legacy
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    libxscrnsaver
    libxtst
    nspr
    nss
    openssl
    pango
    stdenv.cc.cc.lib
    systemdLibs
    zlib
  ];

  runtimeDependencies = [
    libnotify
    libsecret
    vulkan-loader
  ];

  # Koffi 自带的 musl 插件在 glibc 系统上不会加载。
  autoPatchelfIgnoreMissingDeps = [ "libc.musl-x86_64.so.1" ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontWrapGApps = true;

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';

  postPatch = ''
    archive='opt/DeepSeek Harness/resources/app.asar'
    asar extract "$archive" app
    substituteInPlace app/lib/main.js \
      --replace-fail 'const createMainWindow = () => {' 'const createMainWindow = (show = false) => {' \
      --replace-fail 'const window = createWindow(appPreload, false, true);' 'const window = createWindow(appPreload, show, true);' \
      --replace-fail 'mainWindow = createMainWindow();' 'mainWindow = createMainWindow(true);'

    unpackedFiles="$(find "$archive.unpacked" -type f -printf '**/%P\n' | sort | paste -sd,)"
    asar pack app "$archive" --unpack "{$unpackedFiles}"
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/opt" "$out/bin" "$out/share"
    mv 'opt/DeepSeek Harness' "$out/opt/deepseek-harness"
    chmod u-s "$out/opt/deepseek-harness/chrome-sandbox"
    cp -r usr/share/{applications,icons} "$out/share/"

    substituteInPlace "$out/share/applications/com.deepseek.harness.desktop" \
      --replace-fail '/opt/DeepSeek Harness/deepseek-harness' "$out/bin/deepseek-harness"

    runHook postInstall
  '';

  preFixup = ''
    makeWrapper "$out/opt/deepseek-harness/deepseek-harness" "$out/bin/deepseek-harness" \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --add-flags --disable-setuid-sandbox
  '';

  meta = {
    description = "Community Linux build of DeepSeek Harness Desktop";
    homepage = "https://github.com/openviewmobile/dshd-linux";
    downloadPage = "https://github.com/openviewmobile/dshd-linux/releases";
    license = with lib.licenses; [
      mit
      asl20
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "deepseek-harness";
    platforms = [ "x86_64-linux" ];
  };
})
