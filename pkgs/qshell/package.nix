{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "qshell";
  version = "2.22.1";

  src = fetchurl {
    url = "https://github.com/qiniu/qshell/releases/download/v${finalAttrs.version}/qshell-v${finalAttrs.version}-linux-amd64.tar.gz";
    hash = "sha256-AJSPOvRSncabLJPTvDXn6/Y3TyZI73dJvjJEDzPc+dM=";
  };

  sourceRoot = ".";
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 qshell "$out/bin/qshell"

    runHook postInstall
  '';

  meta = {
    description = "Command-line tool for Qiniu Cloud";
    homepage = "https://github.com/qiniu/qshell";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "qshell";
    platforms = [ "x86_64-linux" ];
  };
})
