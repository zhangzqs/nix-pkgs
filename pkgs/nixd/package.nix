{ lib, nixd }:
nixd.overrideAttrs (old: {
  patches = lib.unique (
    (old.patches or [ ])
    ++ [
      ./definition.patch
      ./options-in-lists.patch
    ]
  );
})
