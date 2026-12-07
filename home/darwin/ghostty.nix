{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.ghostty = {
    enable = true;
    package = pkgs.ghostty-bin;

    settings = {
      font-family = "Iosevka";
      font-size = 14;

      background-opacity = 0.95;
      background-blur = "macos-glass-regular";
    };
  };

  # clear(1) sends E3 before ED 2, and Ghostty scrolls the screen into
  # the scrollback on ED 2 at a prompt, so E3 has to come last.
  programs.fish.functions = lib.mkIf config.programs.fish.enable {
    clear = "printf '\\e[H\\e[2J\\e[3J'";
  };
}
