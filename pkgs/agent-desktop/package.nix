{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "agent-desktop";
  version = "1.4.1";

  src = fetchurl (
    if stdenv.hostPlatform.isAarch64 then
      {
        url = "https://github.com/vercel-labs/agent-desktop/releases/download/v${finalAttrs.version}/agent-desktop-v${finalAttrs.version}-aarch64-unknown-linux-gnu.tar.gz";
        hash = "sha256-8kn5/g7UAY7KUYA7ENWal9r5GHwYyG1rfTlbOffa3AY=";
      }
    else
      {
        url = "https://github.com/vercel-labs/agent-desktop/releases/download/v${finalAttrs.version}/agent-desktop-v${finalAttrs.version}-x86_64-unknown-linux-gnu.tar.gz";
        hash = "sha256-wj/k5LzFncN3VIKmI8c8eYTGKy+N0P/ewKkua+v/ZgU=";
      }
  );

  nativeBuildInputs = [
    autoPatchelfHook
  ];

  buildInputs = [
    stdenv.cc.cc.lib
  ];

  sourceRoot = ".";
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 agent-desktop "$out/bin/agent-desktop"
    install -Dm755 agent-desktop-linux-clipboard-owner "$out/bin/agent-desktop-linux-clipboard-owner"

    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "version";

  meta = {
    description = "Computer use CLI for AI agents";
    homepage = "https://github.com/vercel-labs/agent-desktop";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "agent-desktop";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
