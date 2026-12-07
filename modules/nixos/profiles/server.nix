{ lib, ... }:

{
  flake.nixosModules.default =
    { config, ... }:
    let
      cfg = config.oganesson.profiles.server;
    in
    {
      options.oganesson.profiles.server = {
        enable = lib.mkEnableOption "common configurations for server systems";
        systemUser = lib.mkOption {
          type = lib.types.str;
          default = config.networking.hostName;
          defaultText = lib.literalExpression "config.networking.hostName";
          description = "The unprivileged user to be used for most operations on the server.";
        };
      };

      config = lib.mkIf cfg.enable {
        # save some space
        documentation.enable = false;
        fonts.fontconfig.enable = false;

        # only allow users in the wheel group to use sudo
        security.sudo.execWheelOnly = lib.mkDefault true;
        security.sudo.extraConfig = ''
          Defaults lecture = never
        '';

        # prevent full /boot partition
        boot.loader.grub.configurationLimit = lib.mkDefault 5;
        boot.loader.systemd-boot.configurationLimit = lib.mkDefault 5;

        nix.settings = {
          min-free = lib.mkDefault (1024 * 1024 * 1024); # 1G
        };

        nix.optimise = {
          automatic = true;
          dates = [ "04:00" ];
        };

        nix.gc = {
          automatic = lib.mkDefault config.nix.enable;
          dates = lib.mkDefault "*/6:00"; # every 6 hours
          options = lib.mkDefault "--delete-older-than 5d";
        };

        system.autoUpgrade = {
          enable = true;

          dates = "hourly";
          randomizedDelaySec = "10m";
          flake = "github:ibsamsky/oganesson";
          channel = null;
        };

        # unprivileged user for most operations
        users.users.${cfg.systemUser} = {
          isNormalUser = true;

          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINZNPBrq6mhWKWuz3M+417DeZ9LEbkQNrmCSa4bWUNFX jupiter"
          ];
        };

        # better TCP congestion control
        boot.kernel.sysctl = {
          "net.core.default_qdisc" = "fq";
          "net.ipv4.tcp_congestion_control" = "bbr";
        };
      };
    };
}
