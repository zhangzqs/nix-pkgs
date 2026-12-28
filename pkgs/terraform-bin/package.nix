{
  lib,
  stdenv,
  fetchurl,
  unzip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "terraform";
  version = "1.17.3";

  src = fetchurl {
    url = "https://releases.hashicorp.com/terraform/${finalAttrs.version}/terraform_${finalAttrs.version}_linux_amd64.zip";
    hash = "sha256-wCDaPiuearFIQRkDS/5CM6orFmn8EOJFXt3tAgzNBRA=";
  };

  nativeBuildInputs = [ unzip ];

  sourceRoot = ".";
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 terraform $out/bin/terraform
    install -Dm644 LICENSE.txt $out/share/doc/${finalAttrs.pname}/LICENSE.txt

    runHook postInstall
  '';

  meta = {
    description = "Tool for building, changing, and versioning infrastructure safely and efficiently";
    homepage = "https://developer.hashicorp.com/terraform";
    downloadPage = "https://releases.hashicorp.com/terraform/";
    license = lib.licenses.bsl11;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "terraform";
    platforms = [ "x86_64-linux" ];
  };
})
