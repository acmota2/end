{ config, lib, ... }:
lib.mkIf config.hostSettings.hardware.enableBluetooth {
  hardware.bluetooth = {
    enable = true;
    settings.General = {
      Experimental = false;
      ControllerMode = "bredr";
    };
  };
  boot.kernelParams = [
    "btusb.enable_autosuspend=0"
  ];
}
