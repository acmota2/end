{
  config,
  lib,
  unstable,
  ...
}:
lib.mkIf (
  config.hostSettings.llm.enable
  && config.hostSettings.llm.local-llm.enable
  && config.hostSettings.llm.local-llm.librechat.enable
) (
  let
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

    username = config.hostSettings.users.default.username;
  in
  {
    services = {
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
  }
)
