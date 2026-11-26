#!/bin/sh
# Brings the live page up to date. stats-web bind-mounts site/, so the pull is the whole deploy.
set -eu
cd "$(dirname "$0")/.."
git pull --ff-only --quiet
