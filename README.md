# nix-pkgs

zzq 维护的 Nix 包集，以 flake overlay 形式提供外部应用的 Linux 打包。

## 包列表

| 包 | 说明 |
| --- | --- |
| `agent-desktop` | [agent-desktop](https://github.com/vercel-labs/agent-desktop) 官方 Linux 二进制 |
| `baidunetdisk` | 百度网盘 Linux 客户端（Deb 重打包） |
| `chatgpt` | ChatGPT 桌面端（启用 Wayland 原生输入法） |
| `claude-desktop` | Claude Desktop Linux 客户端（Deb 重打包） |
| `crossdesk` | CrossDesk 跨平台远程桌面客户端（Deb 重打包） |
| `deepseek-harness-desktop` | DeepSeek Harness 桌面端社区 Linux 构建 |
| `doubao-cli` | [豆包 CLI](https://www.npmjs.com/package/@bytedance/doubao-cli) 命令行客户端（官方 Linux 原生运行时） |
| `herdr-app` | [herdr](https://herdr.dev) 桌面应用 |
| `hysteria-server` | Hysteria 服务端（应用 `source-ip` 补丁） |
| `kodo-browser` | 七牛 Kodo Browser 图形客户端 |
| `mihomo-bin` | [mihomo](https://github.com/MetaCubeX/mihomo) 官方静态二进制 |
| `nixd` | nixd 语言服务器（应用补丁） |
| `orca-ide` | Stably AI Orca 编程 Agent IDE（Deb 重打包） |
| `qqmusic` | 腾讯 QQ 音乐 Linux 客户端（Deb 重打包） |
| `qshell` | 七牛云 `qshell` 命令行工具 |
| `qwenwork` | 通义千问 QwenWork 桌面客户端（Deb 重打包） |
| `snd-hda-macbookpro` | MacBook Cirrus Logic CS8409 声卡内核模块 |
| `snipaste` | Snipaste 截图工具（修复 Snipper 窗口管理） |
| `tailscale` | Tailscale（应用默认路由前缀补丁） |
| `terraform-bin` | HashiCorp Terraform 官方二进制 |
| `virtctl` | KubeVirt `virtctl` 官方二进制 |
| `wechat` | 微信 Linux 客户端（Deb 重打包） |
| `wecom` | 企业微信 Linux 客户端（含桌面通知桥接） |
| `wemeet` | 腾讯会议 Linux 客户端（字体修复） |
| `workbuddy` | 腾讯 WorkBuddy Linux 客户端（Deb 重打包） |

各包遵循其上游许可证；标注为非自由软件（`unfree`）的包需开启 `nixpkgs.config.allowUnfree`。

`crossdesk` 从官方 Linux DEB 重打包，不包含上游的 X11 登录界面集成和自更新器；升级由 Nix 管理。

CrossDesk 的登录后常驻和 KDE Wayland 无人值守授权通过 Home Manager 模块提供，需要时在 Home Manager 的 `imports` 中加入 `inputs.nix-pkgs.homeManagerModules.crossdesk`。该模块会永久放行 CrossDesk 的 Portal 远程控制和输入请求，适合在可信设备上使用。

`doubao-cli` 在缺少 `/bin/bash` 的系统上会用用户命名空间挂载一个仅含 `bash` 和 `sh` 的 `/bin` 来启动运行时，不修改系统目录；需要内核允许非特权用户命名空间。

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

KWin 6.8.4 的 XWayland 图片剪贴板修复（KDE Bug 530915）通过独立 NixOS 模块提供，需要时在模块 `imports` 中加入 `inputs.nix-pkgs.nixosModules.kwin`。

KRdp 6.8.4 的远程桌面光标修复（KDE Bug 529901）通过独立 NixOS 模块提供，需要时在模块 `imports` 中加入 `inputs.nix-pkgs.nixosModules.krdp`。
