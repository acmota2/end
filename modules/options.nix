{ lib, ... }:
let
  constants = import ./constants.nix;

  monitorType = lib.types.submodule {
    options = {
      output = lib.mkOption {
        type = lib.types.str;
        description = "Display output name (e.g. DP-1, eDP-1)";
      };
      width = lib.mkOption {
        type = lib.types.int;
        description = "Monitor width in pixels";
      };
      height = lib.mkOption {
        type = lib.types.int;
        description = "Monitor height in pixels";
      };
      refresh = lib.mkOption {
        type = lib.types.int;
        description = "Monitor refresh rate in Hz";
      };
      x = lib.mkOption {
        type = lib.types.int;
        description = "X position";
      };
      y = lib.mkOption {
        type = lib.types.int;
        description = "Y position";
      };
      scale = lib.mkOption {
        type = lib.types.number;
        description = "Scale factor";
      };
      vrr = lib.mkOption {
        type = lib.types.int;
        description = "VRR setting (0 = off, 1 = on, 2 = on-demand)";
        default = 0;
      };
      rotate = lib.mkOption {
        type = lib.types.int;
        description = "Rotation (0, 1, 2, 3 for 0, 90, 180, 270 degrees)";
        default = 0;
      };
      hyprlandExtras = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        description = "Extra Hyprland monitor parameters";
        default = [ ];
      };
    };
  };
in
{
  options = {
    end = {
      enable = lib.mkEnableOption "My custom host settings" // {
        default = true;
      };

      hostname = lib.mkOption {
        description = "The hostname for this machine";
        type = lib.types.str;
        default = "";
      };

      monitors = {
        primary = lib.mkOption {
          description = "Primary monitor configuration";
          type = monitorType;
        };
        other = lib.mkOption {
          description = "Additional monitor configurations";
          type = lib.types.listOf monitorType;
          default = [ ];
        };
      };

      display = {
        hdr = lib.mkEnableOption "Whether a host supports or not HDR";
        adapter = {
          manufacturer = lib.mkOption {
            description = "The display adapter's manufacturer for a given host";
            type = lib.types.enum [
              "amd"
              "intel"
              "nvidia"
            ];
          };
        };
        desktop = {
          enable = lib.mkEnableOption "Enable desktop for this host";
          name = lib.mkOption {
            default = "niri";
            description = "The compositor/DE/WM of choice for the host";
            type = lib.types.enum constants.desktops;
          };
          noctalia.enable = lib.mkEnableOption "Enable Noctalia shell";
        };
      };

      hardware = {
        enableBluetooth = lib.mkEnableOption "Enable bluetooth";
        enableNfs = lib.mkEnableOption "Enable NFS";
        enableRollingKernel = lib.mkEnableOption "Enable rolling kernel";
        isLaptop = lib.mkEnableOption "Define this host as a laptop";
        resumeDeviceUuid = lib.mkOption {
          description = "The UUID of the swap drive";
          type = lib.types.str;
          default = "";
        };
        gpu.integrated = lib.mkOption {
          description = "Whether the GPU is integrated (Intel) or discrete (AMD/NVIDIA)";
          type = lib.types.bool;
          default = false;
        };
      };

      meta = {
        isWsl = lib.mkEnableOption "Declares this as a WSL host";
      };

      system.enableNixLd = lib.mkEnableOption "Enable nix-ld for pre-compiled binaries";

      users = {
        default = {
          enable = lib.mkEnableOption "My default user" // {
            default = true;
          };
          description = lib.mkOption {
            default = "André Mota";
            description = "The user's description";
            type = lib.types.str;
          };
          autologinUser = lib.mkOption {
            default = "";
            description = "The user to auto-login with Ly (empty disables auto-login)";
            type = lib.types.str;
          };
          gitEmail = lib.mkOption {
            default = "acmota2@gmail.com";
            description = "The git email for the default user";
            type = lib.types.str;
          };
          gitUser = lib.mkOption {
            default = "acmota2";
            description = "The git user for the default user";
            type = lib.types.str;
          };
          shell = lib.mkOption {
            default = "bash";
            description = "The shell of the default user";
            type = lib.types.str;
          };
          username = lib.mkOption {
            default = "acmota2";
            description = "The default username";
            type = lib.types.str;
          };
        };
        enableRootSsh = lib.mkEnableOption "Allow external hosts to have root access through ssh";
      };
    };
  };
}
