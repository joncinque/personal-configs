#!/usr/bin/env bash
set -ex
shopt -s nullglob

sudo -u val /home/val/active-release/bin/agave-validator -l /ledger/ledger set-identity /home/val/keys/identity-staked.json
sudo -u val ln -sf /home/val/keys/identity-staked.json /home/val/keys/identity.json
