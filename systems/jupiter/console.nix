{ pkgs, ... }:

let
  themes = import ../../data/themes.nix;

  # map a base16/base24 palette onto ANSI slots 0-15 using the mapping from
  # https://github.com/tinted-theming/base24/blob/main/styling.md, with fallbacks for base16 themes
  # that don't define all 24 colors.
  mkColors =
    name:
    let
      p = themes.${name}.palette;
      c = k: p."base${k}";
      bright = k: fallback: p."base${k}" or (c fallback);
    in
    map c [
      "00"
      "08"
      "0B"
      "0A"
      "0D"
      "0E"
      "0C"
      "05"
    ]
    ++ [
      (c "03")
      (bright "12" "08") # bright red
      (bright "14" "0B") # bright green
      (bright "13" "0A") # bright yellow
      (bright "16" "0D") # bright blue
      (bright "17" "0E") # bright magenta
      (bright "15" "0C") # bright cyan
      (c "07")
    ];
in
{
  console = {
    earlySetup = true;

    colors = mkColors "chalk";
    font = "cozette6x13";

    packages = [ pkgs.cozette ];
  };
}
