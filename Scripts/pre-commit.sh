#!/bin/bash
# Pre-commit: this repo is public. Block staged files that contain personal paths, this machine's user name, device
# identifiers, private keys or common access tokens (CLAUDE.md, "Releasing and the public tree").
# Install once per clone with Scripts/install-git-hooks.sh.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

patterns=(
    -e '/Users/[A-Za-z]' -e '/home/[a-z]' -e "$(id -un)"
    -e '^-----BEGIN [A-Z ]*PRIVATE KEY-----' # a key file; test fixtures build the PEM inside a string literal
    -e '[0-9A-F]{8}-[0-9A-F]{16}'            # an Apple device UDID
    -e '(ghp|gho|ghs|ghu)_[A-Za-z0-9]{20,}' -e 'github_pat_[A-Za-z0-9_]{20,}' -e 'AKIA[0-9A-Z]{16}' -e 'xox[abprs]-[A-Za-z0-9]'
)

staged=()
while IFS= read -r -d '' file; do
    staged+=("$file")
done < <(git diff --cached --name-only -z --diff-filter=ACMR)
[ "${#staged[@]}" -eq 0 ] && exit 0

if git grep --cached -nIE "${patterns[@]}" -- "${staged[@]}"; then
    echo "pre-commit: the lines above look private (a personal path, user name, device id, key or token) and this repo is public." >&2
    echo "pre-commit: remove them, then commit again." >&2
    exit 1
fi
