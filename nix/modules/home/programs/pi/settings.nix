{ config, pkgs, ... }:

let
  mcpConfig = import ../../../../overlays/mcp/mcp.nix { inherit config pkgs; };
  # 小モデル用プロバイダ。既定モデルは変えず、/model で選ぶ。
  models = {
    "$schema" = "https://pi.dev/schemas/models.schema.json";
    providers = {
      ollama = {
        name = "Ollama (local)";
        baseUrl = "http://127.0.0.1:11434/v1";
        api = "openai-completions";
        models = [
          {
            id = "qwen3:1.7b";
            name = "qwen3 1.7B";
            # 1B クラスは thinking を切った方がコード編集が安定する。
            reasoning = false;
            contextWindow = 8192;
            maxTokens = 2048;
            samplingParams = {
              temperature = 0.2;
            };
          }
        ];
      };
    };
  };
in
{
  xdg.configFile = {
    "pi/agent/settings.json".text = builtins.toJSON {
      "$schema" = "https://pi.dev/schemas/settings.schema.json";
      # Exact versions only — agents-doctor rejects unpinned npm packages.
      packages = [
        "npm:opencode-pi@1.5.0"
        "npm:pi-vim@0.16.0"
        "npm:pi-web-access@0.48.0"
      ];
      extensions = [
        "./extensions/codex-usage.ts"
        "./extensions/editor.ts"
        "./extensions/nazozokc-pi"
        "./extensions/agent-modes"
        "./extensions/parallel-agents"
        "./extensions/git"
        "./extensions/clear"
        "./extensions/agent-hooks"
      ];
      defaultThinkingLevel = "low";
      # 既定の reserveTokens (16384) は小モデルの contextWindow (8192) を
      # 超えて常時 compaction になるため、モデル単位で下げる。
      compaction.modelOverrides."ollama/qwen3:1.7b" = {
        reserveTokens = 2048;
        keepRecentTokens = 2048;
      };
      # キャッシュミス・compaction の浪費を可視化する。
      notices = {
        cacheMisses = true;
        compactionCosts = true;
        cacheWarming = true;
      };
      theme = "system";
      quietStartup = "header";
      tuiMode = "regular";
      fullscreenScrollbar = "auto";
      editorPaddingX = 1;
      autocompleteMaxVisible = 8;
      showHardwareCursor = false;
      doubleEscapeAction = "tree";
    };

    "pi/agent/mcp.json".text = builtins.toJSON {
      mcpServers = mcpConfig.pi;
    };

    "pi/agent/models.json".text = builtins.toJSON models;
  };
}
