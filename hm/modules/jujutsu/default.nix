{
  lib,
  pkgs,
  config,
  ...
}:
let
  guiTools = lib.optionals (config.settings.hw.role == "workstation") [ pkgs.gg-jj ];
in
{

  config = lib.mkIf config.programs.jujutsu.enable {
    home.packages = [
      pkgs.jj-fzf
      pkgs.lazyjj
    ]
    ++ guiTools;
    programs.jjui.enable = true;
    programs.git.ignores = [ ".jj*" ];
    programs.jujutsu = {
      settings = {
        aliases = {
          "l" = [
            "log"
            "--no-pager"
            "--limit=6"
          ];
          "s" = [
            "st"
            "--no-pager"
          ];
        };

        template-aliases = {
          "format_timestamp(timestamp)" = "timestamp.ago()";
        };

        user = {
          name = config.settings.usr.fullName;
          email = config.settings.usr.email;
        };

        ui = {
          default-command = "log";
          conflict-marker-style = "git";
          diff-formatter = ":git";
          movement.edit = true;
          paginate = "never";
        };
      };
    };
  };
}
