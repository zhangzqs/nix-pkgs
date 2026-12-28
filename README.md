# nix-pkgs

zzq 维护的 Nix 包集，以 flake overlay 形式提供外部应用的 Linux 打包。

## 包列表

| 包 | 说明 |
| --- | --- |
| `mihomo-bin` | [mihomo](https://github.com/MetaCubeX/mihomo) 官方静态二进制 |
| `qqmusic` | 腾讯 QQ 音乐 Linux 客户端（Deb 重打包） |
| `wecom` | 企业微信 Linux 客户端（含 combase 补丁） |
| `workbuddy` | 腾讯 WorkBuddy Linux 客户端（Deb 重打包） |

各包遵循其上游许可证；`qqmusic`、`wecom`、`workbuddy` 为非自由软件（`unfree`），使用时需开启 `nixpkgs.config.allowUnfree`。

## 使用

```nix
{
  inputs.nix-pkgs = {
    url = "github:zhangzqs/nix-pkgs";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # 在 NixOS / Home Manager 中启用 overlay
  nixpkgs.overlays = [ inputs.nix-pkgs.overlays.default ];
}
```

也可以直接运行：

```sh
nix run github:zhangzqs/nix-pkgs#mihomo-bin
```
