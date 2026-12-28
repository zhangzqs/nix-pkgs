{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "virtctl";
  version = "1.10.0";

  src = fetchurl {
    url = "https://github.com/kubevirt/kubevirt/releases/download/v${finalAttrs.version}/virtctl-v${finalAttrs.version}-linux-amd64";
    hash = "sha256-pGo0SRfnExxb3rzBhoBLFhJ7m2YGUl45vqz7ueMm5zc=";
  };

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 "$src" "$out/bin/virtctl"

    runHook postInstall
  '';

  meta = {
    description = "Command-line client for KubeVirt";
    homepage = "https://kubevirt.io/";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "virtctl";
    platforms = [ "x86_64-linux" ];
  };
})
