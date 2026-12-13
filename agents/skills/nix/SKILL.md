---
name: nix
description: Guidelines when managing Nix configuration
---

# Nix Operation Guidelines

## Procedure

1. Read the target module and one sibling module with the same shape.
2. Keep the change in the right layer: `nix/modules/home/programs/<name>/` for a
   program config, `packages/<category>/` for a package, `nix/lib/` for a value.
3. Evaluate before applying (below).
4. New files must be visible to the flake: `git add -N <file>`.

## Verify (this repo)

```bash
nix flake check --no-build          # evaluation / checks
nix fmt -- --ci                     # treefmt (nixfmt, statix, deadnix)
nix run .#config-update            # apply config only (no packages, no sudo)
nix run .#switch                  # full apply (OS layer needs sudo)
nix run .#agents-doctor -- --no-check  # AI config drift
```

Do not use `home-manager switch --flake` directly here; the apps handle the
OS detection (system-manager / NixOS / WSL / darwin).

## Module Pattern

```nix
{ config, pkgs, ... }: {
  dotfiles.programs.<name> = {
    icon = "🔧";
    note = "what it configures";
  };

  xdg.configFile."<name>/config.json".text = builtins.toJSON { /* ... */ };
}
```

- `programs-common.nix` imports program modules; do not edit it for a new file
  unless the module is outside the common import set.
- `dotfiles.programs` entries drive the "applied program configs" message.
  `icon` must be one emoji; `note` is optional.

## Common Mistakes

### `with pkgs;` at the top level

It hides where names come from. Use explicit `pkgs.foo` or `inherit (pkgs) foo;`.

### String interpolation of a shell variable

In a `''` string, `''${` escapes Nix interpolation. `$var` alone is passed through.

```nix
''
  config="''${HOME}/.config/foo"
  echo "$config"        # shell
  echo ${pkgs.jq}/bin/jq # Nix
''
```

### Overwriting a whole attrset

Merge, do not replace, when another module may define the same option:

```nix
# bad
fishPlugins = myPlugins;

# good
fishPlugins = prev.fishPlugins // myPlugins;
```

### Two places for one package

A package belongs in exactly one layer (`nix/lib/packages/shared.nix`,
`nix/modules/linux/packages.nix`, `nix/modules/wsl/packages.nix`, ...).
Duplicating it makes the two copies drift.

### Unpinned or `builtins.getEnv` in flake outputs

Flake evaluation is pure: no env vars, no `whoami`. Runtime values belong in an
app script, not in `outputs`.

## Adding a Package

1. Put it in the narrowest layer that matches its platform scope.
2. `nix flake check --no-build`.
3. `nix run .#switch`.
4. `which <package>` after the switch.

## flake.lock

```bash
nix run .#update     # bump inputs
git diff flake.lock
```

Never hand-edit `flake.lock`; hashes come from the fetchers.

## Principles

- Respect the existing structure; small diffs over rewrites
- Prefer readability over cleverness
- Verify with evaluation before applying
- Reference: https://nix.dev/ when unsure
