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
    secrets.hostPubkey = "age1pq18tnt4qcmnwg4s7tvsju3redl9lvfzx73ks0909yy5m8qplv5lljkhj75e4muwhw0w5n7hc62fnyu6klu0pxy9zjkzfrrw9u4n5uxf56ucas0cdw49feldxvc7eg377htq55n0q99hqxep8z2p0dzqazkxp4rqal7pwlraerkexrtj7hp0pvyxe2xexxy92298ychegdsxa94w8ff5lz3qey8kc5gp0qkq390g0gfq923ne3q92nj8lwjwz2fgjztvjufn63w9pun5nye8vkq38zgg3w73nqk3gtcj53sd7h28pjfxlyzm3n0jt55ekweqk0qnngfxw855cefm7tv7tw3n50y2n7kxp2qjqnj7eag95nvflx4ghysyv9yz7r4gz6vg8y63g5jttz52kaxeq5t8mv8597vysj4y633x50tm7gejm69lul9phht5harpxyqn6e80ldvt9gzekcevgwk67ctw9d4l0wg5s4q45pavddjgvfzwk388td63x4yppqszcp2nw8xz6cyydgz2zh3zwgzqtasmwanqfx8ap9kh908xmgtgn3z8pe9ssvesedjqppsgyftkm8w7qshumpwtxr2tavrem8kkmaq83e54xy8kujhwfe6nzjhcqj2c5z3ktym0rcy536q37nezw3pw4728p2g0mr680qnqgamwscdr2vdecrf02pvynuc5r9s3x4xgpdralr6pjgzmkdnzwjtkjyd6qnt7vmyu9nh63k3jy3n83a0vzpcej69ldd9zj6j8plw89hnws2ncxc8g9ph5amqv9xjvlhqyklmt5zql3zqdlq4d5mstyvt63ls7xtgsxaz5ug8zmdwqjhs4fxe0qpk37mqsp9g04tnxuaez9md8vtfd8qnukgsyps8fshd5jxrzw7fhl362p9qsj2aqtvxdvxlhd6yclet8znhxs66senw25scsee6artft54434494r7asa9a96f33qcj5xkxz2c3cufj5pv3lennwgp8ucmk2yz7e9vkey4x9fnrvunhqjgm08p80r5xmj2xfdpygssn7dng2fn7vw0xr38kwxawxhnfzy7qtrx02eu7pqjlvkpldfteku7ps78dxdpnc9kxcerylug9x0c58ecxyt5t7k3lzqak55eq77gt3ff05ehlxq9xy3q8q3pcsk7h3jjc4jp5g3havue3wrukc6z2se9dylsw696d4tzpmrxq6nzy5cuv88pu9gtsp76v67uxgykuh03ydztdusee794vmpagxa080dckj259xw6xepvdtfkg7pgvqj83t275426ntxyjja9skrxmxz4a992pys7le63pm0dvseayvygt5tx5y5eep9fazla93r29huvgf33xkrxmukudvfgjwpfvpd2e54n4gss93tr88fu3vky5ym2mjus8n3yemmz03ljf9g25f4d4jg2zxkjupf5zmsyhvy0gee25fraq8xlu9mys0t6jwqpcn82vd303jg9pm940gajtn4359mnsycrszsqkn4z8xq56286q4tekg7w32qlh0xz2hjeznatuf6u9c6zxk4w4r63ysn6qdr64dlm4gasn889y24nhu32v0wskjqaax74e5t8wdpq3p0z57p4634ehq9cmv6hxsx7ydfkr4thv0k9mjwaaknqkqkngnpcx034hj56wr9dv0guv4hr564r2c5hu83n4jaaq594n4ygd92xxw0888nvwswvnyvxfnxr6phrzvyekdwxgdftz0dm5mpw09gm4vpz6d4m943v2msunmvkqjtce5cthyy9a9dhp0q8v3cu5l3ykeml2xs7hzdcc5e4x2jht3vz9y88hqf5tlkycw8t5xav2tpuwfmdcm8vht94arql8uxxdq78t5702cs5q8umkfay2rm0ha4prs0tvxejz4hwm9lnz90dexgypyn85";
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
