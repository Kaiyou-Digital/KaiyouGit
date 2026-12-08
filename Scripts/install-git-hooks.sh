#!/bin/bash
# One-time setup: symlink the vendored hooks into .git/hooks, since .git/hooks/ itself isn't tracked by git.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

ln -sf "../../Scripts/pre-commit.sh" ".git/hooks/pre-commit"
chmod +x "Scripts/pre-commit.sh"
echo "Installed pre-commit hook -> Scripts/pre-commit.sh"
