{ lib, fcitx5 }:
# 修复 XIM 组合期转发可打印按键释放事件导致的字母泄漏。
# https://github.com/fcitx/fcitx5/issues/1693
fcitx5.overrideAttrs (old: {
  patches = lib.unique ((old.patches or [ ]) ++ [ ./xim-release-leak.patch ]);
})
