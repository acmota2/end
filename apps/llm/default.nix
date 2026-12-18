{
  config,
  isHomeManager,
  lib,
  meta,
  pkgs,
  unstable,
  ...
}:
{
  imports = [
    ./librechat.nix
    ./local-llm.nix
    ./options.nix
  ];

  config = lib.mkIf config.hostSettings.llm.enable (lib.mkMerge [
    {
      environment.systemPackages = with pkgs; [
        aider-chat
        unstable.opencode
      ];
    }

    (meta.utils.homeOrNixos {
      inherit config isHomeManager;
      options.xdg.configFile."opencode/opencode.json".text = builtins.toJSON (
        {
          "$schema" = "https://opencode.ai/config.json";
          theme = "system";
        }
        // lib.optionalAttrs config.hostSettings.llm.local-llm.enable {
          model = "llama-cpp/qwen3.6-35b";
          provider.llama-cpp = {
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
        }
      );
    })
  ]);
}
