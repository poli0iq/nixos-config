{ pkgs, ... }:
let
  os = pkgs.stdenv.hostPlatform.parsed.kernel.name;
in
{
  programs.fastfetch = {
    enable = true;

    settings = {
      logo = {
        source =
          {
            linux = "nixos_old_small";
            darwin = "macOS_small";
          }
          .${os};
        padding = {
          top = 1;
          left = 2;
        };
      };

      display = {
        separator = "";
        key.width = 10;
      };

      modules = [
        "title"
        "break"
        {
          type = "os";
          key = "os";
          format = "{pretty-name}";
        }
        {
          type = "host";
          key = "host";
        }
        {
          type = "kernel";
          key = "kernel";
        }
        {
          type = "uptime";
          key = "uptime";
        }
        {
          type = "packages";
          key = "pkgs";
        }
        {
          type = "shell";
          key = "shell";
        }
        {
          type = "display";
          key = "video";
        }
        {
          type = "de";
          key = "de";
        }
        {
          type = "wm";
          key = "wm";
          format = "{process-name}";
        }
        {
          type = "terminal";
          key = "term";
        }
        "break"
        {
          type = "cpu";
          key = "cpu";
          format = "{name} ({core-types} / {cores-physical}c, {freq-max})";
        }
        {
          type = "gpu";
          key = "gpu";
          format = "{name} ({core-count}c)";
        }
        {
          type = "memory";
          key = "memory";
          format = "{used} / {total}";
        }
        {
          type = "disk";
          key = "disk";
          format = "{size-used} / {size-total} ({filesystem})";
        }
        {
          type = "battery";
          key = "bat";
        }
        {
          type = "poweradapter";
          key = "pwr";
        }
      ];
    };
  };

}
