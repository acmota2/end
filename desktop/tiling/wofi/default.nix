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
            file.".config/wofi/config".source = ./config;
            file.".config/wofi/style.css".source = ./style.css;
            packages = with pkgs; [ wofi ];
          };
        };
      };
}
