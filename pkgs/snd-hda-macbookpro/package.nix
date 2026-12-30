{
  lib,
  kernel,
  kernelModuleMakeFlags,
  fetchFromGitHub,
  patch,
  writeText,
  xz,
}:
let
  # Linux 7.3 将 codec->jacktbl 从 snd_array 改为链表，旧驱动无法编译。
  # https://github.com/davidjo/snd_hda_macbookpro/issues/241
  # https://github.com/davidjo/snd_hda_macbookpro/pull/256
  kernelPatch = writeText "kernel-7.3-jacktbl.patch" (builtins.readFile ./kernel-7.3-jacktbl.patch);
in
kernel.stdenv.mkDerivation {
  pname = "snd-hda-macbookpro";
  version = "2026-11-14";

  src = fetchFromGitHub {
    owner = "davidjo";
    repo = "snd_hda_macbookpro";
    rev = "1931615d723899f64b352e9e7ed2368c21c49728";
    hash = "sha256-lpzhaw57AyWO/Kcwc7lhI7ZbW4l6WFYG0saWOjcRmPk=";
  };

  nativeBuildInputs = kernel.moduleBuildDependencies ++ [
    patch
    xz
  ];

  buildPhase = ''
    runHook preBuild

    mkdir -p build
    tar -xJf ${kernel.src} --strip-components=2 -C build --wildcards 'linux-*/sound/hda'

    hda=build/hda
    mv "$hda/Makefile" "$hda/Makefile.orig"
    mv "$hda/common/Makefile" "$hda/common/Makefile.orig"
    mv "$hda/codecs/Makefile" "$hda/codecs/Makefile.orig"
    mv "$hda/codecs/cirrus/Makefile" "$hda/codecs/cirrus/Makefile.orig"

    cp makefiles/Makefile "$hda/Makefile"
    cp makefiles/Makefile_common "$hda/common/Makefile"
    cp makefiles/Makefile_codecs "$hda/codecs/Makefile"
    cp makefiles/Makefile_cirrus "$hda/codecs/cirrus/Makefile"
    cp patch_cirrus/cirrus_apple.h \
      patch_cirrus/patch_cirrus_boot84.h \
      patch_cirrus/patch_cirrus_new84.h \
      patch_cirrus/patch_cirrus_real84.h \
      patch_cirrus/patch_cirrus_hda_generic_copy.h \
      patch_cirrus/patch_cirrus_real84_i2c.h \
      "$hda/codecs/cirrus/"

    (
      cd "$hda"
      patch -p1 < ../../patch_cs8409.c.diff
      patch -p1 < ../../patch_cs8409.h.diff
      patch -p1 < ${kernelPatch}
    )

    make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
      ${lib.escapeShellArgs kernelModuleMakeFlags} \
      M="$PWD/$hda" \
      CFLAGS_MODULE='-DAPPLE_PINSENSE_FIXUP -DAPPLE_CODECS -DCONFIG_SND_HDA_RECONFIG=1 -Wno-unused-variable -Wno-unused-function -Wno-error -Wno-incompatible-pointer-types' \
      modules

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
      ${lib.escapeShellArgs kernelModuleMakeFlags} \
      M="$PWD/build/hda" \
      INSTALL_MOD_PATH="$out" \
      INSTALL_MOD_DIR=updates \
      modules_install

    runHook postInstall
  '';

  meta = {
    description = "HDA driver for MacBook Cirrus Logic CS8409 audio codecs";
    homepage = "https://github.com/davidjo/snd_hda_macbookpro";
    license = lib.licenses.gpl2Only;
    platforms = [ "x86_64-linux" ];
  };
}
