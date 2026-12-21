{ pkgs, ... }:

{
  gtk = {
    enable = true;
    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };
  };

  # Walker app launcher
  programs.walker = {
    enable = true;
    runAsService = true;

    config = {
      providers = {
        default = [
          "desktopapplications"
          "runner"
          "calc"
        ];

        empty = [
          "desktopapplications"
        ];
      };
    };
  };

  # Walker enables Elephant; its module owns the package and backend service.
  programs.elephant.installService = true;

  home.packages = [
    (pkgs.makeDesktopItem {
      name = "system-suspend";
      desktopName = "Suspend";
      comment = "Suspend the system to RAM";
      icon = "system-suspend";
      exec = "systemctl suspend";
      categories = [ "System" ];
      terminal = false;
    })
    (pkgs.makeDesktopItem {
      name = "system-hibernate";
      desktopName = "Hibernate";
      comment = "Hibernate the system to disk";
      icon = "system-suspend-hibernate";
      exec = "systemctl hibernate";
      categories = [ "System" ];
      terminal = false;
    })
  ];
}
