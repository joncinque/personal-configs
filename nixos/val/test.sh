#!/usr/bin/env bash
nix run github:nix-community/nixos-anywhere -- --flake .#test --vm-test
