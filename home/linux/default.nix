{ pkgs, config, ... }:
{
  imports = [
    ./solaar.nix

    ../apps/vscode
    ../apps/firefox.nix
  ];

  home = {
    homeDirectory = "/home/${config.home.username}";

    sessionVariables.NIXOS_OZONE_WL = 1;
  };

  home.packages = with pkgs; [
    # utils
    xdg-utils
    wl-clipboard
    bubblewrap

    # dev
    valgrind
    strace

    # apps
    gimp3
    libreoffice

    # fonts
    font-awesome
    dejavu_fonts
    nerd-fonts.symbols-only
  ];

  # nicely reload system units when changing configs
  # and also set global session variables in a way
  # that they will also be available to user services and all started programs,
  # not just those that was started via shell
  systemd.user = {
    startServices = "sd-switch";
    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
      NIXOS_OZONE_WL = 1;
    };
  };

  services.ssh-agent.enable = true;

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";
    };
  };

  fonts.fontconfig.enable = true;

  qt = {
    enable = true;
    platformTheme = {
      name = "xdgdesktopportal";
      package = with pkgs; [
        qadwaitadecorations
        qadwaitadecorations-qt6
      ];
    };
    style.name = "adwaita-dark";
  };

  programs.mangohud = {
    enable = true;
    settings = {
      gpu_status = true;
      gpu_temp = true;
      gpu_core_clock = true;
      gpu_mem_clock = true;
      gpu_power = true;

      cpu_status = true;
      cpu_temp = true;
      cpu_mhz = true;
      cpu_power = true;

      ram = true;
      vram = true;

      fps = true;
      frametime = true;

      throttling_status = true;

      text_outline = true;

      gpu_name = true;
      vulkan_driver = true;
      wine = true;
      winesync = true;
      present_mode = true;
      gamemode = true;

      frame_timing = true;

      font_scale = 1.5;
      font_file = "${pkgs.adwaita-fonts}/share/fonts/Adwaita/AdwaitaMono-Bold.ttf";
    };
  };
}
