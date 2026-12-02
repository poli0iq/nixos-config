{
  pkgs,
  lib,
  inputs,
  ...
}:
{
  xdg.configFile."mozilla/firefox/default/chrome/firefox-gnome-theme".source =
    inputs.firefox-gnome-theme;

  programs.firefox = {
    package = pkgs.firefox.override {
      nativeMessagingHosts = with pkgs; [
        gnomeExtensions.gsconnect
        gnome-browser-connector
      ];
    };

    profiles.default = {
      extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
        gsconnect
        gnome-shell-integration
      ];

      settings = {
        # GNOME fonts
        "font.default.x-western" = "sans-serif";
        "font.name.sans-serif.x-western" = "Adwaita Sans";
        "font.name.serif.x-western" = "DejaVu Serif";
        "font.name.monospace.x-western" = "Adwaita Mono";

        "font.default.x-cyrillic" = "sans-serif";
        "font.name.sans-serif.x-cyrillic" = "Adwaita Sans";
        "font.name.serif.x-cyrillic" = "DejaVu Serif";
        "font.name.monospace.x-cyrillic" = "Adwaita Mono";

        # The default is 2 (which means "only if inside flatpak")
        "widget.use-xdg-desktop-portal.file-picker" = 1;
      };

      userChrome = ''
        @import "firefox-gnome-theme/userChrome.css";
      '';
      userContent = ''
        @import "firefox-gnome-theme/userContent.css";
      '';
      # Betterfox has to come after the theme to be able to override it
      extraConfig = lib.mkBefore (
        builtins.readFile "${inputs.firefox-gnome-theme}/configuration/user.js"
      );
    };
  };
}
