#!/usr/bin/env bash
set -ex
shopt -s nullglob

sudo -u val /home/val/active-release/bin/agave-validator -l /ledger/ledger wait-for-restart-window --min-idle-time 2 --skip-new-snapshot-check
sudo -u val /home/val/active-release/bin/agave-validator -l /ledger/ledger set-identity /home/val/keys/identity-unstaked.json
sudo -u val ln -sf /home/val/keys/identity-unstaked.json /home/val/keys/identity.json
