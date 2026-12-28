{
  description = "zzq 维护的 Nix 包集";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/d33083e70a19";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems f;
      overlay = import ./pkgs/default.nix;
    in
    {
      overlays.default = overlay;

      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
        in
        overlay pkgs pkgs
      );
    };
}
