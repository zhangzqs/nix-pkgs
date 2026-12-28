{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeShellWrapper,
  wrapGAppsHook3,
  dumb-init,
  alsa-lib,
  at-spi2-core,
  atkmm,
  cairo,
  cairomm_1_0,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  glibmm_2_4,
  gtk3,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libpulseaudio,
  libsecret,
  libsigcxx_2_0,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxinerama,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxt,
  libxtst,
  nspr,
  nss,
  pango,
  pangomm_1_4,
  udev,
  xdg-utils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "baidunetdisk";
  version = "8.11.2";

  src = fetchurl {
    url = "https://pkg-ant.baidu.com/issue/netdisk/LinuxGuanjia/${finalAttrs.version}/baidunetdisk_${finalAttrs.version}_amd64.deb";
    hash = "sha256-bA9Dj5jka+sJ797xj/c1hYqZVawS7zVKQQxPiU0LvDo=";
  };

  gtk2Runtime = fetchurl {
    url = "https://deb.debian.org/debian/pool/main/g/gtk+2.0/libgtk2.0-0t64_2.24.33-7_amd64.deb";
    hash = "sha256-0y29AyepEy7IldNQpwhSaIqfSB8XM6LPTvQGQhgdros=";
  };
  gtkmm2Runtime = fetchurl {
    url = "https://deb.debian.org/debian/pool/main/g/gtkmm2.4/libgtkmm-2.4-1t64_2.24.5-6_amd64.deb";
    hash = "sha256-NZEjSOGZ+9ll1DMh3vgqrsqROfq1AKZLYUnSelGYJUs=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeShellWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    at-spi2-core
    atkmm
    cairo
    cairomm_1_0
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    glibmm_2_4
    gtk3
    libdrm
    libgbm
    libglvnd
    libsigcxx_2_0
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxinerama
    libxkbcommon
    libxrandr
    libxrender
    libxt
    libxtst
    nspr
    nss
    pango
    pangomm_1_4
    stdenv.cc.cc.lib
  ];

  runtimeDependencies = [
    libnotify
    libpulseaudio
    libsecret
    udev
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchELF = true;
  dontAutoPatchelf = true;
  dontWrapGApps = true;

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb --fsys-tarfile "$src" | tar -x --exclude='*/node_gyp_bins/python3'
    dpkg-deb -x "$gtk2Runtime" compat
    dpkg-deb -x "$gtkmm2Runtime" compat
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/applications" "$out/lib"
    "$CC" -shared -fPIC -Wall -Wextra -Werror \
      -DBAIDUNETDISK_LIBKERNEL="\"$out/opt/baidunetdisk/libkernel.so\"" \
      ${./retain-libkernel.c} -o "$out/lib/retain-libkernel.so" -ldl
    cp -a compat/usr/lib/x86_64-linux-gnu/*.so.* "$out/lib/"
    mv opt "$out/"
    mv usr/share/icons "$out/share/"
    desktop="$out/share/applications/baidunetdisk.desktop"
    sed '/^Comment/d' "$out/opt/baidunetdisk/baidunetdisk.desktop" > "$desktop"
    substituteInPlace "$desktop" \
      --replace-fail '/opt/baidunetdisk/baidunetdisk --no-sandbox' "$out/bin/baidunetdisk"
    runHook postInstall
  '';

  postFixup = ''
    app="$out/opt/baidunetdisk"
    autoPatchelf "$out/lib" "$app"/{baidunetdisk,baidunetdiskhost,netdisk_service,chrome-sandbox,chrome_crashpad_handler,libffmpeg.so}
    makeShellWrapper "${lib.getExe dumb-init}" "$out/bin/baidunetdisk" \
      "''${gappsWrapperArgs[@]}" \
      --run 'ulimit -c 0' \
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --prefix LD_PRELOAD ' ' "$out/lib/retain-libkernel.so" \
      --suffix LD_LIBRARY_PATH : "$out/lib:${lib.makeLibraryPath finalAttrs.buildInputs}" \
      --add-flags "-- $app/baidunetdisk --disable-setuid-sandbox"
  '';

  meta = {
    description = "Baidu Netdisk desktop client";
    homepage = "https://pan.baidu.com/";
    downloadPage = "https://pan.baidu.com/download";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "baidunetdisk";
    platforms = [ "x86_64-linux" ];
  };
})
