{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  wrapGAppsHook3,
  gobject-introspection,
  python3,
  versionCheckHook,

  adwaita-icon-theme,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  coreutils,
  cups,
  dbus,
  expat,
  gdk-pixbuf,
  git,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  libX11,
  libXcursor,
  libayatana-appindicator,
  libgbm,
  libglvnd,
  libnotify,
  libpulseaudio,
  libsecret,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  nspr,
  nss,
  openssh,
  pango,
  pipewire,
  systemdLibs,
  wayland,
  which,
  wl-clipboard,
  xclip,
  xdg-utils,
  xdotool,
  xvfb,
  xvfb-run,
}:

let
  computerUsePython = python3.withPackages (ps: [ ps.pygobject3 ]);
  runtimeTools = [
    coreutils
    git
    openssh
    python3
    which
    wl-clipboard
    xclip
    xdg-utils
    xdotool
    xvfb
    xvfb-run
    glib.bin
    libsecret
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "orca-ide";
  version = "1.4.326";

  src = fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${finalAttrs.version}/orca-ide_${finalAttrs.version}_amd64.deb";
    hash = "sha256-1su/2dJFAlXtg5AzGUX1l6UEZiVy4Emyd7bAPQi1Lvo=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
    wrapGAppsHook3
    gobject-introspection
  ];

  buildInputs = [
    adwaita-icon-theme
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    gdk-pixbuf
    glib
    gsettings-desktop-schemas
    gtk3
    libgbm
    libX11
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
    systemdLibs
  ];

  runtimeDependencies = [
    gtk3
    libayatana-appindicator
    libnotify
    libpulseaudio
    libsecret
    libXcursor
    pipewire
    wayland
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = "${placeholder "out"}/bin/orca-ide";
  doInstallCheck = true;

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontWrapGApps = true;
  dontAutoPatchelf = true;

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib" "$out/libexec" "$out/bin" "$out/share"
    cp -a opt/Orca "$out/lib/Orca"
    cp -a usr/share/applications "$out/share/applications"
    cp -a usr/share/icons "$out/share/icons"

    substituteInPlace "$out/share/applications/orca-ide.desktop" \
      --replace-fail '/opt/Orca/orca-ide' "$out/libexec/orca-ide-gui"

    rm -f "$out/lib/Orca/chrome-sandbox"
    rm -rf "$out/lib/Orca/resources/node_modules/@koromix/koffi-linux-"*/musl_*
    chmod +x "$out/lib/Orca/orca-ide" "$out/lib/Orca/resources/bin/orca-ide"

    cat > "$out/libexec/orca-computer-use.py" <<EOF
    #!${python3}/bin/python3
    import os
    import sys
    os.execv("$out/libexec/orca-computer-use-python", ["$out/libexec/orca-computer-use-python", *sys.argv[1:]])
    EOF
    chmod +x "$out/libexec/orca-computer-use.py"

    runHook postInstall
  '';

  postFixup = ''
    autoPatchelf \
      $(find "$out/lib/Orca" -mindepth 1 -maxdepth 1 ! -name resources) \
      $(find "$out/lib/Orca/resources" -mindepth 1 -maxdepth 1 ! -name orcad-template)

    makeWrapper "${lib.getExe computerUsePython}" "$out/libexec/orca-computer-use-python" \
      "''${gappsWrapperArgs[@]}" \
      --add-flags "$out/lib/Orca/resources/computer-use-linux/runtime.py"

    launcherArgs=(
      "''${gappsWrapperArgs[@]}"
      --prefix XDG_DATA_DIRS : "$XDG_ICON_DIRS"
      --set-default ORCA_COMPUTER_DESKTOP_SCRIPT_PROVIDER_PATH "$out/libexec/orca-computer-use.py"
      --suffix PATH : "${lib.makeBinPath runtimeTools}"
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ libglvnd ]}"
    )

    makeWrapper "$out/lib/Orca/orca-ide" "$out/libexec/orca-ide-gui" "''${launcherArgs[@]}"
    wrapProgram "$out/lib/Orca/resources/bin/orca-ide" "''${launcherArgs[@]}"
    ln -s "$out/lib/Orca/resources/bin/orca-ide" "$out/bin/orca-ide"
  '';

  postInstallCheck = ''
    makeWrapper "${lib.getExe computerUsePython}" "$TMPDIR/check-computer-use-python" \
      "''${gappsWrapperArgs[@]}"
    "$TMPDIR/check-computer-use-python" -c '
    import gi
    gi.require_version("Atspi", "2.0")
    gi.require_version("Gdk", "3.0")
    gi.require_version("GdkPixbuf", "2.0")
    from gi.repository import Atspi, Gdk, GdkPixbuf
    '
  '';

  meta = {
    description = "ADE for working with a fleet of parallel coding agents";
    homepage = "https://orca.dev";
    changelog = "https://github.com/stablyai/orca/releases/tag/v${finalAttrs.version}";
    downloadPage = "https://github.com/stablyai/orca/releases";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "orca-ide";
    platforms = [ "x86_64-linux" ];
  };
})
