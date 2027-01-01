{ lib, pkgs, ... }:
{
  home.packages = [ pkgs.crossdesk ];

  # xdg-desktop-portal 只从 app-<id>.service 推导 app_id，权限条目依赖这个单元名。
  systemd.user.services.app-crossdesk = {
    Unit = {
      Description = "CrossDesk remote desktop host";
      After = [
        "graphical-session.target"
        "xdg-permission-store.service"
      ];
      PartOf = [ "graphical-session.target" ];
      Wants = [ "xdg-permission-store.service" ];
    };
    Service = {
      # KDE mega-auth 同时覆盖抓屏和远程输入，连接时不再要求本机确认。
      ExecStartPre = "${lib.getExe pkgs.flatpak} permission-set kde-authorized remote-desktop crossdesk yes";
      ExecStart = "${lib.getExe pkgs.crossdesk} --autostart";
      Restart = "always";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
