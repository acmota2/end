{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (
  config.hostSettings.llm.enable
  && config.hostSettings.llm.local-llm.enable
) (
  let
    cache-folder = "/var/cache/llama-cpp";
    llama-pkg = pkgs.llama-cpp-rocm;
    models-folder = "/var/lib/llama-models";
    modelsPreset = (pkgs.formats.ini { }).generate "llama-models.ini" {
      "*" = {
        ngl = -1;
        flash-attn = "on";
        jinja = true;
        cache-type-k = "q8_0";
        cache-type-v = "q8_0";
      };
      "gemma4-26b" = {
        model = "${models-folder}/gemma-4-26B-A4B-it-UD-IQ4_XS.gguf";
        mmproj = "${models-folder}/mmproj-BF16-gemma4-26B.gguf";
        ctx-size = 61800;
      };
      "gemma4-31b" = {
        model = "${models-folder}/gemma-4-31B-it-IQ4_XS.gguf";
        ctx-size = 32768;
      };
      "qwen3.6-27b" = {
        model = "${models-folder}/Qwen3.6-27B-IQ4_XS.gguf";
        mmproj = "${models-folder}/mmproj-BF16-qwen3.6-27B.gguf";
        ctx-size = 51200;
      };
      "qwen3.8-27b" = {
        model = "${models-folder}/Qwen3.8-27B-UD-IQ4_XS.gguf";
        mmproj = "${models-folder}/mmproj-BF16-qwen3.8-27B.gguf";
        ctx-size = 51200;
      };
      "qwen3.6-35b" = {
        model = "${models-folder}/Qwen3.6-35B-A3B-UD-IQ4_XS.gguf";
        ctx-size = 40960;
      };
    };

    username = config.hostSettings.users.default.username;
  in
  {
    services = {
      llama-swap.enable = false;

      llama-cpp = {
        enable = true;
        package = llama-pkg;
        settings = {
          port = 8083;

          models-dir = models-folder;
          models-preset = modelsPreset;
          models-max = 2;
          flash-attn = "on";
          jinja = true;
          cache-type-k = "q4_0";
          cache-type-v = "q4_0";
          sleep-idle-seconds = 60;
        };
      };
    };

    systemd = {
      services.llama-cpp = {
        environment = {
          HSA_OVERRIDE_GFX_VERSION = "11.0.0";
          XDG_CACHE_HOME = cache-folder;
          MESA_SHADER_CACHE_DIR = cache-folder;
        };
        serviceConfig = {
          PrivateDevices = false;
          DeviceAllow = [
            "/dev/dri/renderD128"
            "/dev/dri/card0"
            "/dev/kfd"
          ];
          BindReadOnlyPaths = [ "/run/opengl-driver" ];
          MemoryMax = "28G";
          OOMScoreAdjust = 500;
        };
      };

      tmpfiles.rules = [
        "d ${models-folder} 0775 ${username} root - -"
        "d ${cache-folder} 0770 llama-cpp llama-cpp - -"
        "d /var/lib/librechat 0770 librechat librechat - -"
        "d /var/lib/librechat/uploads 0770 librechat librechat - -"
      ];
    };

    boot.initrd.kernelModules = [ "amdgpu" ];
    hardware.graphics.enable = true;
    users.users.${username}.extraGroups = [
      "video"
      "render"
    ];
  }
)
