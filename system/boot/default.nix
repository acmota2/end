{ config, lib, ... }:
let
  resumeDeviceUuid = config.end.hardware.resumeDeviceUuid;
in
{
  imports = [ ./kernel-mod ];

  config = lib.mkIf (!config.end.meta.isWsl) {
    boot = {
      loader = {
        efi.canTouchEfiVariables = true;
        grub = {
          enable = true;
          efiSupport = true;
          device = "nodev";
        };
      };
      plymouth = {
        enable = true;
        theme = "bgrt";
      };
      resumeDevice = lib.mkIf (resumeDeviceUuid != "") "/dev/disk/by-uuid/${resumeDeviceUuid}";
    };
  };
}
