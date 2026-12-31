# Nix 構成ガイド（エージェント用）

このファイルは毎回の作業に必要なルールだけを載せる。詳細な仕様・モジュール構造は
[`nix/README.md`](./README.md) を参照する。

## コマンド

```bash
nix fmt                              # 整形
nix fmt -- --ci                      # 整形チェック (CI 必須)
nix flake check --no-build           # 評価・チェック (CI 必須)
nix run .#config-update              # 設定のみ反映 (packages / OS層 / sudo なし)
nix run .#switch                     # 全適用 (OS 自動判定・事前 check・OS層は sudo)
nix run .#build                      # ビルドのみ
nix run .#update                     # flake.lock 更新
nix run .#nvim-install               # nvim プラグイン同期 + lock
nix run .#nvim-update                # nvim プラグイン全更新
nix run .#llm-agents-update          # llm-agents 由来のエージェント更新
nix run .#agents-skills-update       # Agent Skills の更新と自己検証
nix run .#agents-doctor              # AI エージェント設定の自己診断 (read-only)
nix run .#system-check               # OS 層 (system-manager) の評価確認
nix run .#system-build               # OS 層のビルドのみ
nix run .#system-switch              # OS 層の適用 (sudo 必要 / WSL 不可)
```

`home-manager switch --flake` を直接使わない。app が OS 検出
(system-manager / NixOS / WSL / darwin) を処理する。

## 適用範囲

| 環境             | ユーザー層                | OS 層                            |
| ---------------- | ------------------------- | -------------------------------- |
| ネイティブ Linux | home-manager              | system-manager (sudo 必要)       |
| NixOS            | home-manager (`-nixos`)   | nixos-rebuild (sudo 必要)        |
| WSL              | home-manager              | 対象外 (Windows 側 `.wslconfig`) |
| macOS            | home-manager (nix-darwin) | nix-darwin                       |

- NixOS の判定は `/etc/NIXOS`。OS 層だけなら `nix run .#system-switch` でもよい。
- `config-update` は `git status --porcelain` の `??` を警告する。
  **flake は未追跡ファイルを含まないので新規ファイルは `git add -N` する。**

## 構成の要点

```
nix/
├── flake-parts/        apps (nix run .#*) と devShells
├── lib/                flake が使う値・小物
│   ├── identity.nix    username / repoOwner の唯一の正本
│   ├── agent-roles.nix subagent の prompt / description 正本
│   ├── pkgs.nix        pkgsFor (nixpkgs 生成 + Intel Mac 切替)
│   └── targets.nix     attr 名・表示 (homeConfigurations 等)
├── modules/
│   ├── home/           home-manager 共通
│   │   ├── programs/   program 設定 (programs-common.nix が一括 import)
│   │   ├── packages/   パッケージ (default.nix が flatten)
│   │   └── agent-skills.nix
│   ├── linux/ macos/ wsl/  各プラットフォーム固有
│   ├── system/         OS 層 (system-manager。共有分は NixOS でも使う)
│   ├── nixos/          NixOS 固有
│   └── hosts/          NixOS ホスト定義 (hostName / boot / disk layout)
└── overlays/           カスタムパッケージ・MCP 定義
```

- `dotfiles.programs.<name> = { icon = "…"; note = "…"; };` を各 program モジュールに書く
  (`nix/modules/home/programs/applied.nix` が switch 時の一覧を出す)。
- 共有ファイル (nvim / wezterm / efm-langserver / opencode の一部) は `dotfilesDir` 経由の
  symlink。詳細は `nix/README.md`。

## パッケージ配置

- 全環境共通 → `nix/modules/home/packages/<category>/`
- ネイティブ Linux + WSL 共通 → `nix/lib/packages/shared.nix`
- ネイティブ Linux のみ → `nix/modules/linux/packages.nix`
- WSL のみ → `nix/modules/wsl/packages.nix`

**同じパッケージを 2 箇所に書かない。** WSL は `home/packages/` を読まず、
`nix/modules/wsl/tools-read.nix` 経由の `packages/wsl.nix` だけを読む。

## 破ってはいけない規約

- **flake の outputs は pure。** `builtins.getEnv "USER"` / `whoami` は使わない。
  ユーザー名は `nix/lib/identity.nix` の `username` のみを変更する。
- **`home.stateVersion` (現在 `26.11`) は原則変更しない。** 変更には README の条件を満たす。
- **`flake.lock` を手で編集しない。** `#update` / `#nvim-install` / `#nvim-update` を使う。
- 変更は正しいレイヤーへ: program 設定 → `programs/<name>/`、パッケージ → `packages/`、
  値・小物 → `lib/`。既存パターンに合わせ最小差分にする。
- `with pkgs;` をトップレベルで使わない。
- 他モジュールが定義しうる attrset は置き換えず merge する
  (例: `fishPlugins = prev.fishPlugins // myPlugins;`)。
- 秘密情報を Nix に埋め込まない。`secrets/common.yaml` と `sops` モジュールを使う
  (`~/.config/secrets/*` → fish が env へ橋渡し)。

## AI エージェント設定

- roles の prompt / description の正本は `nix/lib/agent-roles.nix`。
  opencode / Claude / Codex / pi のミラーを同期し、`nix run .#agents-doctor` で drift を検査する。
- pi 拡張は `nix/modules/home/programs/pi/extensions/`。settings / keybindings / mcp /
  models は Nix が生成し `~/.config/pi/agent` へ置く (`PI_CODING_AGENT_DIR` で参照)。
- 設定反映後は起動中のエージェントを再起動し新規セッションを開く。

## CI 品質ゲート

- 必須: `nix flake check` と `nix fmt -- --ci`。
- `flake check` には deadnix / statix / my-scripts / nu-check / typos / pi-check が含まれる。
- 個別実行: `nix build .#checks.x86_64-linux.typos --print-build-logs` など。

## 参考リポジトリ

- 一番参照: <https://github.com/ryoppippi/dotfiles>
- まあまあ参照: <https://github.com/mozumasu/dotfiles>
- 構成の参考: <https://github.com/ntsk/dotfiles>
