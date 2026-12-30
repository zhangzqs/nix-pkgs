{ lib, nixd }:
# definition 补丁修复字符串、引号属性及缺失目标的跳转错误。
# https://github.com/nix-community/nixd/issues/823
# https://github.com/nix-community/nixd/pull/936
#
# options-in-lists 补丁让列在 list 中的 NixOS 选项（如 Plasma panels）也能解析
# 出正确的 option 路径；无对应上游 issue。
nixd.overrideAttrs (old: {
  patches = lib.unique (
    (old.patches or [ ])
    ++ [
      ./definition.patch
      ./options-in-lists.patch
    ]
  );
})
