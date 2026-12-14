# nix/modules/home/programs/agent-hooks/default.nix
#
# 全エージェント共通の lifecycle hook ディスパッチャ `agent-hook` を提供する。
# 実体は hooks/agent-hook.sh。各エージェントのアダプタ
# (opencode plugin / Claude・Codex hooks.json / pi extension) が
# ネイティブの payload を stdin で渡す。
{
  pkgs,
  lib,
  dotfilesDir,
  ...
}:

let
  dotfilesDirStr = toString dotfilesDir;
in
{
  dotfiles.programs.agent-hooks = {
    icon = "🪝";
    note = "全エージェント共通の hook ディスパッチャ (notify + audit log)";
  };

  home.packages = [
    (pkgs.writeShellApplication {
      name = "agent-hook";
      runtimeInputs = [
        pkgs.coreutils
        pkgs.jq
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.libnotify ];
      text = builtins.readFile "${dotfilesDirStr}/hooks/agent-hook.sh";
    })
  ];
}
