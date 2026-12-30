{
  lib,
  runCommand,
  makeWrapper,
  chatgpt,
}:

# 上游启动器在 NIXOS_OZONE_WL 与 WAYLAND_DISPLAY 同时存在时启用 Wayland
# 原生输入法，避免 XIM 在组合输入期间漏字。
if chatgpt.passthru.chatgptWayland or false then
  chatgpt
else
  runCommand "chatgpt-wayland-${chatgpt.version}"
    {
      nativeBuildInputs = [ makeWrapper ];
      meta = chatgpt.meta // {
        mainProgram = "chatgpt";
      };
      passthru.chatgptWayland = true;
    }
    ''
      mkdir -p "$out/bin"
      makeWrapper ${lib.getExe chatgpt} "$out/bin/chatgpt" \
        --set-default NIXOS_OZONE_WL 1
      ln -s ${chatgpt}/share "$out/share"
    ''
