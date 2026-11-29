#!/usr/bin/env bash
nix run github:nix-community/nixos-anywhere -- --flake .#generic --vm-test
