final: _prev: {
  agent-desktop = final.callPackage ./agent-desktop/package.nix { };
  baidunetdisk = final.callPackage ./baidunetdisk/package.nix { };
  chatgpt = final.callPackage ./chatgpt/package.nix { inherit (_prev) chatgpt; };
  claude-desktop = final.callPackage ./claude-desktop/package.nix { };
  crossdesk = final.callPackage ./crossdesk/package.nix { };
  deepseek-harness-desktop = final.callPackage ./deepseek-harness-desktop/package.nix { };
  doubao-cli = final.callPackage ./doubao-cli/package.nix { };
  herdr-app = final.callPackage ./herdr-app/package.nix { };
  hysteria-server = final.callPackage ./hysteria-server/package.nix { };
  kodo-browser = final.callPackage ./kodo-browser/package.nix { };
  mihomo-bin = final.callPackage ./mihomo-bin/package.nix { };
  nixd = final.callPackage ./nixd/package.nix { inherit (_prev) nixd; };
  orca-ide = final.callPackage ./orca-ide/package.nix { };
  qqmusic = final.callPackage ./qqmusic/package.nix { };
  qshell = final.callPackage ./qshell/package.nix { };
  qwenwork = final.callPackage ./qwenwork/package.nix { };
  snd-hda-macbookpro = final.linuxPackages_7_3.callPackage ./snd-hda-macbookpro/package.nix { };
  snipaste = final.callPackage ./snipaste/package.nix { inherit (_prev) snipaste; };
  tailscale = final.callPackage ./tailscale/package.nix { inherit (_prev) tailscale; };
  terraform-bin = final.callPackage ./terraform-bin/package.nix { };
  virtctl = final.callPackage ./virtctl/package.nix { };
  wechat = final.callPackage ./wechat/package.nix { };
  wecom = final.callPackage ./wecom/package.nix { };
  wemeet = final.callPackage ./wemeet/package.nix { inherit (_prev) wemeet; };
  workbuddy = final.callPackage ./workbuddy/package.nix { };
}
