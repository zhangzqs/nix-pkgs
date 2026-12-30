{ lib, fcitx5 }:
fcitx5.overrideAttrs (old: {
  patches = lib.unique ((old.patches or [ ]) ++ [ ./xim-release-leak.patch ]);
})
