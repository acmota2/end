_: {
  imports = [
    ../../apps/games
    ../../apps/games/minecraft
    ../../apps/llm
    ../../apps/misc/rgb.nix
    ../../apps/multimedia/audio
    ../../apps/multimedia/audio/extra.nix
    ../../apps/multimedia/video.nix
    ../../apps/networking/netbird.nix
    ./hardware.nix
  ];

  config.end = {
    hostname = "EnderDragon";
    monitors.primary = (import ../../desktop/monitors).samsung;
    display = {
      adapter.manufacturer = "amd";
      hdr = true;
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
      resumeDeviceUuid = "4d4efbda-9f85-42a0-adf0-4c60d9f6d6e6";
      gpu.integrated = false;
    };
    llm = {
      enable = true;
      local-llm = {
        enable = true;
        librechat.enable = true;
      };
    };
  };
}
