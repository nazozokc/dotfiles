{ pkgs }:

with pkgs;
[
  # shell
  nushell
  zsh

  # CLI tools
  jq
  curl
  wget
  zoxide
  fd
  tree
  btop
  fastfetch
  onefetch
  eza
  which
  uv
  ncdu
  tldr
  pet
  just
  dig

  # nix
  nix-tree
  cachix
  niv
  nix-output-monitor
  nh

  # docker
  docker
  lazydocker

  # github
  ghq
  git-wt
  gitui
  git-secrets
  ghgrab

  # util
  presenterm
  trash-cli

  # other
  rename
  inetutils
  comma
  aria2
  mise
  tokei

  # self-authored (overlay: nix/overlays/my-scripts.nix)
  my-scripts
]
