set shell := ["bash", "-euo", "pipefail", "-c"]

# Show available recipes
default:
    @just --list

# Evaluate one host ("all" evaluates every nixosConfiguration + devShell)
eval host="all":
    @set -e; \
    if [ "{{host}}" = "all" ]; then \
      for cfg in cestila-note intel amd nvidia nvidia-laptop amd-nvidia-hybrid vm oem; do \
        drv=$(nix eval --raw ".#nixosConfigurations.$cfg.config.system.build.toplevel.drvPath"); \
        echo "  OK $cfg -> $drv"; \
      done; \
      ds=$(nix eval --raw ".#devShells.x86_64-linux.default.drvPath"); \
      echo "  OK devShell -> $ds"; \
    else \
      nix eval --raw ".#nixosConfigurations.{{host}}.config.system.build.toplevel.drvPath"; \
      echo ""; \
    fi

# Preview cache fetches vs local builds without building anything
dry-run host="":
    @h="{{host}}"; h="${h:-$(hostname)}"; \
    nix build --dry-run ".#nixosConfigurations.${h}.config.system.build.toplevel"

# Build target host without activating and show package diff with nvd
diff host="":
    @h="{{host}}"; h="${h:-$(hostname)}"; \
    tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT; \
    nix build -o "$tmpdir/result" ".#nixosConfigurations.${h}.config.system.build.toplevel"; \
    nvd diff /run/current-system "$tmpdir/result"

# Activate configuration temporarily in RAM without writing a boot entry
test host="":
    @h="{{host}}"; h="${h:-$(hostname)}"; \
    nh os test . -H "$h"

# Build and switch the live system configuration
switch host="":
    @h="{{host}}"; h="${h:-$(hostname)}"; \
    nh os switch . -H "$h"

# Build configuration and set it as next boot default
boot host="":
    @h="{{host}}"; h="${h:-$(hostname)}"; \
    nh os boot . -H "$h"

# Run Nix linters/formatting checks on core/options and evaluate all configurations
check:
    statix check modules/options
    statix check modules/core/sops.nix
    deadnix --fail modules/options modules/core/sops.nix
    alejandra --check modules/options modules/core/sops.nix modules/core/homestudio.nix modules/core/flatpak.nix modules/core/security.nix modules/core/network.nix modules/core/services.nix modules/core/cachix.nix
    @just eval all

# Run advisory full-repo Nix static analysis across legacy modules too
lint:
    -statix check .
    -deadnix .

# Format Nix files with Alejandra
fmt:
    alejandra .

# Update a single flake input cleanly and immediately inspect dry-run impact
update-input input:
    nix flake update "{{input}}"
    @just dry-run

# Garbage-collect generations older than 7 days (keeping last 5)
clean:
    nh clean all --keep-since 7d --keep 5

# Inspect installed/active desktop shells
shells:
    cshell list
    @echo ""
    cshell status
