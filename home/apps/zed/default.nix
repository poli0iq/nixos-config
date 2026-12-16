{ pkgs, lib, ... }:
let
  os = pkgs.stdenv.hostPlatform.parsed.kernel.name;
in
{
  programs.zed-editor = {
    enable = true;

    extensions = [
      "nix"
      "typst"
      "meson"
      "dockerfile"
      "wakatime"
    ];

    userKeymaps =
      lib.optional (os == "linux") {
        # Vim mode turns ctrl-w into a window prefix, override it back
        context = "VimControl && !menu || !Editor && !Terminal";
        bindings.ctrl-w = "pane::CloseActiveItem";
      }
      ++ lib.optional (os == "darwin") {
        # Same as alt-N on Linux: tabs inside a pane, splits elsewhere
        context = "Pane";
        bindings = lib.mergeAttrsList (
          lib.genList (i: {
            "cmd-${toString (i + 1)}" = [
              "pane::ActivateItem"
              i
            ];
          }) 9
        );
      };

    userSettings = {
      title_bar.show_sign_in = false;
      edit_predictions.allow_data_collection = "no";

      base_keymap = "VSCode";

      telemetry = {
        diagnostics = false;
        metrics = false;
        anthropic_retention = false;
      };

      vim_mode = true;

      languages.Nix.language_servers = [
        "nixd"
        "!nil"
      ];

      lsp = {
        nixd = {
          binary.path = lib.getExe pkgs.nixd;
          settings.formatting.command = [ (lib.getExe pkgs.nixfmt) ];
        };

        clangd.binary = {
          path = lib.getExe' pkgs.clang-tools "clangd";
          # Pick up headers from whatever compiler we have, see nvf/default.nix
          arguments = [ "--query-driver=**" ];
        };

        gopls.binary.path = lib.getExe pkgs.gopls;

        rust-analyzer.binary.path = lib.getExe pkgs.rust-analyzer;

        tinymist = {
          binary.path = lib.getExe pkgs.tinymist;
          settings = {
            formatterMode = "typstyle";
            exportPdf = "onSave";
          };
        };

        bash-language-server.binary = {
          # The nixpkgs wrapper already has shellcheck in PATH
          path = lib.getExe pkgs.bash-language-server;
          # An explicit path drops the adapter's default arguments
          arguments = [ "start" ];
        };
      };
    }
    // {
      linux = {
        ui_font_family = "Adwaita Sans";
        ui_font_size = 11;
        buffer_font_family = "Adwaita Mono";
        buffer_font_size = 11;
      };

      darwin = {
        #ui_font_family = ".SystemUIFont";
        ui_font_size = 15;
        buffer_font_family = "Iosevka";
        buffer_font_size = 14;
      };
    }
    .${os};
  };
}
