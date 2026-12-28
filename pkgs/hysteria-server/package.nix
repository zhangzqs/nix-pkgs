{ hysteria }:
hysteria.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./source-ip.patch ];
})
