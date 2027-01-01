{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  expat,
  glib,
  gnutls,
  libgcrypt,
  nspr,
  nss,
  curl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "doubao-cli";
  version = "2.43.1";

  src = fetchurl {
    url = "https://lf-flow-web-cdn.doubao.com/obj/flow-doubao/doubao_cli/${finalAttrs.version}/doubao-cli-${finalAttrs.version}-linux-x64-signed.tar.gz";
    hash = "sha256-4PeKjMQEl/2436GV6nKqfRMtefFozL2elyZx69g1z/U=";
  };

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [
    expat
    glib
    gnutls
    libgcrypt
    nspr
    nss
    stdenv.cc.cc.lib
  ];

  # 默认的 curl 指向 bin 输出，libcurl 在 out 里。
  runtimeDependencies = [ curl.out ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/libexec/doubao-cli" "$out/bin"
    cp -a . "$out/libexec/doubao-cli/"

    cat > "$out/bin/doubao" <<EOF
    #!${stdenv.shell}
    if [ "\$1" = "diagnostic" ]; then
      shift
      exec "$out/libexec/doubao-cli/diagnostic" "\$@"
    fi
    if [ "\$1" = "update" ]; then
      echo "doubao-cli is managed by Nix; update the package in nixos-config instead." >&2
      exit 1
    fi
    exec "$out/libexec/doubao-cli/doubao" "\$@"
    EOF
    chmod +x "$out/bin/doubao"

    runHook postInstall
  '';

  meta = {
    description = "Doubao CLI for terminal and automation workflows";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    license = lib.licenses.unfree;
    mainProgram = "doubao";
    platforms = [ "x86_64-linux" ];
  };
})
