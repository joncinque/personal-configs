#!/usr/bin/env bash
QEMU_NET_OPTS="hostfwd=tcp::2222-:22" nix run .#nixosConfigurations.test.config.system.build.vmWithDisko
# ssh -p 2222 jon@localhost
