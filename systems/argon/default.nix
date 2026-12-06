{ modulesPath, pkgs, ... }:

{
  imports = [
    (modulesPath + "/virtualisation/proxmox-lxc.nix")

    ./hardware-configuration.nix
    ./network.nix

    ./services
  ];

  oganesson = {
    profiles.server = {
      enable = true;
      systemUser = "argon";
    };
    secrets = {
      hostPubkey = "age1pq1kvmmh3tfn4zc2r037ks97umj8y9p394pjw7r3366v5xwcmz5gry8gk4e5tscskmkyr8eqqc4v3u2gdvktdtpsrckv4wm9w2l302m5g53qt95trapzy6hcgqrdpnjnshkz8m4xezf4jx2n2237ve6ex48v7smkuadqqqxydj6we3rzhdr4vpkyyt4pdt0z353ycf969fexelmfn9pvugkf2csz3pfp42erdkt23w4gv4frq430v45n646v7t85cm322kj6f7t3444y5ugehjvja0r820dx2r83vn2z9acglf8npr3hv8ykasywcfr86qfy5r9fz3v7vsuswue2mc6rxrznsl4sem27z5s5u5jyfdq3n3yw56dps4e7gls54nx6tee0dhhvdy0fq5kw4jkjpt4a7pjpjlcw76uy9zk0377nw5ldaz9nk3kn50ppgs7lzq066c0qta26n3kgp9a53nu98qw66tpuqdfq7hffwupc7mqnq80r7gxkwkqqgcegrmekacl0xh69vn7lz35tuhuhkalsckz6ceqmxp8y53ehtzvk2573saayymcag2jv8fg6scfhvk8n2plz7y86qmd9rpyh5hpscnn8n2n243je69q9hyeyen9k56mggekzvqcyea0ttx8fapyj60skurvazzkjzal9u4cmk6gc0dczhpdj3dps5qc92eypjrnzl9nnzkdm3tgfy5k095rqkke0vgz0y2ewcjmly3mwezv3mz9scyy4pet3y8khvjmut952qcets4g2t6xe9u6cx5fsauuz9hh5rsmpsprwqz7v67xn9yhm32j05tzp30xrxzy5zrpvgryknpuc4km5fpyu25429xpvcyjk4xvsvqpx8raqaejnkuqvuq47tundsx8fzzme3d2lw70zxrxt9s5kt8shw0dmqlc9kvanseq8dpp0hvwt8udysnyvy6jvlde2lgzfnts5f3znxcv3a4ghez94vmzd8zf8pn309c4t9pqjukg0kdyq93mw4ngudles2nfkd3z7ac852xu3djpxqcgqg35jly63gxz050z3dwc2quavxk9e5vsaxd9wh7djvrt2y9rmkpuvr2twxlpqmhvrnu2mx53lyrcjsjkdkph3dg09ru0zjqh7y4v68xtnakrjheeg6h2pge3v6drrnpzu9n5p5w83wy9n0pmaqgjuxfq35r5qtavhwj5r8x3h3au6g3zs5dpj24tkeqrhv7aezeeqstuhmlvn7ff55y843dr2cjhkc42xdrs4ja7y5ywp9cus425ev7vne0qrnf3k02m4jlpwf62ptwf90q8dta2cjwj3x404spp3rz6znhnxr0adyu977yhvjpg944422svdkqcsr4dcppw3jdr7x9uflt8pt55wcmzy8979c6jn74v6yx9pkkgz26h9j0ee8zayv7q977jt3xhs874txc5kjmuquenvtz94anzgem68qp54ze97na9aaxjva23jvs8f9eh8qwpfgmrh0e9npasfpu6zvhtjym3kftsts6mh2swgq5ca9sn6ve8jzpzjkwgywkhhs3pva2dzsc58s4rru7st5lj8sjqfqk54fc83lthw06shlc9dzv70wj0keu5ep62hg8fg55200z3uryy6gduynnsm77cvlqcvd0p9x0607quqggcawusn5a62wf4532sj4a9s66ephrr88c3yrpcrjhmnsdt8h9e7lt9vqz65f6fk7m66jpv3nnnuwgjexcvprhlk60d4cd2z02jdg7ehsryylvzdycpgejqfezs9frpf4p99q262jerrj79rm38p3kx335k8w7jkyhd9zqn030dazatf96va0a4t0lqpq4vh0gf4d7mfzwkt88a7yc3hqvju2f2ayvejlqurdtdvux5xtuf2jtgd2t9pjt4wl68s2z4s74hy533n9rl";
      storageName = "argon";
    };
  };

  time.timeZone = "America/New_York";

  system.autoUpgrade = {
    allowReboot = true;
    rebootWindow = {
      lower = "03:00";
      upper = "05:00";
    };
  };

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    broot
    gitMinimal
    nh
    tmux
  ];

  programs = {
    vim.enable = true;
  };

  users.users.argon.extraGroups = [
    "media"
    "wheel"
  ];

  virtualisation.oci-containers.backend = "podman";

  users.groups.media.gid = 2000;

  system.stateVersion = "26.05";
}
