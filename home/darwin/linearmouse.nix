{ pkgs, ... }: {
  home.packages = with pkgs; [
    # 7zz unpacks xattrs from the APFS dmg as regular "file:xattr" files,
    # which breaks the code signature seal.
    (linearmouse.overrideAttrs {
      postInstall = ''
        find $out -name '*:com.apple.*' -delete
      '';
    })
  ];

  home.file.".config/linearmouse/linearmouse.json" = {
    force = true;
    text = builtins.toJSON {
      "$schema" = "https://schema.linearmouse.app/0.12.0";
      # All matching schemes are merged in order.
      schemes = [
        {
          "if".device.category = "mouse";
          scrolling = {
            reverse.vertical = true;
          };
        }
        {
          # MX Master 3S
          "if".device = {
            category = "mouse";
            vendorID = "0x46d";
            productID = "0xb034";
          };
          scrolling.distance.vertical = "72px";
          logitech.highResolutionWheel = true;
          buttons.gesture = {
            enabled = true;
            threshold = 50;
            trigger.button = {
              kind = "logitechControl";
              controlID = 195;
              productID = 45108;
              serialNumber = "1C37CDBB";
            };
            actions = {
              # These are the defaults.
              up = "missionControl";
              down = "appExpose";
              left = "missionControl.spaceLeft";
              right = "missionControl.spaceRight";
            };
          };
        }
      ];
    };
  };
}
