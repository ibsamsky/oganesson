{
  flake.wrappers.fuzzel = { wlib, ... }: {
    imports = [ wlib.wrapperModules.fuzzel ];
    settings = {
      main = {
        font = "Iosevka:style=Extended:size=10";
        width = 40;
        lines = 10;
        horizontal-pad = 16;
        vertical-pad = 12;
        inner-pad = 2;
        line-height = 20;
      };

      colors = {
        background = "282a3eee";
        text = "c5c8c6ff";
        prompt = "f0c674ff";
        placeholder = "707880ff";
        input = "c5c8c6ff";
        match = "f0c674ff";
        selection = "373b41ff";
        selection-text = "c5c8c6ff";
        selection-match = "f0c674ff";
        counter = "707880ff";
        border = "707880ff";
      };

      border = {
        width = 2;
        radius = 4;
      };
    };
  };
}
