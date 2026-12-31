# nix/overlays/python-packages.nix
# ---------------------------------------------------------------------------
# posthog: mcp 2.x でテストが壊れるため nixpkgs が broken 扱いしている
# ---------------------------------------------------------------------------
# nixpkgs の posthog は
#   meta.broken = lib.versionAtLeast mcp.version "2";
# となっており、nixpkgs unstable の mcp 2.3.0 では評価自体が拒否される。
#
# しかし mcp は nativeCheckInputs (テスト専用) の依存で、実行時依存は
# backoff / distro / requests / typing-extensions のみ。
# aider-chat が posthog を実行時依存として使っているため、テストだけ無効化して
# パッケージを利用可能にする。
#
# 復活条件: nixpkgs 側で posthog が mcp 2.x 対応したらこの overlay を削除する。
_final: prev: {
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (_pyFinal: pyPrev: {
      posthog = pyPrev.posthog.overridePythonAttrs (old: {
        # テストは mcp 2.x の API 変更で落ちる (実行時依存ではない)
        doCheck = false;
        meta = old.meta // {
          broken = false;
        };
      });

      # streamlit 1.62.0 は pillow<13 を要求するが、nixpkgs の pillow は 13.0.0。
      # pythonRuntimeDepsCheckHook で落ちるため pillow の制約を緩める。
      streamlit = pyPrev.streamlit.overridePythonAttrs (old: {
        pythonRelaxDeps = (old.pythonRelaxDeps or [ ]) ++ [ "pillow" ];
      });

      # tree-sitter-language-pack は cargo-setup-hook が設定する
      # ZSTD_SYS_USE_PKG_CONFIG=1 により zstd を pkg-config で探すが、
      # pkg-config と libzstd の開発ファイルが依存に入っていない。
      tree-sitter-language-pack = pyPrev.tree-sitter-language-pack.overridePythonAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ prev.pkg-config ];
        buildInputs = (old.buildInputs or [ ]) ++ [ prev.zstd ];
      });

      # fastmcp 3.4.7 は pinned 依存の API 変化で
      # tests/server/auth/test_oauth_proxy_storage.py::TestOAuthProxyStorage::test_storage_data_structure
      # が落ちる (復活条件: 依存更新で通るようになったら削除)
      fastmcp = pyPrev.fastmcp.overridePythonAttrs (old: {
        disabledTests = (old.disabledTests or [ ]) ++ [
          "test_storage_data_structure"
        ];
      });
    })
  ];
}
