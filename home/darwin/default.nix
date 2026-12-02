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
}
