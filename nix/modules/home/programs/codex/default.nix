# nix/modules/home/programs/codex/default.nix
# OpenAI Codex CLI: グローバル指示 (AGENTS.md) をデプロイする
{
  config,
  pkgs,
  lib,
  dotfilesDir,
  ...
}:

let
  homeDir = config.home.homeDirectory;
  mcpConfig = import ../../../../overlays/mcp/mcp.nix { inherit config pkgs; };
  permConfig = import ../../../../overlays/mcp/permissions.nix { };
  roles = import ../../../../lib/agent-roles.nix;
  tomlFormat = pkgs.formats.toml { };
  mcpToml = tomlFormat.generate "mcp.toml" {
    mcp_servers = mcpConfig.codex;
  };

  # Codex は ~/.codex/agents/<role>.toml をスキャンして role を登録する。
  # ファイル側に developer_instructions が必要 (detected file は role_name_hint が無い)。
  codexAgents = lib.listToAttrs (
    map (
      name:
      let
        role = builtins.getAttr name roles;
        promptText = role.prompt;
      in
      {
        name = ".codex/agents/${name}.toml";
        value.source = tomlFormat.generate "${name}.toml" {
          inherit name;
          inherit (role) description;
          developer_instructions = promptText;
        };
      }
    ) roles.roles
  );

  python = pkgs.python3.withPackages (p: [ p.tomli-w ]);
in
{
  dotfiles.programs.codex = {
    icon = "🧩";
    note = "グローバル AGENTS.md + MCP + 6 agents";
  };

  # グローバル指示: agent-memoryの保存ルールを毎セッション読み込ませる
  home.file = codexAgents // {
    ".codex/AGENTS.md" = {
      source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/codex/AGENTS.md";
    };
  };

  # config.toml は Codex 自身も書き込むので、MCP セクションだけマージする。
  home.activation.codexMcp = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        config="${homeDir}/.codex/config.toml"
        mkdir -p "$(dirname "$config")"
        if [ ! -f "$config" ]; then
          : > "$config"
        fi
        tmp="$(mktemp "${homeDir}/.codex/config.toml.XXXXXX")"
        ${python}/bin/python3 - "$config" "${mcpToml}" "$tmp" '${builtins.toJSON permConfig.codex}' <<'PY'
    import json
    import shutil
    import sys
    import time
    import tomllib
    import tomli_w

    config_path, mcp_path, out_path, perms_json = sys.argv[1:5]
    try:
        with open(config_path, "rb") as f:
            config = tomllib.load(f)
    except (tomllib.TOMLDecodeError, UnicodeDecodeError) as e:
        # Codex 以外が JSON などを書いていたら退避して作り直す
        backup = f"{config_path}.invalid.{int(time.time())}"
        shutil.copy2(config_path, backup)
        print(f"codexMcp: invalid {config_path}: {e}; saved to {backup}", file=sys.stderr)
        config = {}
    with open(mcp_path, "rb") as f:
        mcp = tomllib.load(f)
    # 権限は共通定義 (overlays/mcp/permissions.nix) を正本として上書きする
    config.update(json.loads(perms_json))
    config["mcp_servers"] = {**config.get("mcp_servers", {}), **mcp["mcp_servers"]}
    # subagent は 1 段だけ。max_threads は max_concurrent_threads_per_session の alias。
    config["agents"] = {**config.get("agents", {}), "max_threads": 6, "max_depth": 1}
    # ローカル小モデル (qwen3:1.7b) 用のプロバイダとプロファイル。
    # 既定モデルは変えない。使うときは `codex --profile small`。
    config.setdefault("model_providers", {})["ollama"] = {
        "name": "Ollama (local)",
        "base_url": "http://127.0.0.1:11434/v1",
        "wire_api": "chat",
    }
    config.setdefault("profiles", {})["small"] = {
        "model": "qwen3:1.7b",
        "model_provider": "ollama",
    }
    with open(out_path, "wb") as f:
        tomli_w.dump(config, f)
    PY
        mv "$tmp" "$config"
        chmod 600 "$config"
  '';
}
