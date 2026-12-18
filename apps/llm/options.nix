{ lib, ... }: {
  options.hostSettings.llm = {
    enable = lib.mkEnableOption "Enable LLM tools in the host";
    local-llm = {
      enable = lib.mkEnableOption "Enable Local LLM in the host";
      librechat.enable = lib.mkEnableOption "Enable LibreChat in the host";
    };
  };
}
