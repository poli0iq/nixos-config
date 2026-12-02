{ config, lib, ... }:
{
  home.homeDirectory = "/Users/${config.home.username}";

  # y-xkb-ru-rulemak from ysoftwareab/xkb-for-macos,
  # plus Colemak keymaps under Command.
  home.activation.installRulemak = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    dest="$HOME/Library/Keyboard Layouts/Rulemak.bundle"
    run mkdir -p "$HOME/Library/Keyboard Layouts"
    run rm -rf "$dest"
    run cp -R ${./Rulemak.bundle} "$dest"
    run chmod -R u+w "$dest"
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
