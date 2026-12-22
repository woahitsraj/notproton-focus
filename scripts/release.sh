#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tag="v${1:?Pass a version}"
commit=$(git rev-parse HEAD)
[[ -z "$(git status --porcelain)" && "$(git ls-remote origin refs/heads/main | cut -f1)" == "$commit" ]] ||
  { echo 'Start from a clean checkout of the published main branch.'; exit 1; }
./scripts/notarize.sh "$1"
./scripts/verify.sh "$tag"
repo=$(gh repo view --json url --jq .url)
name=NotProton-Focus
beta=false
title="NotProton Focus $tag"
if [[ "$tag" == *-beta.* ]]; then
  beta=true
  title="$title · Experimental FEX support"
fi
cat > dist/notes.md <<NOTES
**[Download for Mac (.dmg)]($repo/releases/download/$tag/$name.dmg)** · [ZIP]($repo/releases/download/$tag/$name.zip) · [Installation guide]($repo/blob/$tag/README.md#install)

NOTES
if [[ "$beta" == true ]]; then
  cat >> dist/notes.md <<NOTES
This beta adds an arm64 plugin for FEX alongside the Rosetta version. Both architectures passed loader tests. We still need feedback from a full game launch on FEX.

Select the NotProton ARM64/FEX runner for a game, enable **Focus fullscreen game on launch**, then launch from Big Picture. Please [report whether the game came to the front]($repo/issues) with the game name, macOS version and runner. [Return to the stable Rosetta download]($repo/releases/latest) at any time.

NOTES
fi
cat >> dist/notes.md <<NOTES
The Focus helper and library are signed with Developer ID and notarized by Apple. To update, quit Steam and replace both the **focus** folder and **plugins/notproton-focus.conf**. Leave the helper inside that folder.

The disk image includes Apple’s notarization ticket. The ZIP contains the same signed Mac code. macOS may still ask you to confirm opening a download.
NOTES
gh release create "$tag" "dist/$name".{zip,dmg}{,.sha256} --draft --prerelease="$beta" --target "$commit" \
  --title "$title" --notes-file dist/notes.md
git push origin "$commit:refs/tags/$tag"
