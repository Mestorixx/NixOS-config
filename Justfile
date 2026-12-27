set shell := ["bash", "-euo", "pipefail", "-c"]

flake := ".#chungie-laptop"

default:
  @just --list

check:
  nix flake check --no-write-lock-file --show-trace

eval:
  nix eval --show-trace --raw .#nixosConfigurations.chungie-laptop.config.system.build.toplevel.drvPath

build:
  nixos-rebuild build --flake {{flake}} --show-trace

test:
  sudo nixos-rebuild test --flake {{flake}} --show-trace

switch:
  sudo nixos-rebuild switch --flake {{flake}} --show-trace

update:
  nix flake update

gc:
  nix store gc
