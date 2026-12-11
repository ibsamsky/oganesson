{
  modulesPath,
  inputs,
  config,
  pkgs,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")

    inputs.sbz.nixosModules.default

    ../../modules/nixos/mixins/btrfs.nix

    ./disko.nix
    ./hardware-configuration.nix
    ./minecraft.nix
    ./network.nix
  ];

  oganesson = {
    profiles.server.enable = true;
    secrets.hostPubkey = "age1pq1tlesa2wq9tzyvq4mpsk4cs7thunn2gcvj4uepzfl7gjr5v60wuazjek8dzzf39fmurzmq2rlqr9cqxhzj2ul09fek9ag69f3dfxvg0dcgzwg8j7nyxzkkpyjktdpf6d9edvl3s6t99r50y3z07ftrzqekd2yjdhzsqqza2v0v92vhmz6thpqpxs3f35a4yeggu3xryekfc5tsmz7p94thpv3f7um48pv4ppy4qzay68sna47hy434phpqg72rz0cdwyjj9am3sjpfrytdnfedx9xgf8tj45mxm3plquk8c5rc0cv6txwzp5dqy7p528e9r26ef5kckq8ghpqccyc4kej3p683qfutjwywkytm6tyx5rcwh9hff5e4jjkx0p26z92dp3n4496rpg4cv7hfj4dkuard3teguxnwznnydhcs6ypye9hhmwsg6ru8qplv5hnkygtckqpl08mj4pnewsus27fmy2kcnzt80wcn5hdvfk7zj5dyxq5cdqzsnypcy7rsv2tzg70t3ast25flyjgn7dhwvf4fdxamxfjwgcgv5fv0d7jnsewnwq2zc5qhjtzd6sq9s7a2zj52kky6cvlgnre6ug92e67ju9q52wuqjn7s3rt3ua227592986xfx9vsjnthq9sqgsnr6gkmkxedyjtv2q7g6uuv3yyw6yj0aqzcghc69uh4tmktqf84605pdrkp8x8jdccy2y9ywjq6ds9gq2vx4vddt9kvvngr3tqudpksj07g0tpemdwjqryxxey40z5rf2m94kjgj54sr3c59myw92zp9c8qfp5ymnqvvgfm9q3latvscvlg4qctzn2nuxvdqp47myc5g7v24ahw5ufj2qxa84pqv5xz7q570nufe89pfql4at4ggee86wqnqaay5eup5f3ej4w2ec4qxtpquayqdx54drfznjd2fzynfft2hsugjzuvs2fdthnw8us0pxqxas5fz7m53t36n8wtwrfndudjm6h9z0r9dnlpkvf0qjy0qcyv56ga6ty7zmgf8zn6unz4ja4ycnvd2vdjntvrfs80nxksh0gz50p7al63gekg0gjyex8nf0mr80kpddmqmkqhy52y3pg6phu9cdhgm7fh53yqvgkua5xd4x6f8z46qvtfjy64ukdfdsgfaccg4k99430gp4k4hnt3az40k7nwpd3qajfz62yf8vqf8lwj5qpsvs09vslp4r3jqr2the5dq6e9z8pk3rzaktnlm2nm2kzec4s0xc2wfm6mrjp3amzd4jkcvltqm8thr7zmfgha9xj2lc20n88240davkue36ehrreum8p8rucmzye2dzzu56m3cz0a4qfd95fwuxnyd0w99eywef9sctztxxtwv6l94933tycjxf33myhnpsrq4rcjswsenrnyhgq26qh380yxwxludzutym38xmvh8xju4yzr9dr2tqulqgxastqz6nk3e7lq7whsuzs9denv3xvc39ylfkxklaaecnq99paescqvsadwqexztredd2s4n5evvrj7zd50ufvearq6j7gpfucm54fkdd5aueff6f8accqejzydkphv80kjwuld2u3kgdqxjmshyx8pdmjav2kwu234uqatnua7ykpgtapy5kz28ak9wvz9efyupkekq8505vxvnq5q4srg5znpwvrsc5y6f9gg7apqnvxpev4ghc4nj68talz22hpp4e4ngm62t3jnftkg34pymlgdf883axqjmetygfkgrcesm6zjn92d34td6yssvsyxpu2wu5z8znpxvt47vcyhsv90a4cg8ep25kzxxvfxunw8ykpfpjwrzyt62653w6qjxh0lycl595reqt6rjdy7ey2th49hr3jyckm3mq7634ukfqf5l6qq3h8rfj67a2m9u446v32vqx5u8m2vumcxspv7jf9500k2qx";
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

  zramSwap.enable = true;

  boot.loader.systemd-boot = {
    enable = true;
    consoleMode = "auto";
  };
  boot.loader.efi.canTouchEfiVariables = true;

  environment.systemPackages = with pkgs; [
    broot
    btop
    nh
    tmux
  ];

  time.timeZone = "America/New_York";

  age.secrets.nix-tokens.file = ./secrets/nix-tokens.age;

  nix.extraOptions = "!include ${config.age.secrets.nix-tokens.path}";

  programs = {
    git = {
      enable = true;
      # system-level git config
      config = {
        core.compression = 8;
        diff.algorithm = "minimal";
        init.defaultBranch = "main";
      };
    };

    vim = {
      enable = true;
      defaultEditor = true;
    };
  };

  services.sbz.enable = true;

  users.users = {
    root.openssh.authorizedKeys.keys = [
      # .ssh/keys/oci-ampere-fki5na.pub
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDLEZAUiOVKUPLkmK5grutbZVKUtTsUIEPPVFjMJMnlA8r6e7eUKuXefVCZ04A/F0yCNHZDHWbGEXPHjjSaoAl5/MFi8yp2ruCXBLa+XsvSYv1cy+cwVhpZxW8rC4qrTRjVqbTdhW2feCNCfgSMrSfOmfIuUJ/YCMKmj/c0gKzIdY6WQwWoJR7tSVykYj5UlPyb8Yn6Zw1UTQad+Pn6y7V/B9o79Xg9On5HyaTs1np5PTeVWHYqKlpG8VQTgA5p9jNE4e5Lgm5A4eEJakIk4WabU5gs7yPYaQmLxdteHmmCupZrBQmS/FhBB7b0+oEHJXhYqnUWeV9dUcNQl4XLoNsh root@jupiter"
    ];
  };

  powerManagement.cpuFreqGovernor = "performance";

  system.stateVersion = "26.05";
}
