{ config, lib, pkgs, ... }:

{
  # Hyprland compositor
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # Expose /dev/i2c-* to the i2c group for DDC/CI monitor brightness control.
  hardware.i2c.enable = true;

  # XDG portals
  xdg.portal.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  # Wayland environment variables
  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS = "1";
    NIXOS_OZONE_WL = "1";
    WLR_RENDERER_ALLOW_SOFTWARE = "0";
  };

  # System packages for Hyprland environment
  environment.systemPackages = with pkgs; [
    dunst
    libnotify
    gpu-screen-recorder-gtk # GUI app for screen recorder
    papirus-icon-theme
  ];

  # Screen Recorder
  programs.gpu-screen-recorder.enable = true;
}
