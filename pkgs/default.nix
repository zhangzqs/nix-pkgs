final: _prev: {
  mihomo-bin = final.callPackage ./mihomo-bin/package.nix { };
  qqmusic = final.callPackage ./qqmusic/package.nix { };
  wecom = final.callPackage ./wecom/package.nix { };
  workbuddy = final.callPackage ./workbuddy/package.nix { };
}
