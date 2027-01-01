{
  description = "zzq 维护的 Nix 包集";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/c0e0185d28c3";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems f;
      overlay = import ./pkgs/default.nix;
    in
    {
      overlays.default = overlay;
      homeManagerModules.crossdesk = ./pkgs/crossdesk/home.nix;
      nixosModules.kwin = ./pkgs/kwin/nixos.nix;
      nixosModules.krdp = ./pkgs/krdp/nixos.nix;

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
