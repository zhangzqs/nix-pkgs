{
  wemeet,
  writeText,
  noto-fonts-cjk-sans-static,
}:
let
  # 内置 Qt 无法渲染可变字体 Noto Sans CJK，改用静态字体
  fontsConf = writeText "wemeet-fonts.conf" ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <dir>${noto-fonts-cjk-sans-static}/share/fonts</dir>
      <include>/etc/fonts/fonts.conf</include>
    </fontconfig>
  '';
in
wemeet.overrideAttrs (old: {
  postFixup = (old.postFixup or "") + ''
    wrapProgram $out/bin/wemeet \
      --set FONTCONFIG_FILE "${fontsConf}"
    wrapProgram $out/bin/wemeet-xwayland \
      --set FONTCONFIG_FILE "${fontsConf}"
  '';
})
