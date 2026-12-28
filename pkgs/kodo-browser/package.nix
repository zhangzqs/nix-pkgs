{
  lib,
  stdenv,
  fetchurl,
  unzip,
  imagemagick,
  autoPatchelfHook,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  wrapGAppsHook3,
  alsa-lib,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  gdk-pixbuf,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libglvnd,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  nspr,
  nss,
  pango,
  udev,
  xdg-utils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kodo-browser";
  version = "2.3.3";

  src = fetchurl {
    url = "https://github.com/qiniu/kodo-browser/releases/download/v${finalAttrs.version}/kodo-browser-linux-x64-v${finalAttrs.version}.zip";
    hash = "sha256-Sp15FQDU1tdxIZ1c8qrYR5WE8lUhdcI0npcFvetzaoQ=";
  };

  nativeBuildInputs = [
    unzip
    imagemagick
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libgbm
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    nspr
    nss
    pango
    stdenv.cc.cc.lib
  ];

  runtimeDependencies = [ udev ];

  sourceRoot = ".";
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    app="$out/opt/kodo-browser"
    mkdir -p "$app"
    cp -r -- . "$app"

    for size in 48 128 256; do
      iconDir="$out/share/icons/hicolor/''${size}x''${size}/apps"
      mkdir -p "$iconDir"
      magick resources/app/renderer/static/brand/qiniu.png -resize "''${size}x''${size}" \
        "$iconDir/kodo-browser.png"
    done

    runHook postInstall
  '';

  preFixup = ''
    makeWrapper "$out/opt/kodo-browser/Kodo Browser" "$out/bin/kodo-browser" \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --suffix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ libglvnd ]}" \
      --add-flags --disable-setuid-sandbox
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "kodo-browser";
      desktopName = "Kodo Browser";
      exec = "kodo-browser %U";
      icon = "kodo-browser";
      startupWMClass = "kodo-browser";
      categories = [
        "Network"
        "FileTransfer"
      ];
      mimeTypes = [ "x-scheme-handler/kodobrowser" ];
    })
  ];

  meta = {
    description = "Graphical client for Qiniu Kodo object storage";
    homepage = "https://github.com/qiniu/kodo-browser";
    downloadPage = "https://github.com/qiniu/kodo-browser/releases";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "kodo-browser";
    platforms = [ "x86_64-linux" ];
  };
})
