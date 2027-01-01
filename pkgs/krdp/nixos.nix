{ ... }:
{
  # KRdp 6.8.4 在 Metadata 光标模式下会丢弃仅含光标的 PipeWire 帧，
  # 导致 RDP 客户端看不到鼠标指针。补丁针对 6.8.4，Plasma 升级后
  # 需确认上游修复并移除。
  # https://bugs.kde.org/show_bug.cgi?id=529901
  nixpkgs.overlays = [
    (
      _final: prev:
      {
        kdePackages = prev.kdePackages // {
          krdp = prev.kdePackages.krdp.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ ./embedded-cursor.patch ];
          });
        };
      }
    )
  ];
}
