{
  perSystem =
    { pkgs, inputs', ... }:
    let
      agenix = inputs'.agenix.packages.default;
    in
    {
      devShells.default = pkgs.mkShellNoCC {
        packages = with pkgs; [
          nil
          statix

          just
          nushell

          agenix
          # agenix with the master identity pulled from bitwarden
          (pkgs.writeShellApplication {
            name = "agenix-bw";
            runtimeInputs = [
              pkgs.bitwarden-cli
              pkgs.jq
              agenix
            ];
            text = ''
              # agenix falls through to `edit` with no file when given only -i
              if (( $# == 0 )); then exec agenix --help; fi

              k=$(mktemp -p "''${XDG_RUNTIME_DIR:-/tmp}" agenix.XXXXXX)
              trap 'rm -f "$k"' EXIT
              if [[ -z ''${BW_SESSION:-} ]]; then
                [[ $(bw status | jq -r .status) == unauthenticated ]] && bw login
                BW_SESSION=$(bw unlock --raw); export BW_SESSION
              fi
              bw get password "''${AGENIX_BW_ITEM:-agenix-master}" > "$k"
              agenix -i "$k" "$@"
            '';
          })
        ];
      };
    };
}
