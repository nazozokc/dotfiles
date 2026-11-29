# nix/overlays/haskell.nix
#
# hadolint の依存が古いバージョン上限を持つため、configurePhase が Cabal-8010 で落ちる。
# 現在の haskellPackages (GHC 9.12) に合わせて上限を外す。
#   - language-docker 16.0.0: time <1.14
#   - spdx 1.1.0.1: Cabal-syntax <3.11 || <3.13 || <3.17 (現在は 3.14 系)
_final: prev: {
  haskellPackages = prev.haskellPackages.override {
    overrides = _self: super: {
      language-docker = prev.haskell.lib.doJailbreak super.language-docker;
      spdx = prev.haskell.lib.doJailbreak super.spdx;
    };
  };
}
