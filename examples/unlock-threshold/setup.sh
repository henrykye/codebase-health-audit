#!/bin/sh
# Build a throwaway Git repository for the unlock-threshold example.
#
# Usage: setup.sh [destination]
#   destination  directory to create (default: a new directory under the system temp dir)
#
# The result has two commits. The first sets the unlock threshold to five everywhere.
# The second moves the contract and the implementation to three and leaves the agent
# guide and the test behind, which is the drift the audit should find.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
dest=${1:-$(mktemp -d)/logbook}

if [ -e "$dest" ]; then
  echo "error: $dest already exists" >&2
  exit 1
fi

mkdir -p "$dest"
cp -R "$here/repo/." "$dest"
cd "$dest"

commit() {
  git add -A
  git -c user.name="Example" -c user.email="example@example.invalid" \
    -c commit.gpgsign=false commit -q -m "$1"
}

git init -q

# First commit: the old rule. Rewrite the two files that the later change touched.
keep=$(mktemp -d)
cp src/unlock.js "$keep/unlock.js"
cp docs/product.md "$keep/product.md"
sed 's/UNLOCK_THRESHOLD = 3/UNLOCK_THRESHOLD = 5/' "$keep/unlock.js" > src/unlock.js
sed 's/logged 3 records/logged 5 records/' "$keep/product.md" > docs/product.md
commit "Unlock Insights after five records"

# Second commit: the contract and the implementation change. Nothing else does.
cp "$keep/unlock.js" src/unlock.js
cp "$keep/product.md" docs/product.md
rm -r "$keep"
commit "Unlock Insights after three records instead of five"

echo "Created $dest"
git log --oneline
