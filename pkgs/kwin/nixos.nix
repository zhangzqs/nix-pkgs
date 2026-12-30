{ ... }:
{
  # KWin 6.8.4 的 XWayland 图片剪贴板 INCR 分块按缓冲区容量而非实际读取长度
  # 发送，导致 Wayland→XWayland 大图偶发损坏。补丁针对 6.8.4，Plasma 升级后
  # 需确认上游修复并移除。
  # https://bugs.kde.org/show_bug.cgi?id=530915
  nixpkgs.overlays = [
    (
      _final: prev:
      {
        kdePackages = prev.kdePackages // {
          kwin = prev.kdePackages.kwin.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ ./clipboard-incr-chunk-size.patch ];
          });
        };
      }
    )
  ];
}
