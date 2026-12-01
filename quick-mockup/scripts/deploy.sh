#!/usr/bin/env bash
# deploy.sh — Deploy a quick-mockup (HTML + screenshots) to a UX Site.
#
# Copies the project's html/ folder (and screenshots/ if present) into the
# shared ux-sites repo, then pushes a branch and opens a merge request. The
# deployed mockup becomes browsable at a shared URL you can send to stakeholders.
#
# Run this from the project root (the folder that contains html/).
#
# Usage:
#   bash /path/to/skills/quick-mockup/scripts/deploy.sh --site <site-name>
#
#   --site <site-name>   Required. The folder under sites/ in ux-sites to
#                        deploy into (e.g. "orders-redesign"). Use a short,
#                        url-friendly slug. Reusing an existing name updates
#                        that site.
#   --no-screenshots     Optional. Deploy the html/ only, skip screenshots/.
set -euo pipefail

# --- Parse arguments ---------------------------------------------------------
SITE_NAME=""
INCLUDE_SCREENSHOTS=true
while [[ $# -gt 0 ]]; do
  case "$1" in
    --site)
      SITE_NAME="${2:-}"
      shift 2
      ;;
    --no-screenshots)
      INCLUDE_SCREENSHOTS=false
      shift
      ;;
    *)
      echo "Unknown argument: $1"
      echo "Usage: $0 --site <site-name> [--no-screenshots]"
      exit 1
      ;;
  esac
done

if [[ -z "$SITE_NAME" ]]; then
  echo "Error: --site <site-name> is required."
  echo "Usage: $0 --site <site-name> [--no-screenshots]"
  exit 1
fi

# --- Config ------------------------------------------------------------------
SITES_REPO_URL="git@gitlab.appian-stratus.com:docs/ux-sites.git"
BRANCH="deploy/$SITE_NAME-$(shuf -i 10000-99999 -n 1 2>/dev/null || echo $RANDOM)"
PROJECT_DIR="$(pwd)"
HTML_DIR="$PROJECT_DIR/html"
SCREENSHOTS_DIR="$PROJECT_DIR/screenshots"
TMP_DIR="$(mktemp -d)"

# Clean up temp dir on exit (success or failure)
trap 'rm -rf "$TMP_DIR"' EXIT

# --- Validate inputs ---------------------------------------------------------
if [[ ! -d "$HTML_DIR" ]]; then
  echo "Error: no html/ folder found in $PROJECT_DIR."
  echo "Run this from the project root, after generating the mockup."
  exit 1
fi

if ! command -v glab &>/dev/null; then
  echo "Error: glab (GitLab CLI) is not installed. Install it with: brew install glab"
  exit 1
fi

# --- Clone ux-sites into temp dir --------------------------------------------
echo "▸ Cloning ux-sites..."
git clone --depth 1 "$SITES_REPO_URL" "$TMP_DIR/ux-sites"

# --- Sync mockup to target folder --------------------------------------------
TARGET="$TMP_DIR/ux-sites/sites/$SITE_NAME"
echo "▸ Syncing mockup to sites/$SITE_NAME..."
rm -rf "$TARGET"
mkdir -p "$TARGET"
cp -r "$HTML_DIR/." "$TARGET/"

if [[ "$INCLUDE_SCREENSHOTS" == true && -d "$SCREENSHOTS_DIR" ]]; then
  echo "▸ Including screenshots..."
  cp -r "$SCREENSHOTS_DIR" "$TARGET/screenshots"
elif [[ "$INCLUDE_SCREENSHOTS" == true ]]; then
  echo "▸ No screenshots/ folder found — deploying html only."
fi

# --- Branch, commit, push, MR ------------------------------------------------
echo "▸ Creating branch and MR..."
cd "$TMP_DIR/ux-sites"
git checkout -b "$BRANCH"
git add "sites/$SITE_NAME"
git commit -m "Deploy $SITE_NAME mockup"
git push -u origin "$BRANCH"
glab mr create --fill --yes --target-branch main

echo "✔ Done. MR created on branch: $BRANCH"
