{ lib, tailscale }:
# netstack 不应将 /0 默认路由前缀当作 NIC 地址注册，否则会注入非法地址。
# https://github.com/tailscale/tailscale/pull/18959
tailscale.overrideAttrs (old: {
  patches = lib.unique ((old.patches or [ ]) ++ [ ./skip-default-route-prefix.patch ]);
})
