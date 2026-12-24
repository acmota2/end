_: {
  imports = [
    ../../apps/games
    ../../apps/games/minecraft
    ../../apps/llm
    ../../apps/multimedia/audio
    ../../apps/networking/netbird.nix
    ./hardware.nix
  ];

  config.end = {
    hostname = "Allay";
    monitors = {
      primary = (import ../../desktop/monitors).t480;
      other = [ (import ../../desktop/monitors).samsung ];
    };
    display = {
      adapter.manufacturer = "intel";
      desktop = {
        enable = true;
        name = "niri";
        noctalia.enable = true;
      };
    };
    hardware = {
      enableBluetooth = true;
      enableNfs = true;
      enableRollingKernel = true;
      isLaptop = true;
      resumeDeviceUuid = "aafebdf9-2bb2-4e78-b367-3436034807a4";
      gpu.integrated = true;
    };
    llm.enable = true;
    users.default.autologinUser = "acmota2";
  };
}
