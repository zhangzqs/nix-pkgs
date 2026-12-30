{
  lib,
  callPackage,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  patchelf,
  bash,
  coreutils,
  file,
  glibcLocales,
  ibus,
  python3,
  util-linux,
  xdg-utils,
  xkeyboard-config,
  alsa-lib,
  cups,
  dbus,
  ffmpeg_8,
  fontconfig,
  freetype,
  glib,
  gnutls,
  gst_all_1,
  krb5,
  libgphoto2,
  libglvnd,
  libnotify,
  libpcap,
  libpulseaudio,
  libusb1,
  libv4l,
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
  libxxf86vm,
  ocl-icd,
  pcsclite,
  sane-backends,
  sdl2-compat,
  systemdLibs,
  unixodbc,
  vulkan-loader,
  wayland,
}:
let
  appDir = "opt/apps/com.qq.wecom.spark/files";
  combase = callPackage ./combase.nix { };
  python = python3.withPackages (ps: [ ps.pygobject3 ]);
  wineDlopenPath = lib.makeLibraryPath [
    cups
    dbus
    fontconfig
    freetype
    gnutls
    libglvnd
    libv4l
    libxcomposite
    libxcursor
    libxdamage
    libxfixes
    libxi
    libxinerama
    libxrandr
    libxrender
    libxxf86vm
    sdl2-compat
    unixodbc
    vulkan-loader
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "wecom";
  version = "5.0.13.8035-13";

  src = fetchurl {
    url = "https://github.com/pujx233/wecom-linux/releases/download/v${finalAttrs.version}/com.qq.wecom.spark_${
      lib.replaceStrings [ "-rc" ] [ ".rc" ] finalAttrs.version
    }_amd64.deb";
    hash = "sha256-AxIIZCxrBayvPQleTzLH24hnHpx3Qhhx7BrDjTrk/FQ=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
    patchelf
  ];

  buildInputs = [
    alsa-lib
    ffmpeg_8
    glib
    gst_all_1.gst-plugins-base
    gst_all_1.gstreamer
    krb5
    libgphoto2
    libnotify
    libpcap
    libpulseaudio
    libusb1
    libx11
    libxcb
    libxext
    libxkbcommon
    ocl-icd
    pcsclite
    sane-backends
    stdenv.cc.cc.lib
    systemdLibs
    wayland
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchShebangs = true;
  dontPatchELF = true;
  dontAutoPatchelf = true;

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin"
    "$CC" -O2 -Wall -Wextra -Werror \
      -DNOTIFY_SEND="\"${lib.getExe' libnotify "notify-send"}\"" \
      -o "$out/bin/wecom-notify-watcher" ${./wecom-notify-watcher.c} -lX11
    mv opt usr/share "$out/"
    app="$out/${appDir}"
    scripts="$app/template/wecom-compat/scripts"

    # https://github.com/pujx233/wecom-linux/issues/29
    install -m644 ${combase}/i386-windows/combase.dll "$app/wine/lib/wine/i386-windows/combase.dll"
    install -m644 ${combase}/x86_64-windows/combase.dll "$app/wine/lib/wine/x86_64-windows/combase.dll"
    install -m644 ${combase}/i386-windows/combase.dll "$app/template/drive_c/windows/syswow64/combase.dll"
    install -m644 ${combase}/x86_64-windows/combase.dll "$app/template/drive_c/windows/system32/combase.dll"

    substituteInPlace "$app/start.sh" \
      --replace-fail '#!/usr/bin/env bash' '#!${lib.getExe bash}' \
      --replace-fail '"$root/template/." "$temporary/prefix"' \
        $'"$root/template/." "$temporary/prefix"\n  chmod -R u+w -- "$temporary/prefix"' \
      --replace-fail '--no-preserve=links --remove-destination' '--no-preserve=links,mode --remove-destination'

    # The store normalizes wine.inf's mtime, which Wine uses to detect prefix updates.
    substituteInPlace "$app/start.sh" \
      --replace-fail '  python3 "$root/configure-prefix.py" "$root" "$state/prefix" --idle-checked' "$(cat <<'EOF'
      stamp="$state/prefix/.update-timestamp"
      if [[ -f "$stamp" && "$(<"$stamp")" == "$(<"$root/template/.update-timestamp")" ]]; then
        stat -c %Y -- "$root/wine/share/wine/wine.inf" > "$stamp"
      fi
      python3 "$root/configure-prefix.py" "$root" "$state/prefix" --idle-checked
    EOF
    )"

    substituteInPlace "$app/launch.sh" \
      --replace-fail '/usr/libexec/ibus-x11' '${ibus}/libexec/ibus-x11'
    substituteInPlace "$scripts/ibus-xim.py" \
      --replace-fail '/usr/libexec/ibus-x11' '${ibus}/libexec/ibus-x11'
    substituteInPlace "$scripts/launch-wecom.sh" \
      --replace-fail '/usr/bin/python3' '${python}/bin/python3'
    substituteInPlace "$app/configure-prefix.py" "$scripts/display_geometry.py" \
      --replace-fail 'libX11.so.6' '${lib.getLib libx11}/lib/libX11.so.6'
    substituteInPlace "$scripts/display_geometry.py" \
      --replace-fail 'libXrandr.so.2' '${lib.getLib libxrandr}/lib/libXrandr.so.2'

    # Debian uses a different SONAME for libpcap 1.x.
    patchelf --replace-needed libpcap.so.0.8 libpcap.so.1 "$app/wine/lib/wine/x86_64-unix/wpcap.so"

    makeWrapper "$app/start.sh" "$out/bin/wecom" \
      --prefix PATH : "${
        lib.makeBinPath [
          bash
          coreutils
          file
          glib.bin
          python
          util-linux
          xdg-utils
        ]
      }" \
      --prefix GI_TYPELIB_PATH : "${lib.getLib glib}/lib/girepository-1.0" \
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : "${
        lib.makeSearchPath "lib/gstreamer-1.0" [
          gst_all_1.gst-plugins-base
          gst_all_1.gst-plugins-good
          gst_all_1.gst-libav
        ]
      }" \
      --set-default LOCALE_ARCHIVE "${glibcLocales}/lib/locale/locale-archive" \
      --set-default XKB_CONFIG_ROOT "${xkeyboard-config}/share/X11/xkb" \
      --set-default XLOCALEDIR "${libx11}/share/X11/locale" \
      --set SDL_NO_SIGNAL_HANDLERS 1

    substituteInPlace "$out/share/applications/com.qq.wecom.spark.desktop" \
      --replace-fail 'Exec=/${appDir}/start.sh' "Exec=$out/bin/wecom" \
      --replace-fail 'Icon=com.qq.wecom.spark' "Icon=$out/share/icons/hicolor/scalable/apps/com.qq.wecom.spark.svg"

    scriptDir="$out/share/kwin/scripts/wecom-restore"
    install -Dm644 ${./wecom-restore.js} "$scriptDir/contents/code/main.js"
    cat > "$scriptDir/metadata.json" <<'EOF'
    ${builtins.toJSON {
      KPackageStructure = "KWin/Script";
      KPlugin = {
        Id = "wecom-restore";
        Name = "WeCom window restore";
        EnabledByDefault = true;
      };
      X-Plasma-API = "javascript";
    }}
    EOF

    install -d "$out/share/systemd/user"
    cat > "$out/share/systemd/user/wecom-restore.service" <<EOF
    [Unit]
    Description=Restore the WeCom window

    [Service]
    Type=oneshot
    ExecStart=$out/bin/wecom
    EOF

    cat > "$out/share/systemd/user/wecom-notify.service" <<EOF
    [Unit]
    Description=Notify about new WeCom messages

    [Service]
    Type=simple
    ExecStart=$out/bin/wecom-notify-watcher
    Restart=on-failure
    RestartSec=1
    EOF

    runHook postInstall
  '';

  postFixup = ''
    autoPatchelf -- "$out"
    # autoPatchelf 会优先匹配 WeCom 自带的 Wine libX11，这里固定使用 nixpkgs 的库。
    patchelf --set-rpath '${lib.getLib libx11}/lib' "$out/bin/wecom-notify-watcher"

    # Adding a runpath to the Wine executable exceeds the preloader's ELF header limit.
    wineLib="$out/${appDir}/wine/lib"
    patchelf --add-rpath '${wineDlopenPath}' "$wineLib/libX11.so.6" "$wineLib/wine/x86_64-unix/"*.so
  '';

  meta = {
    description = "Community Linux package for WeCom with a bundled Wine runtime";
    homepage = "https://github.com/pujx233/wecom-linux";
    license = lib.licenses.unfree;
    mainProgram = "wecom";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
