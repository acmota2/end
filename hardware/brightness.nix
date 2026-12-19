{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.end.hardware.isLaptop {
  environment.systemPackages = with pkgs; [ brightnessctl ];
}
