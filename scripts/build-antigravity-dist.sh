#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────
# Build Antigravity distribution from Agent Skills source
#
# Converts skills/ to dist/antigravity/ format:
# - Strips YAML frontmatter from SKILL.md files
# - Flattens skill-name/SKILL.md to skill-name.md
# - Updates internal file references
# - Copies reference docs and tools
# ──────────────────────────────────────────────────────────────

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$REPO_ROOT/dist/antigravity"

RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "${CYAN}${BOLD}Building Antigravity distribution...${NC}"

# Clean and create dist structure
rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR/skills"
mkdir -p "$DIST_DIR/references"
mkdir -p "$DIST_DIR/tools/integrations"

# ── Convert skill files ──────────────────────────────────────
SKILL_COUNT=0
for skill_dir in "$REPO_ROOT"/skills/*/; do
    skill_name=$(basename "$skill_dir")
    skill_file="$skill_dir/SKILL.md"

    if [ ! -f "$skill_file" ]; then
        echo -e "  ${RED}⚠${NC} No SKILL.md in $skill_name — skipping"
        continue
    fi

    # Strip YAML frontmatter (everything between --- markers at top)
    # and update internal references
    awk '
    BEGIN { in_frontmatter=0; frontmatter_done=0; skip_blank=1 }
    /^---$/ && !frontmatter_done {
        if (in_frontmatter) { frontmatter_done=1; next }
        else { in_frontmatter=1; next }
    }
    in_frontmatter && !frontmatter_done { next }
    # Skip leading blank lines after frontmatter
    skip_blank && /^$/ { next }
    { skip_blank=0; print }
    ' "$skill_file" | \
    # Update reference paths: references/foo.md → .marketingskills/references/SKILL_NAME/foo.md
    sed "s|\[references/\([^]]*\)\](references/\([^)]*\))|\[references/\1\](.marketingskills/references/${skill_name}/\2)|g" | \
    # Update tool paths: ../../tools/ → .marketingskills/tools/
    sed 's|../../tools/|.marketingskills/tools/|g' \
    > "$DIST_DIR/skills/${skill_name}.md"

    SKILL_COUNT=$((SKILL_COUNT + 1))
    echo -e "  ${GREEN}✓${NC} $skill_name"
done

echo -e "  ${GREEN}${BOLD}Converted $SKILL_COUNT skills${NC}"

# ── Copy reference files ─────────────────────────────────────
REF_COUNT=0
for ref_dir in "$REPO_ROOT"/skills/*/references/; do
    if [ ! -d "$ref_dir" ]; then continue; fi
    skill_name=$(basename "$(dirname "$ref_dir")")
    mkdir -p "$DIST_DIR/references/$skill_name"
    cp -r "$ref_dir"* "$DIST_DIR/references/$skill_name/" 2>/dev/null || true
    ref_files=$(ls "$ref_dir" 2>/dev/null | wc -l | tr -d ' ')
    REF_COUNT=$((REF_COUNT + ref_files))
done

echo -e "  ${GREEN}${BOLD}Copied $REF_COUNT reference files${NC}"

# ── Copy tools ───────────────────────────────────────────────
if [ -f "$REPO_ROOT/tools/REGISTRY.md" ]; then
    cp "$REPO_ROOT/tools/REGISTRY.md" "$DIST_DIR/tools/"
    echo -e "  ${GREEN}✓${NC} tools/REGISTRY.md"
fi

if [ -d "$REPO_ROOT/tools/integrations" ]; then
    cp -r "$REPO_ROOT/tools/integrations/"*.md "$DIST_DIR/tools/integrations/" 2>/dev/null || true
    int_count=$(ls "$DIST_DIR/tools/integrations/"*.md 2>/dev/null | wc -l | tr -d ' ')
    echo -e "  ${GREEN}✓${NC} $int_count integration guides"
fi

# ── Summary ──────────────────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}Antigravity distribution built at: dist/antigravity/${NC}"
echo -e "  Skills:     $SKILL_COUNT"
echo -e "  References: $REF_COUNT"
echo -e "  Tools:      REGISTRY.md + integrations/"
