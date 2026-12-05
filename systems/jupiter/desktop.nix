{ lib, pkgs, ... }:

{
  # configure keyboard layout (X and Wayland)
  services.xserver.xkb = {
    layout = "us";
    options = "";
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
  };

  # desktops/compositors
  services.desktopManager.gnome.enable = true;
  programs.niri = {
    enable = true;
    useNautilus = false;
  };

  # fix niri-session environment setup from greetd
  systemd.user.services.niri.enableDefaultPath = false;

  # idle lock and monitor poweroff
  systemd.user.services.swayidle = {
    description = "idle lock and monitor power-off for niri";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart =
        let
          swaylock = lib.getExe pkgs.swaylock;
        in
        "${lib.getExe pkgs.swayidle} -w timeout 300 '${swaylock} -f' timeout 900 'niri msg action power-off-monitors' lock '${swaylock} -f' before-sleep '${swaylock} -f'";
      Restart = "on-failure";
    };
  };

  # night light
  systemd.user.services.gammastep = {
    description = "night light for wayland";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${lib.getExe pkgs.gammastep} -t 3000:6500 -m wayland -l geoclue";
      Restart = "on-failure";
    };
  };

  programs = {
    firefox = {
      enable = true;
      # don't pull in speechd
      wrapperConfig.speechSynthesisSupport = false;
    };

    nm-applet.enable = true;

    vscode = {
      enable = true;
      package = pkgs.vscodium;
      extensions = with pkgs.vscode-extensions; [
        jnoortheen.nix-ide
        mkhl.direnv
        rust-lang.rust-analyzer
        tamasfe.even-better-toml
        usernamehw.errorlens
      ];
    };
  };

  environment.systemPackages = with pkgs; [
    alacritty
    brightnessctl
    gammastep
    ghostty
    mako # TODO: wrapper
    pavucontrol
    playerctl
    quickshell
    waybar
    wl-clipboard
    xwayland-satellite
  ];
}
