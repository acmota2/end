{
  config,
  lib,
  meta,
  pkgs,
  ...
}:
let
  desktop = config.end.display.desktop.name;
in
{
  config =
    lib.mkIf (meta.utils.isTiling desktop && (!config.end.display.desktop.noctalia.enable))
      {
        home-manager.users.${config.end.users.default.username} = _: {
          home = {
            file.".config/mako/config".source = ./config;
            packages = with pkgs; [ mako ];
          };
        };
      };
}
