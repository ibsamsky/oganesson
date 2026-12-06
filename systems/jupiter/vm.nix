{ pkgs, ... }: {
  # `build-vm` options
  # https://github.com/NixOS/nixpkgs/blob/nixos-unstable/nixos/modules/virtualisation/qemu-vm.nix#L435
  virtualisation.vmVariant = {
    hjem.clobberByDefault = true;

    hjem.users.cark.xdg.config.files = {
      "niri/config.kdl".text = ''
        include "vm.kdl"
      '';
      "niri/vm.kdl".text = ''
        input {
            mod-key "Alt"
        }

        // render cursor in software to prevent freezing with virtio-gpu/GTK
        debug {
            disable-cursor-plane
        }
      '';
    };

    virtualisation = {
      memorySize = 3 * 1024;
      cores = 8;

      qemu = {
        forceAccel = true;

        package = pkgs.qemu;

        # fix niri EGL rendering
        options = [
          "-vga none"
          "-device virtio-vga-gl,hostmem=4G"
          "-display gtk,gl=on"
        ];
      };
    };
  };
}
