{ lib, tailscale }:
tailscale.overrideAttrs (old: {
  patches = lib.unique ((old.patches or [ ]) ++ [ ./skip-default-route-prefix.patch ]);
})
