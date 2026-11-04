{
  pkgs,
  lib,
  ...
}:
with pkgs;
{
  xdg.configFile."helix/runtime/queries/gotmpl/injections.scm".text = ''
    ((text) @injection.content
      (#set! injection.language "yaml")
      (#set! injection.combined))
  '';
  home.packages = [
    shellcheck
    bash-language-server
    dockerfile-language-server
    yaml-language-server
    helm-ls
    vscode-json-languageserver
    prettier
    nixfmt
    nil
    clang-tools
    terraform-ls
    gopls
    rustfmt
    shfmt
    typescript-language-server
  ];
  programs.helix.languages = {
    language = [
      {
        name = "bash";
        language-servers = [
          "bash-language-server"
          "buffer-language-server"
        ];
        file-types = [
          "sh"
          "bash"
          "zsh"
        ];
        formatter = {
          command = lib.getExe shfmt;
          args = [
            "-i"
            "2"
            "-"
          ];
        };
        auto-format = true;
      }
      {
        name = "nix";
        auto-format = true;
        formatter = {
          command = lib.getExe nixfmt;
        };
        language-servers = [
          "nil"
          "buffer-language-server"
        ];
      }
      {
        name = "hcl";
        auto-format = true;
        language-id = "terraform";
        language-servers = [
          "terraform"
          "buffer-language-server"
        ];
      }
      {
        name = "tfvars";
        auto-format = true;
        language-id = "terraform-vars";
        language-servers = [
          "terraform"
          "buffer-language-server"
        ];
      }
      {
        name = "rust";
        auto-format = true;
        language-servers = [
          "rust-analyzer"
          "buffer-language-server"
        ];
        formatter = {
          command = lib.getExe rustfmt;
          args = [
            "--edition"
            "2024"
          ];
        };
      }
      {
        name = "go";
        auto-format = true;
        language-servers = [
          "gopls"
          "buffer-language-server"
        ];
      }
      {
        name = "helm";
        language-servers = [
          "helm_ls"
          "buffer-language-server"
        ];
        file-types = [
          "gotmpl"
          { glob = "*.yaml.gotmpl"; }
        ];
      }
      {
        name = "toml";
        file-types = [
          ".editorconfig"
          "toml"
        ];
      }
      {
        name = "yaml";
        language-servers = [
          "yaml-language-server"
          "buffer-language-server"
        ];
        file-types = [ "yaml" ];
      }
      {
        name = "json";
        auto-format = true;
        language-servers = [
          "vscode-json-language-server"
          "buffer-language-server"
        ];
        formatter = {
          args = [
            "--parser"
            "json"
          ];
          command = "prettier";
        };
      }
      {
        name = "markdown";
        language-servers = [ "buffer-language-server" ];
      }
      {
        name = "typescript";
        language-servers = [
          "typescript-language-server"
          "buffer-language-server"
        ];
        auto-format = true;
      }
    ];
    language-server = {
      buffer-language-server = {
        command = "buffer-language-server";
      };
      bash-language-server = {
        command = lib.getExe bash-language-server;
        args = [ "start" ];
      };
      gopls = {
        command = lib.getExe gopls;
      };
      rust-analyzer = {
        command = lib.getExe rust-analyzer;
        config.rust-analyzer = {
          cargo = {
            buildScripts.enable = true;
            features = "all";
          };
          checkOnSave.command = "clippy";
          procMacro.enable = true;
        };
      };
      yaml-language-server = {
        command = lib.getExe yaml-language-server;
        args = [ "--stdio" ];
        config = {
          yaml.keyOrdering = false;
        };
      };
      helm_ls = {
        command = "helm_ls";
        args = [ "serve" ];
      };
      terraform = {
        command = lib.getExe terraform-ls;
        args = [ "serve" ];
        filetypes = [
          "terraform"
          "hcl"
        ];
      };

      docker-langserver = {
        command = lib.getExe dockerfile-language-server;
        args = [ "--stdio" ];
      };
      vscode-json-language-server = {
        command = lib.getExe vscode-json-languageserver;
        args = [ "--stdio" ];
        config = {
          provideFormatter = true;
        };
      };
      nil = {
        command = lib.getExe nil;
        config = {
          formatting.command = [ (lib.getExe nixfmt) ];
          nix.flake.autoEvalInputs = true;
        };
      };
      clangd = {
        command = "${pkgs.clang-tools}/bin/clangd";
      };
    };
  };
}
