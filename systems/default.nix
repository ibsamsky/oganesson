{
  lib,
  self,
  inputs,
  ...
}:

let
  inherit (lib) elem filterAttrs;

  defaultBuilder = inputs.nixpkgs.lib.nixosSystem;
  serverBuilder = inputs.nixpkgs-small.lib.nixosSystem;

  allHosts = (filterAttrs (_: ty: ty == "directory") (builtins.readDir ./.));
  serverHosts = [
    "argon"
    "neon"
  ];

  builder = host: if elem host serverHosts then serverBuilder else defaultBuilder;
in
{

  flake.nixosConfigurations = builtins.mapAttrs (
    host: _:
    (builder host) {
      specialArgs = { inherit inputs; };
      modules = [
        inputs.disko.nixosModules.disko
        (./. + "/${host}")

        {
          nix.settings.experimental-features = [
            "nix-command"
            "flakes"
          ];
        }
      ]
      ++ builtins.attrValues self.nixosModules;
    }
  ) allHosts;
}
