{
  disko.devices = {
    disk.sda = {
      device = "/dev/disk/by-id/scsi-360470253bc2b4f9986c4cf152e9c9544";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            priority = 1;
            name = "ESP";
            start = "1M";
            end = "512M";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          root = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [ "-f" ];

              mountpoint = "/";
              mountOptions = [ "compress-force=zstd" ];

              subvolumes = {
                home = {
                  mountpoint = "/home";
                  mountOptions = [ "compress-force=zstd" ];
                };
                nix = {
                  mountpoint = "/nix";
                  mountOptions = [
                    "compress-force=zstd:5"
                    "noatime"
                  ];
                };
              };
            };
          };
        };
      };
    };
  };
}
