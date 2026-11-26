#!/bin/sh
# Manual update of the checkout. The timer runs the same git command directly,
# so a push to this public repo never makes the server run a script from the repo.
set -eu
git -C "$(dirname "$0")/.." pull --ff-only --quiet origin main
