#!/bin/sh
# Update the vendored Matt Pocock skills from upstream.
#
# Vendors a curated subset of github.com/mattpocock/skills into ../skills/,
# flattened (skills/<name>/, dropping the upstream category directories). We do
# not modify the vendored skills, so an update is a clean overwrite — no merge.
#
# Usage:  scripts/update.sh [git-ref]      (default ref: main)
#
# POSIX sh. Requires: git, cp, mktemp.

set -eu

UPSTREAM="https://github.com/mattpocock/skills.git"
REF="${1:-main}"

# --- the curated subset (single source of truth): upstream "category/name" ---
SKILLS="
engineering/ask-matt
engineering/codebase-design
engineering/code-review
engineering/diagnosing-bugs
engineering/domain-modeling
engineering/grill-with-docs
engineering/implement
engineering/improve-codebase-architecture
engineering/prototype
engineering/research
engineering/resolving-merge-conflicts
engineering/setup-matt-pocock-skills
engineering/tdd
engineering/to-spec
engineering/to-tickets
engineering/triage
engineering/wayfinder
productivity/grilling
productivity/grill-me
productivity/handoff
productivity/teach
productivity/writing-great-skills
"

plugin_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
skills_dst="$plugin_dir/skills"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "Cloning $UPSTREAM ..."
git clone --quiet "$UPSTREAM" "$tmp"
git -C "$tmp" checkout --quiet "$REF"
commit=$(git -C "$tmp" rev-parse HEAD)

src="$tmp/skills"
n=0
for cs in $SKILLS; do
	name=${cs#*/}
	if [ ! -d "$src/$cs" ]; then
		echo "WARNING: '$cs' no longer exists upstream — skipping (list may need updating)" >&2
		continue
	fi
	rm -rf "$skills_dst/$name"
	cp -R "$src/$cs" "$skills_dst/$name"
	n=$((n + 1))
done

cp "$tmp/LICENSE" "$plugin_dir/LICENSE"
printf '%s\n' "$commit" >"$plugin_dir/references/UPSTREAM_COMMIT"

echo "Synced $n skills from upstream @ $commit"
echo "Review:  git -C \"$plugin_dir\" status  &&  git diff"
