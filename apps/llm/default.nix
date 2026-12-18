{
  config,
  isHomeManager,
  lib,
  meta,
  pkgs,
  unstable,
  ...
}:
let
  llama-pkg = pkgs.llama-cpp-rocm;
  username = config.hostSettings.users.default.username;
  models-folder = "/var/lib/llama-models";
  cache-folder = "/var/cache/llama-cpp";

  sharedFileDelivery = {
    defaultLLMDeliveryPath = {
      fallback = "text";
      overrides = {
        "image/png" = "provider";
        "image/jpeg" = "provider";
        "image/jpg" = "provider";
        "image/webp" = "provider";
        "image/gif" = "provider";
      };
    };
  };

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
in
lib.mkMerge [
  {
    environment.systemPackages = with pkgs; [
      aider-chat
      unstable.opencode
    ];

    sops.secrets = {
      "librechat-env" = {
        format = "dotenv";
        sopsFile = ../../secrets/librechat.env;
        owner = username;
      };
      "librechat-pgvector" = {
        format = "dotenv";
        sopsFile = ../../secrets/librechat-rag-pgvector.env;
        owner = username;
      };
    };

    virtualisation.oci-containers = {
      backend = "podman";
      containers = {
        librechat-db = {
          image = "mongo:6.0";
          ports = [ "127.0.0.1:27017:27017" ];
          volumes = [ "librechat-db-data:/data/db" ];
        };

        librechat-meilisearch = {
          image = "getmeili/meilisearch:v1.5.0";
          ports = [ "127.0.0.1:7700:7700" ];
          environmentFiles = [ config.sops.secrets."librechat-env".path ];
          environment = {
            MEILI_NO_ANALYTICS = "true";
            MEILI_MASTER_KEY = "$MEILISEARCH_MASTER_KEY";
          };
          volumes = [ "librechat-meili-data:/meili_data" ];
        };

        librechat-pgvector = {
          image = "pgvector/pgvector:0.8.0-pg15";
          ports = [ "127.0.0.1:54321:5432" ];
          environmentFiles = [ config.sops.secrets."librechat-pgvector".path ];
          volumes = [ "pgdata2:/var/lib/postgresql/data" ];
        };

        librechat-rag-api = {
          image = "registry.librechat.ai/librechat-ai/librechat-rag-api-dev:latest";
          ports = [ "127.0.0.1:8000:8000" ];
          dependsOn = [ "librechat-pgvector" ];
          environmentFiles = [ config.sops.secrets."librechat-pgvector".path ];
          environment = {
            HOST = "0.0.0.0";
            PORT = "8000";
            DB_HOST = "librechat-pgvector";
            DB_PORT = "5432";
            RAG_OPENAI_API_KEY = "sk-no-key-required";
            EMBEDDINGS_PROVIDER = "openai";
            EMBEDDINGS_MODEL = "nomic-embed-text";
            OPENAI_BASE_URL = "http://host.containers.internal:8083/v1";
          };
        };

        librechat-searxng = {
          image = "docker.io/searxng/searxng:latest";
          ports = [ "127.0.0.1:8888:8080" ];
          environment = {
            SEARXNG_BASE_URL = "http://127.0.0.1:8888/";
          };
        };
      };
    };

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

      librechat = {
        credentialsFile = config.sops.secrets."librechat-env".path;
        enable = true;
        package = unstable.librechat;
        env = {
          ALLOW_REGISTRATION = "true";
          PORT = "3080";
          HOST = "127.0.0.1";
          MONGO_URI = "mongodb://127.0.0.1:27017/LibreChat";

          RAG_ENABLED = "true";
          MEILISEARCH_URL = "http://127.0.0.1:7700";
          RAG_API_URL = "http://127.0.0.1:8000";

          RAG_EMBEDDING_PROVIDER = "openai";
          RAG_EMBEDDING_MODEL = "nomic-embed-text";
          OPENAI_EMBEDDING_BASE_URL = "http://127.0.0.1:8083/v1";
          OPENAI_EMBEDDING_API_KEY = "sk-no-key-required";

          UPLOAD_STORAGE_PATH = "/var/lib/librechat/uploads";

          SEARCH_PROVIDER = "searxng";
          SEARXNG_QUERY_URL = "http://127.0.0.1:8888/search?q=<query>";
          ENABLE_WEB_SEARCH = "true";
        };

        settings = {
          version = "1.2.1";
          cache = true;

          fileConfig = sharedFileDelivery // {
            endpoints = {
              default = sharedFileDelivery // {
                textFallbackWithoutTools = true;
              };
              "llama.cpp" = sharedFileDelivery // {
                textFallbackWithoutTools = true;
              };
            };
          };

          endpoints.custom = [
            {
              name = "llama.cpp";
              apiKey = "sk-no-key-required";
              baseURL = "http://127.0.0.1:8083/v1";

              models = {
                fetch = false;
                default = [
                  "gemma4-26b"
                  "qwen3.6-27b"
                  "qwen3.8-27b"
                  "qwen3.6-35b"
                ];
              };

              titleConvo = true;
              titleModel = "current_model";
              vision = true;
            }
          ];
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

  (meta.utils.homeOrNixos {
    inherit config isHomeManager;
    options.xdg.configFile."opencode/opencode.json".text = builtins.toJSON {
      "$schema" = "https://opencode.ai/config.json";
      theme = "system";
      model = "llama-cpp/qwen3.6-35b";
      provider = {
        llama-cpp = {
          npm = "@ai-sdk/openai-compatible";
          name = "llama.cpp";
          options = {
            baseURL = "http://127.0.0.1:8083/v1";
            apiKey = "sk-no-key-required";
          };
          models = {
            "gemma4-26b" = {
              name = "Gemma 4 26B (Local)";
            };
            "qwen3.6-27b" = {
              name = "Qwen 3.6 27B (Local)";
            };
            "qwen3.8-27b" = {
              name = "Qwen 3.8 27B (Local)";
            };
            "qwen3.6-35b" = {
              name = "Qwen 3.6 35B (Local)";
            };
          };
        };
      };
    };
  })
]
