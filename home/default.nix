{
  pkgs,
  lib,
  config,
  ...
}:
let
  os = pkgs.stdenv.hostPlatform.parsed.kernel.name;
in
{
  programs.home-manager.enable = true;

  nixpkgs.config.allowUnfree = true;

  imports = [
    ./account.nix

    ./nvf

    ./starship

    ./apps
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";

    # It's annoying and useless since I already have status in fish
    DEVENV_TUI = false;
  };

  home.packages = with pkgs; [
    # utils
    jq
    ripgrep
    pdfgrep
    file
    android-tools
    socat

    # dev
    clang
    gnumake
    cargo
    rustc
    (python3.withPackages (
      ps: with ps; [
        ipython
      ]
    ))
    gdb
    wakatime-cli

    # ctf
    nmap
    netcat-gnu
    (rizin.withPlugins (
      ps: with ps; [
        rz-ghidra
        sigdb
      ]
    ))
  ];

  programs.fzf = {
    enable = true;
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Polina Vishneva";
        email =
          {
            personal = "poli@0iq.dev";
            work = "polina@unikraft.com";
          }
          .${config.accountType};
      };

      rebase = {
        autosquash = true;
      };

      init.defaultBranch = "main";

      sendemail = lib.mkIf (config.accountType == "personal") {
        smtpuser = config.programs.git.settings.user.email;
        smtpserver = "0iq.dev";
        smtpencryption = "tls";
        smtpserverport = 587;

        suppresscc = "all";
        confirm = "always";
      };

      # Unbreak mouse scrolling
      core.pager = "less -+X";
    };
  };

  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "ssh";
      prompt = "enabled";
    };
  };

  programs.tmux = {
    enable = true;

    mouse = true;
    keyMode = "vi";
    baseIndex = 1;
    clock24 = true;
    escapeTime = 1;
    historyLimit = 20000;
    terminal = "tmux-256color";

    extraConfig = ''
      set -g repeat-time 0

      bind -r h select-pane -L
      bind -r j select-pane -D
      bind -r k select-pane -U
      bind -r l select-pane -R

      bind -r H resize-pane -L 2
      bind -r J resize-pane -D 2
      bind -r K resize-pane -U 2
      bind -r L resize-pane -R 2

      bind Tab last-window
    '';
  };

  programs.htop = {
    enable = true;
    settings = {
      color_scheme = 0;
      cpu_count_from_one = 0;
      delay = 15;

      highlight_base_name = 1;
      highlight_megabytes = 1;
      highlight_threads = 1;

      show_cpu_frequency = 1;
      show_cpu_temperature = 1;
    }
    // (
      with config.lib.htop;
      leftMeters [
        (bar "AllCPUs2")
      ]
    )
    // (
      with config.lib.htop;
      rightMeters [
        (bar "Memory")
        (bar "Swap")
        (text "Tasks")
        (text "LoadAverage")
        (text "Uptime")
        (text "Systemd")
        (text "DiskIO")
        (text "NetworkIO")
      ]
    );
  };

  home.stateVersion = "26.11";

  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      set fish_cursor_default block
      set fish_cursor_insert line
      set fish_cursor_replace_one underscore
      set fish_cursor_visual block

      # Disable greeting
      set fish_greeting

      set fish_key_bindings fish_vi_key_bindings

      # Unfuck Shift-Tab (fzf integration remaps it)
      bind --erase shift-tab
      bind -M insert --erase shift-tab

      # Clear the scrollback on Ctrl-l
      bind ctrl-l 'clear; commandline -f repaint'
      bind -M insert ctrl-l 'clear; commandline -f repaint'
    '';

    functions = {
      # Render the short version of the prompt
      # TODO: maybe show the command status (would have to use a postexec hook)
      starship_transient_prompt_func = ''
        starship module character
      '';
    };
  };

  programs.rbw = {
    enable = true;
    settings = {
      base_url = "https://bw.stupid.fish";
      email = "poli@0iq.dev";
      pinentry =
        {
          linux = pkgs.pinentry-gnome3;
          darwin = pkgs.pinentry_mac;
        }
        .${os};
    };
  };

  # E.g. for "command not found"
  programs.nix-index.enable = true;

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

  programs.numbat = {
    enable = true;

    settings = {
      edit-mode = "vi";
    };

    initFile = ''
      use units::currencies

      unit k = thousand
      unit kk = million

      # Define RSD currency
      @name("Serbian dinar")
      @url("https://en.wikipedia.org/wiki/Serbian_dinar")
      @aliases(serbian_dinars, RSD: short, rsd)
      unit serbian_dinar: Money = USD / 100 # Rough but OK
    '';
  };

  programs.direnv.enable = true;

  programs.devenv.enable = true;
}
