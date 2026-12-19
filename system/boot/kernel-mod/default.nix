{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.end.hardware.enableRollingKernel {
  boot.kernelPackages = pkgs.linuxPackages_latest;
}
