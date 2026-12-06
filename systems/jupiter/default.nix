{
  inputs,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    inputs.hjem.nixosModules.default

    ../../modules/nixos/mixins/btrfs.nix

    ./console.nix
    ./desktop.nix
    ./hardware-configuration.nix
    ./hjem

    # toggle vm-specific options, remove for bare metal
    ./vm.nix
  ];

  oganesson = {
    activation-diff.enable = true;
    profiles.graphical.enable = true;
    # TODO: replace with real key
    secrets.hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL0XgdKFFKkfZIlDDUz9oRjO31MLlRVrVsU7DwpU0rZd jupiter";
  };

  # use latest kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # btrfs mount options
  fileSystems = {
    "/".options = [ "compress=zstd" ];
    "/home".options = [ "compress=zstd" ];
    "/nix".options = [
      "compress=zstd:5"
      "noatime"
    ];
  };

  zramSwap.enable = true;
  systemd.oomd = {
    enable = true;

    # from https://github.com/NixOS/nixpkgs/blob/nixos-26.05/nixos/modules/system/boot/systemd/oomd.nix: fedora defaults
    enableRootSlice = true;
    enableUserSlices = true;
  };

  hardware.graphics.enable = true;

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot = {
    enable = true;

    consoleMode = "auto";
    netbootxyz.enable = true;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  services.bootvine.enable = true;

  networking.hostName = "jupiter";

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  time.timeZone = "America/New_York";

  # allow unfree packages as needed
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ ];

  programs.vim = {
    enable = true;
    defaultEditor = true;
  };

  # display manager
  services.greetd = {
    enable = true;

    useTextGreeter = true;
    settings = {
      default_session.command = "${lib.getExe pkgs.tuigreet} -t --time-format '%a, %d %b %Y - %I:%M:%S%P' -r --remember-user-session --asterisks -g 'Welcome to NixOS!' -c $SHELL";
    };
  };

  # location
  services.geoclue2.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  security.polkit.enable = true;
  security.pam.services.swaylock = { };
  services.gnome.gnome-keyring.enable = true;

  users.users.cark = {
    isNormalUser = true;
    # TODO: agenix + hashedPasswordFile
    initialHashedPassword = "$y$j9T$GOa6jtaMbTB.dmg1JCbk51$gsCZ1jTjhZzTCnIfTtEphlfJKp1i1rHCDpWXg4VDq61";
    extraGroups = [
      "video" # brightnessctl
      "wheel" # Enable ‘sudo’
    ];
    packages = [ ];
  };

  services.openssh.enable = true;

  # realtime scheduling for pipewire
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  services.power-profiles-daemon.enable = true;

  # charge thresholds (not supported by PPD)
  systemd.tmpfiles.rules = [
    "w /sys/class/power_supply/BAT0/charge_control_start_threshold - - - - 75"
    "w /sys/class/power_supply/BAT0/charge_control_end_threshold - - - - 80"
  ];

  services.fwupd.enable = true;

  wrappers = lib.genAttrs [ "fuzzel" "git" "hyfetch" ] (lib.const { enable = true; });

  environment.systemPackages = with pkgs; [
    bat
    broot
    btop
    direnv
    eza
    fd
    intel-media-driver
    nh
    nix-direnv
    ripgrep
    rom
    rustup
    vpl-gpu-rt
    zoxide
  ];

  system.stateVersion = "26.05";
}
