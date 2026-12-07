{ pkgs, ... }: {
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
}
