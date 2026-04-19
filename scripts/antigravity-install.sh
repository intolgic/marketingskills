#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────
# marketingskills → Antigravity installer
#
# Installs marketing skills into any project so Antigravity
# picks them up via AGENTS.md / GEMINI.md @file references.
#
# Usage:
#   ./scripts/antigravity-install.sh /path/to/project
#   ./scripts/antigravity-install.sh /path/to/project --skills page-cro,copywriting
#   ./scripts/antigravity-install.sh /path/to/project --category cro
#   ./scripts/antigravity-install.sh /path/to/project --with-tools
#   ./scripts/antigravity-install.sh /path/to/project --uninstall
#   ./scripts/antigravity-install.sh --list
#
# Skills are loaded on demand — the index tells Antigravity
# which skill to read when the user's request matches triggers.
# ──────────────────────────────────────────────────────────────

set -euo pipefail

# ── Colors ────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# ── Resolve script location → repo root ──────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$REPO_ROOT/dist/antigravity"

# ── Category definitions (POSIX-compatible, no bash 4+ needed) ─
get_category() {
    case "$1" in
        cro)         echo "page-cro signup-flow-cro onboarding-cro form-cro popup-cro paywall-upgrade-cro" ;;
        content)     echo "copywriting copy-editing cold-email email-sequence social-content" ;;
        seo)         echo "seo-audit ai-seo programmatic-seo site-architecture competitor-alternatives schema-markup content-strategy aso-audit" ;;
        paid)        echo "paid-ads ad-creative" ;;
        measurement) echo "analytics-tracking ab-test-setup" ;;
        growth)      echo "referral-program free-tool-strategy churn-prevention community-marketing lead-magnets" ;;
        strategy)    echo "marketing-ideas marketing-psychology launch-strategy pricing-strategy customer-research" ;;
        sales)       echo "revops sales-enablement" ;;
        foundation)  echo "product-marketing-context" ;;
        *)           echo "" ;;
    esac
}

# All skills (derived from dist)
ALL_SKILLS=""
if [ -d "$DIST_DIR/skills" ]; then
    ALL_SKILLS=$(ls "$DIST_DIR/skills/"*.md 2>/dev/null | xargs -I{} basename {} .md | sort)
fi

# ── Parse arguments ───────────────────────────────────────────
TARGET_DIR=""
UNINSTALL=false
ADD_GITIGNORE=true
WITH_TOOLS=false
SELECTED_SKILLS=""
SELECTED_CATEGORY=""
LIST_ONLY=false

usage() {
    echo -e "${BOLD}marketingskills → Antigravity installer${NC}"
    echo ""
    echo "Usage:"
    echo "  $0 <target-project-path> [options]"
    echo ""
    echo "Options:"
    echo "  --skills <list>    Install specific skills (comma-separated)"
    echo "  --category <name>  Install a category: cro, content, seo, paid,"
    echo "                     measurement, growth, strategy, sales, foundation"
    echo "  --with-tools       Include tools registry and integration guides"
    echo "  --no-gitignore     Don't add .marketingskills/ to .gitignore"
    echo "  --uninstall        Remove marketing skills from the target project"
    echo "  --list             List all available skills and categories"
    echo "  --help             Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 ~/projects/my-app"
    echo "  $0 ~/projects/my-app --skills page-cro,copywriting,seo-audit"
    echo "  $0 ~/projects/my-app --category cro"
    echo "  $0 ~/projects/my-app --with-tools"
    echo "  $0 ~/projects/my-app --uninstall"
    echo "  $0 --list"
    exit 0
}

list_skills() {
    echo -e "${BOLD}Available Marketing Skills${NC}"
    echo ""
    echo -e "${CYAN}Categories:${NC}"
    echo ""
    echo -e "  ${BOLD}cro${NC} — Conversion Optimization"
    echo "    page-cro, signup-flow-cro, onboarding-cro, form-cro, popup-cro, paywall-upgrade-cro"
    echo ""
    echo -e "  ${BOLD}content${NC} — Content & Copy"
    echo "    copywriting, copy-editing, cold-email, email-sequence, social-content"
    echo ""
    echo -e "  ${BOLD}seo${NC} — SEO & Discovery"
    echo "    seo-audit, ai-seo, programmatic-seo, site-architecture, competitor-alternatives,"
    echo "    schema-markup, content-strategy, aso-audit"
    echo ""
    echo -e "  ${BOLD}paid${NC} — Paid & Distribution"
    echo "    paid-ads, ad-creative"
    echo ""
    echo -e "  ${BOLD}measurement${NC} — Measurement & Testing"
    echo "    analytics-tracking, ab-test-setup"
    echo ""
    echo -e "  ${BOLD}growth${NC} — Growth & Retention"
    echo "    referral-program, free-tool-strategy, churn-prevention, community-marketing, lead-magnets"
    echo ""
    echo -e "  ${BOLD}strategy${NC} — Strategy & Monetization"
    echo "    marketing-ideas, marketing-psychology, launch-strategy, pricing-strategy, customer-research"
    echo ""
    echo -e "  ${BOLD}sales${NC} — Sales & RevOps"
    echo "    revops, sales-enablement"
    echo ""
    echo -e "  ${BOLD}foundation${NC} — Foundation"
    echo "    product-marketing-context"
    echo ""
    echo -e "${BOLD}Total: 36 skills${NC}"
    exit 0
}

for arg in "$@"; do
    case "$arg" in
        --uninstall)     UNINSTALL=true ;;
        --no-gitignore)  ADD_GITIGNORE=false ;;
        --with-tools)    WITH_TOOLS=true ;;
        --list)          LIST_ONLY=true ;;
        --help|-h)       usage ;;
        --skills)        ;; # value comes next
        --category)      ;; # value comes next
        -*)              echo -e "${RED}Unknown option: $arg${NC}" >&2; exit 1 ;;
        *)
            # Handle --skills and --category values
            prev="${@:$(($# - 1)):1}" 2>/dev/null || prev=""
            ;;
    esac
done

# Re-parse for --skills and --category values (positional)
ARGS=("$@")
for i in "${!ARGS[@]}"; do
    case "${ARGS[$i]}" in
        --skills)
            SELECTED_SKILLS="${ARGS[$((i+1))]:-}"
            ;;
        --category)
            SELECTED_CATEGORY="${ARGS[$((i+1))]:-}"
            ;;
        --uninstall|--no-gitignore|--with-tools|--list|--help|-h)
            ;;
        -*)
            ;;
        *)
            # If not a value for a flag, treat as target dir
            prev_idx=$((i - 1))
            if [ $prev_idx -ge 0 ]; then
                prev_arg="${ARGS[$prev_idx]}"
                if [ "$prev_arg" = "--skills" ] || [ "$prev_arg" = "--category" ]; then
                    continue
                fi
            fi
            TARGET_DIR="${ARGS[$i]}"
            ;;
    esac
done

if [ "$LIST_ONLY" = true ]; then
    list_skills
fi

if [ -z "$TARGET_DIR" ]; then
    echo -e "${RED}Error: No target project path provided.${NC}" >&2
    echo ""
    usage
fi

# Resolve to absolute path
TARGET_DIR="$(cd "$TARGET_DIR" 2>/dev/null && pwd)" || {
    echo -e "${RED}Error: Target directory does not exist: $TARGET_DIR${NC}" >&2
    exit 1
}

# Verify dist exists
if [ ! -d "$DIST_DIR" ]; then
    echo -e "${RED}Error: Distribution not found at $DIST_DIR${NC}" >&2
    echo -e "${RED}Run ./scripts/build-antigravity-dist.sh first.${NC}" >&2
    exit 1
fi

MKTG_DIR="$TARGET_DIR/.marketingskills"

# ── Determine which skills to install ─────────────────────────
INSTALL_SKILLS=""

if [ -n "$SELECTED_SKILLS" ]; then
    # Comma-separated list
    INSTALL_SKILLS=$(echo "$SELECTED_SKILLS" | tr ',' '\n')
elif [ -n "$SELECTED_CATEGORY" ]; then
    CATEGORY_SKILLS="$(get_category "$SELECTED_CATEGORY")"
    if [ -z "$CATEGORY_SKILLS" ]; then
        echo -e "${RED}Error: Unknown category '$SELECTED_CATEGORY'. Use --list to see categories.${NC}" >&2
        exit 1
    fi
    INSTALL_SKILLS="$CATEGORY_SKILLS"
    # Always include product-marketing-context (foundation)
    if [ "$SELECTED_CATEGORY" != "foundation" ]; then
        INSTALL_SKILLS="product-marketing-context $INSTALL_SKILLS"
    fi
else
    # Install all
    INSTALL_SKILLS="$ALL_SKILLS"
fi

# ── Marker comments for idempotent insertion ──────────────────
MARKER_START="# >>> marketingskills"
MARKER_END="# <<< marketingskills"

# ── Uninstall ─────────────────────────────────────────────────
if [ "$UNINSTALL" = true ]; then
    echo -e "${CYAN}📊 Uninstalling marketing skills from: ${BOLD}$TARGET_DIR${NC}"

    # Remove .marketingskills directory
    if [ -d "$MKTG_DIR" ]; then
        rm -rf "$MKTG_DIR"
        echo -e "  ${GREEN}✓${NC} Removed .marketingskills/"
    else
        echo -e "  ${YELLOW}⚠${NC} .marketingskills/ not found — skipping"
    fi

    # Remove marketingskills block from AGENTS.md and GEMINI.md
    for file in "AGENTS.md" "GEMINI.md"; do
        filepath="$TARGET_DIR/$file"
        if [ -f "$filepath" ]; then
            if grep -q "$MARKER_START" "$filepath" 2>/dev/null; then
                sed -i.bak "/$MARKER_START/,/$MARKER_END/d" "$filepath"
                rm -f "$filepath.bak"

                if [ ! -s "$filepath" ] || ! grep -q '[^[:space:]]' "$filepath"; then
                    rm "$filepath"
                    echo -e "  ${GREEN}✓${NC} Removed $file (was empty after cleanup)"
                else
                    echo -e "  ${GREEN}✓${NC} Cleaned marketingskills references from $file"
                fi
            else
                echo -e "  ${YELLOW}⚠${NC} No marketingskills references in $file — skipping"
            fi
        fi
    done

    # Remove .marketingskills/ from .gitignore
    gitignore="$TARGET_DIR/.gitignore"
    if [ -f "$gitignore" ] && grep -q '\.marketingskills/$' "$gitignore" 2>/dev/null; then
        sed -i.bak '/\.marketingskills\/$/d' "$gitignore"
        # Also remove the comment line above it
        sed -i.bak '/^# Marketing skills/d' "$gitignore"
        rm -f "$gitignore.bak"
        echo -e "  ${GREEN}✓${NC} Removed .marketingskills/ from .gitignore"
    fi

    echo -e "${GREEN}${BOLD}📊 Marketing skills uninstalled.${NC}"
    exit 0
fi

# ── Install ───────────────────────────────────────────────────
echo -e "${CYAN}📊 Installing marketing skills into: ${BOLD}$TARGET_DIR${NC}"

# 1. Create directory structure
mkdir -p "$MKTG_DIR/skills"
mkdir -p "$MKTG_DIR/references"
echo -e "  ${GREEN}✓${NC} Created .marketingskills/"

# 2. Copy index file
cp "$DIST_DIR/index.md" "$MKTG_DIR/"
echo -e "  ${GREEN}✓${NC} Copied index.md"

# 3. Copy skill files
SKILL_COUNT=0
for skill in $INSTALL_SKILLS; do
    skill=$(echo "$skill" | tr -d ' ')
    src="$DIST_DIR/skills/${skill}.md"
    if [ ! -f "$src" ]; then
        echo -e "  ${YELLOW}⚠${NC} Skill not found: $skill — skipping"
        continue
    fi

    cp "$src" "$MKTG_DIR/skills/"
    SKILL_COUNT=$((SKILL_COUNT + 1))

    # Copy references if they exist
    ref_dir="$DIST_DIR/references/$skill"
    if [ -d "$ref_dir" ]; then
        mkdir -p "$MKTG_DIR/references/$skill"
        cp -r "$ref_dir/"* "$MKTG_DIR/references/$skill/" 2>/dev/null || true
    fi
done

echo -e "  ${GREEN}✓${NC} Installed $SKILL_COUNT skills"

# 4. Copy tools (optional)
if [ "$WITH_TOOLS" = true ]; then
    mkdir -p "$MKTG_DIR/tools/integrations"
    if [ -f "$DIST_DIR/tools/REGISTRY.md" ]; then
        cp "$DIST_DIR/tools/REGISTRY.md" "$MKTG_DIR/tools/"
    fi
    if [ -d "$DIST_DIR/tools/integrations" ]; then
        cp -r "$DIST_DIR/tools/integrations/"* "$MKTG_DIR/tools/integrations/" 2>/dev/null || true
    fi
    echo -e "  ${GREEN}✓${NC} Copied tools registry and integration guides"
fi

# 5. Insert @file reference into AGENTS.md and GEMINI.md
insert_refs() {
    local file="$1"
    local filepath="$TARGET_DIR/$file"

    local block="$MARKER_START
@./.marketingskills/index.md
$MARKER_END"

    if [ -f "$filepath" ]; then
        if grep -q "$MARKER_START" "$filepath" 2>/dev/null; then
            # Idempotent update: delete old block, append fresh one
            sed -i.bak '/^# >>> marketingskills/,/^# <<< marketingskills/d' "$filepath"
            rm -f "$filepath.bak"
            # Remove trailing blank lines
            sed -i.bak -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$filepath"
            rm -f "$filepath.bak"
            echo "" >> "$filepath"
            echo "$block" >> "$filepath"
            echo -e "  ${GREEN}✓${NC} Updated marketingskills references in $file"
        else
            echo "" >> "$filepath"
            echo "$block" >> "$filepath"
            echo -e "  ${GREEN}✓${NC} Added marketingskills references to $file"
        fi
    else
        echo "$block" > "$filepath"
        echo -e "  ${GREEN}✓${NC} Created $file with marketingskills references"
    fi
}

insert_refs "AGENTS.md"
insert_refs "GEMINI.md"

# 6. Add .marketingskills/ to .gitignore
if [ "$ADD_GITIGNORE" = true ]; then
    gitignore="$TARGET_DIR/.gitignore"
    if [ -f "$gitignore" ]; then
        if ! grep -q '\.marketingskills/$' "$gitignore" 2>/dev/null; then
            echo "" >> "$gitignore"
            echo "# Marketing skills (installed via marketingskills/antigravity)" >> "$gitignore"
            echo ".marketingskills/" >> "$gitignore"
            echo -e "  ${GREEN}✓${NC} Added .marketingskills/ to .gitignore"
        else
            echo -e "  ${YELLOW}⚠${NC} .marketingskills/ already in .gitignore"
        fi
    else
        echo "# Marketing skills (installed via marketingskills/antigravity)" > "$gitignore"
        echo ".marketingskills/" >> "$gitignore"
        echo -e "  ${GREEN}✓${NC} Created .gitignore with .marketingskills/"
    fi
fi

# 7. Summary
echo ""
echo -e "${GREEN}${BOLD}📊 Marketing skills installed successfully!${NC}"
echo ""
echo -e "${BOLD}Installed:${NC} $SKILL_COUNT skills"
if [ "$WITH_TOOLS" = true ]; then
    echo -e "${BOLD}Tools:${NC} Registry + integration guides included"
fi
echo ""
echo -e "Open ${CYAN}Antigravity${NC} in ${BOLD}$TARGET_DIR${NC} and ask for marketing help:"
echo -e "  • ${CYAN}\"Help me optimize this landing page\"${NC}"
echo -e "  • ${CYAN}\"Write homepage copy for my SaaS\"${NC}"
echo -e "  • ${CYAN}\"Set up GA4 tracking for signups\"${NC}"
echo -e "  • ${CYAN}\"Create a welcome email sequence\"${NC}"
echo ""
echo -e "${BOLD}First time?${NC} Run ${CYAN}\"Set up my product marketing context\"${NC} to create"
echo -e "  .agents/product-marketing-context.md — all skills use it."
echo ""
echo -e "${YELLOW}To uninstall:${NC} $0 $TARGET_DIR --uninstall"
echo -e "${YELLOW}To list skills:${NC} $0 --list"
