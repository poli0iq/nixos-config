{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./ghostty.nix
    ./linearmouse.nix
  ];

  home.homeDirectory = "/Users/${config.home.username}";

  home.packages = with pkgs; [
    # Fonts
    iosevka
  ];

  # Silence the "Last login" message on shell start.
  home.file.".hushlogin".text = "";

  # y-xkb-ru-rulemak from ysoftwareab/xkb-for-macos,
  # plus Colemak keymaps under Command.
  home.activation.installRulemak = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    dest="$HOME/Library/Keyboard Layouts/Rulemak.bundle"
    run mkdir -p "$HOME/Library/Keyboard Layouts"
    run rm -rf "$dest"
    run cp -R ${./Rulemak.bundle} "$dest"
    run chmod -R u+w "$dest"
  '';

  targets.darwin.defaults = {
    NSGlobalDomain = {
      # Unblur the fonts.
      AppleFontSmoothing = 0;

      # Faster key repeat.
      KeyRepeat = 2;
    };

    "com.apple.symbolichotkeys".AppleSymbolicHotKeys = {
      # This replaces the whole dict, and not all the hotkeys are on when missing.
      # TODO: List all the hotkeys, so that nothing needed gets dropped on switch.

      # Move left/right a space, ^<- and ^-> by default.
      "79".enabled = true;
      "80".enabled = true;
      "81".enabled = true;
      "82".enabled = true;

      # Switch to Desktop 1-10, ^[1-90] by default.
      "118".enabled = true;
      "119".enabled = true;
      "120".enabled = true;
      "121".enabled = true;
      "122".enabled = true;
      "123".enabled = true;
      "124".enabled = true;
      "125".enabled = true;
      "126".enabled = true;
      "127".enabled = true;
    };
  };

  # Apply without relogin.
  home.activation.reloadDarwinDefaults = lib.hm.dag.entryAfter [ "setDarwinDefaults" ] ''
    run /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
  '';

  # Remap Caps Lock to Backspace globally.
  launchd.agents.caps-lock-backspace = {
    enable = true;
    config = {
      ProgramArguments = [
        "/usr/bin/hidutil"
        "property"
        "--set"
        (builtins.toJSON {
          UserKeyMapping = [
            {
              # 0x700000039, Caps Lock
              HIDKeyboardModifierMappingSrc = 30064771129;
              # 0x70000002A, Backspace
              HIDKeyboardModifierMappingDst = 30064771114;
            }
          ];
        })
      ];
      RunAtLoad = true;
    };
  };
}
