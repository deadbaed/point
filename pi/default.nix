{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.programs.pi-coding-agent;
  repoDir = "${config.home.homeDirectory}/point/pi";
  packages = import ./packages.nix { inherit pkgs lib; };
in
{
  programs.pi-coding-agent = {
    enable = true;
    extraPackages = with pkgs; [ nodejs_24 ];
    configDir = "${config.xdg.configHome}/pi/agent";
    models = {
      "providers" = {
        "llama.cpp (Local)" = {
          "baseUrl" = "http://127.0.0.1:8089/v1";
          "api" = "openai-completions";
          "apiKey" = "llama-cpp";
          "models" = [
            {
              "id" = "gemma4-26b";
              "name" = "Gemma 4 26B";
              "contextWindow" = 65536;
              "maxTokens" = 8192;
            }
            {
              "id" = "Qwen3.6-27B-GGUF";
              "name" = "Qwen3.6 27B";
            }
            {
              "id" = "qwen3-8b-16k";
              "name" = "Qwen3 8B 16k context";
              "contextWindow" = 16384;
            }
            {
              "id" = "qwen3-8b-24k";
              "name" = "Qwen3 8B 24k context";
              "contextWindow" = 24576;
            }
            {
              "id" = "qwen3-coder-30b-a3b";
              "name" = "Qwen3 Coder 30B A3B Instruct";
              "contextWindow" = 32768;
            }
          ];
        };
      };
    };
    settings = {
      "$schema" = "https://pi.dev/schemas/settings.schema.json";
      lastChangelogVersion = lib.getVersion pkgs.pi-coding-agent;
      theme = "catppuccin-latte/catppuccin-mocha"; # provided by `pi-catppuccin`
      packages = [
        "${packages.piPlugins}/pi-catppuccin"
        "${packages.piPlugins}/pi-wakatime"
        "${packages.piPlugins}/pi-notify"
        "${packages.piPlugins}/pi-footer"
        "${packages.piPlugins}/pi-opencode-usage"
        "${packages.piPlugins}/pi-reuse-model"
      ];
      defaultThinkingLevel = "high";
      hideThinkingBlock = false;
      terminal = {
        showTerminalProgress = true;
      };
      transport = "auto";
      tuiMode = "regular";
      defaultProvider = "opencode-go";
    };
  };

  # plugin configurations
  home.file =
    lib.mapAttrs'
      (
        target: source:
        lib.nameValuePair "${cfg.configDir}/${target}" {
          source = config.lib.file.mkOutOfStoreSymlink "${repoDir}/${source}";
        }
      )
      {
        # "location in pi config dir" = "location in ./"
        "pi-opencode-usage.json" = "pi-opencode-usage.json";
        "extensions/pi-footer.json" = "pi-footer.json";
      };
}
