{ config, dotfilesDir, ... }:

let
  link = config.lib.file.mkOutOfStoreSymlink;
in
{
  dotfiles.programs.pi = {
    icon = "🥧";
    note = "settings / keybindings / codex-usage / editor / nazozokc-pi / agent-modes / parallel-agents / git / agent-hooks";
  };

  imports = [
    ./settings.nix
    ./keybindings.nix
  ];

  # 拡張は 1 つのディレクトリとして置く。agent-modes / parallel-agents が
  # ../shared/agent-mode-bus.ts を相対 import するため、個別に store へ入れると
  # 実体が別々の store path に分かれ、起動時に module not found になる。
  xdg.configFile."pi/agent/extensions".source = ./extensions;

  # グローバル指示。pi は agentDir (= PI_CODING_AGENT_DIR) 直下の
  # AGENTS.md を全セッションに注入する。~/.pi/agent に置くと読まれない。
  xdg.configFile."pi/agent/AGENTS.md".source = link "${dotfilesDir}/pi/AGENTS.md";

  home.sessionVariables = {
    PI_CODING_AGENT_DIR = "${config.xdg.configHome}/pi/agent";
  };
}
