{
  appimageTools,
  runCommandCC,
  snipaste,
}:
let
  inherit (snipaste) pname version src;

  # Snipper 主窗口以 override-redirect 创建，KWin 不会将其纳入窗口管理，截图时
  # Wayland 键盘焦点仍留在终端；KWin 的 XWayland eavesdropping 会把带修饰键的
  # 按键同时发给 XWayland，导致 Ctrl+C 穿透到终端。该 preload 移除 Snipper 的
  # override-redirect 标志，让它成为可被 KWin 激活的普通窗口。
  # 配套的“强制 Snipper 全屏” KWin 窗口规则需在桌面环境中自行配置。
  snipperManaged = runCommandCC "snipaste-snipper-managed" { } ''
    mkdir -p $out/lib
    $CC -shared -fPIC -O2 -o $out/lib/libsnipaste-snipper-managed.so ${./snipper-managed.c}
  '';

  # checkrt/exec.so 在 execve 包装中调用 dlsym/malloc 等非 async-signal-safe 函数，
  # Snipaste 通过 QProcess 启动 wlhelper 时子进程可能死锁，导致剪贴板服务未注册。
  # 因此解包时移除对 exec.so 的 LD_PRELOAD 注入。
  # https://github.com/Snipaste/feedback/issues/3825
  contents = appimageTools.extract {
    inherit pname version src;
    postExtract = ''
      substituteInPlace $out/apprun-hooks/linuxdeploy-plugin-checkrt.sh \
        --replace-fail \
          'export LD_PRELOAD="$APPDIR/checkrt/exec.so:''${LD_PRELOAD}"' \
          ': # checkrt/exec.so can deadlock QProcess children after fork'

      install -Dm444 ${snipperManaged}/lib/libsnipaste-snipper-managed.so \
        $out/usr/lib/libsnipaste-snipper-managed.so
      printf '\nexport LD_PRELOAD="$APPDIR/usr/lib/libsnipaste-snipper-managed.so''${LD_PRELOAD:+:$LD_PRELOAD}"\n' \
        >> $out/apprun-hooks/linuxdeploy-plugin-checkrt.sh
    '';
  };
in
appimageTools.wrapAppImage {
  inherit
    pname
    version
    src
    contents
    ;

  extraInstallCommands = ''
    install -d $out/share/{applications,icons}
    install -m 444 ${contents}/Snipaste.desktop $out/share/applications/${pname}.desktop
    cp -r ${contents}/usr/share/icons/* -t $out/share/icons/
    substituteInPlace $out/share/applications/${pname}.desktop \
      --replace-warn 'Exec=Snipaste' 'Exec=${pname}'
  '';

  inherit (snipaste) meta;
}
