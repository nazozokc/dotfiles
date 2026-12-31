_final: prev: {
  # tsc コマンドとして typescript を使用
  tsc = prev.typescript;

  # grok-cli 0.0.33 ビルド修正
  # ---------------------------------------------------------------------------
  # 上流 package.nix は nativeBuildInputs = [ nodejs_latest ] で最新 node を
  # 強制する。2026-12 時点の nodejs_latest (27.0.0-alpha / npm 12) は
  # `npm pack --json` の出力を配列から「パッケージ名キーの object」へ変更し、
  # 現行 npmInstallHook の `.[0].files` が
  #   jq: Cannot index object with number
  # で失敗、続く `cp node_modules` も親ディレクトリ不在で落ちる。
  # npm 11 を同梱する安定版 nodejs_26 に戻せば pack 出力が配列になり通る。
  # 上流がフックを npm 12 形式に追従したらこの override は削除してよい。
  grok-cli = prev.grok-cli.override {
    nodejs_latest = prev.nodejs_26;
  };
}
