{
  lib,
  stdenv,
  fetchurl,
  gzip,
  arch ? "amd64",
}:

let
  hashes = {
    amd64 = "sha256-xzIIDazNr8Aq6zDlkgu2d25F0F2wY534lDDctcKFCRg=";
    amd64-v1 = "sha256-IhFH3AZgvyDsVso0SBiI8nTiQlgh0rUXDd+FgVMnpZY=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "mihomo";
  version = "alpha-148bb6b";

  src = fetchurl {
    url = "https://github.com/MetaCubeX/mihomo/releases/download/Prerelease-Alpha/mihomo-linux-${arch}-${finalAttrs.version}.gz";
    hash = hashes.${arch} or (throw "Unsupported Mihomo architecture: ${arch}");
  };

  nativeBuildInputs = [ gzip ];

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    gzip -dc ${finalAttrs.src} > mihomo
    install -Dm755 mihomo $out/bin/mihomo

    runHook postInstall
  '';

  meta = {
    description = "Rule-based tunnel in Go (official static binary, includes with_gvisor)";
    homepage = "https://github.com/MetaCubeX/mihomo";
    downloadPage = "https://github.com/MetaCubeX/mihomo/releases";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "mihomo";
    platforms = [ "x86_64-linux" ];
  };
})
