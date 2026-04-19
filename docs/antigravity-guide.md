# Marketing Skills for Antigravity — User Guide

> **36 marketing skills for AI agents, powered by Antigravity**

This guide explains how to install, use, and manage marketing skills with [Antigravity](https://github.com/AntimatterAI/antigravity), Google DeepMind's AI coding assistant.

---

## Table of Contents

- [What Are Marketing Skills?](#what-are-marketing-skills)
- [Quick Start](#quick-start)
- [Using Natively in the Repo](#using-natively-in-the-repo)
- [Installing to Other Projects](#installing-to-other-projects)
  - [Install All Skills](#install-all-skills)
  - [Install by Category](#install-by-category)
  - [Install Specific Skills](#install-specific-skills)
  - [Include Tools Registry](#include-tools-registry)
  - [What Gets Installed](#what-gets-installed)
  - [Updating Skills](#updating-skills)
  - [Uninstalling](#uninstalling)
- [Skills Reference](#skills-reference)
  - [Conversion Optimization (CRO)](#conversion-optimization-cro)
  - [Content & Copy](#content--copy)
  - [SEO & Discovery](#seo--discovery)
  - [Paid & Distribution](#paid--distribution)
  - [Measurement & Testing](#measurement--testing)
  - [Growth & Retention](#growth--retention)
  - [Strategy & Monetization](#strategy--monetization)
  - [Sales & RevOps](#sales--revops)
  - [Foundation](#foundation)
- [Product Marketing Context](#product-marketing-context)
- [How It Works](#how-it-works)
- [Configuration](#configuration)
- [FAQ](#faq)
- [Troubleshooting](#troubleshooting)

---

## What Are Marketing Skills?

Marketing skills are markdown files that give AI agents specialized knowledge and workflows for specific marketing tasks — from conversion optimization and copywriting to SEO audits and email sequences.

When installed, your agent recognizes marketing requests and applies expert frameworks, best practices, and structured workflows. Instead of generic marketing advice, you get specific, actionable recommendations built by [Corey Haines](https://corey.co).

---

## Quick Start

### Option A: Use Natively in This Repo

If you've cloned the marketingskills repo and are using Antigravity inside it, **skills already work**. No installation needed.

```bash
# 1. Clone the repo (if you haven't already)
git clone https://github.com/coreyhaines31/marketingskills.git
cd marketingskills

# 2. Open Antigravity and start using skills:
#    "Help me optimize this landing page for conversions"
#    "Write homepage copy for my SaaS"
```

The `AGENTS.md` and `GEMINI.md` files contain `@file` references to the skill index, which Antigravity loads automatically.

### Option B: Install to Another Project

```bash
# 1. Clone marketingskills (if you haven't already)
git clone https://github.com/coreyhaines31/marketingskills.git

# 2. Install into your project
cd marketingskills
./scripts/antigravity-install.sh /path/to/your/project

# 3. Open Antigravity in your project and ask:
#    "Help me optimize this landing page for conversions"
```

---

## Using Natively in the Repo

When Antigravity opens a conversation in the marketingskills repository, it automatically loads the skill index from `dist/antigravity/index.md` via the `@file` reference in `AGENTS.md`/`GEMINI.md`.

### How It Works In-Repo

1. Antigravity reads `AGENTS.md` → finds `@./dist/antigravity/index.md`
2. The index contains all 36 skills with trigger phrases
3. When you ask a marketing question, Antigravity matches it to a skill
4. It reads the full skill from `dist/antigravity/skills/<name>.md`
5. Reference docs load from `dist/antigravity/references/<name>/`
6. Tools registry at `dist/antigravity/tools/REGISTRY.md`

### Example Interactions (In-Repo)

```
"Help me optimize this pricing page"
→ Reads dist/antigravity/skills/page-cro.md → applies CRO framework

"Write a 5-email welcome sequence"
→ Reads dist/antigravity/skills/email-sequence.md → creates sequence

"Audit the SEO on my site"
→ Reads dist/antigravity/skills/seo-audit.md → runs audit framework

"Set up my product marketing context"
→ Reads dist/antigravity/skills/product-marketing-context.md → creates context doc
```

### Rebuilding the Distribution

If you modify skill source files (`skills/*/SKILL.md`), rebuild the Antigravity distribution:

```bash
./scripts/build-antigravity-dist.sh
```

This re-converts all skills, copies references, and updates the distribution.

---

## Installing to Other Projects

### Install All Skills

From the marketingskills repo root:

```bash
./scripts/antigravity-install.sh /path/to/your/project
```

Example:

```bash
./scripts/antigravity-install.sh ~/projects/my-saas-app
./scripts/antigravity-install.sh ~/projects/marketing-site
./scripts/antigravity-install.sh ~/projects/startup-mvp
```

### Install by Category

Install only the skills you need:

```bash
# Conversion optimization skills (6 skills)
./scripts/antigravity-install.sh ~/projects/my-app --category cro

# SEO & discovery skills (8 skills)
./scripts/antigravity-install.sh ~/projects/my-app --category seo

# Content & copy skills (5 skills)
./scripts/antigravity-install.sh ~/projects/my-app --category content
```

Available categories:

| Category | Skills |
|----------|--------|
| `cro` | page-cro, signup-flow-cro, onboarding-cro, form-cro, popup-cro, paywall-upgrade-cro |
| `content` | copywriting, copy-editing, cold-email, email-sequence, social-content |
| `seo` | seo-audit, ai-seo, programmatic-seo, site-architecture, competitor-alternatives, schema-markup, content-strategy, aso-audit |
| `paid` | paid-ads, ad-creative |
| `measurement` | analytics-tracking, ab-test-setup |
| `growth` | referral-program, free-tool-strategy, churn-prevention, community-marketing, lead-magnets |
| `strategy` | marketing-ideas, marketing-psychology, launch-strategy, pricing-strategy, customer-research |
| `sales` | revops, sales-enablement |
| `foundation` | product-marketing-context |

Category installs always include `product-marketing-context` since all skills depend on it.

### Install Specific Skills

Cherry-pick individual skills:

```bash
./scripts/antigravity-install.sh ~/projects/my-app --skills page-cro,copywriting,seo-audit
```

### Include Tools Registry

By default, tools are not installed (to save space). Add `--with-tools` to include the marketing tools registry and integration guides:

```bash
./scripts/antigravity-install.sh ~/projects/my-app --with-tools
```

This adds `REGISTRY.md` and 78 integration guides for tools like GA4, Stripe, Mailchimp, HubSpot, etc.

### List Available Skills

```bash
./scripts/antigravity-install.sh --list
```

### What Gets Installed

After installation, your project looks like this:

```
your-project/
├── AGENTS.md                        ← Updated with @file reference
├── GEMINI.md                        ← Updated with @file reference
├── .marketingskills/
│   ├── index.md                     ← Skill discovery index (loaded as rule)
│   ├── skills/
│   │   ├── page-cro.md              ← Full skill (read on demand)
│   │   ├── copywriting.md
│   │   ├── seo-audit.md
│   │   └── ... (up to 36 files)
│   ├── references/
│   │   ├── page-cro/
│   │   │   └── experiments.md
│   │   ├── copywriting/
│   │   │   ├── copy-frameworks.md
│   │   │   └── natural-transitions.md
│   │   └── ... (reference docs per skill)
│   └── tools/                       ← Only with --with-tools
│       ├── REGISTRY.md
│       └── integrations/
│           ├── ga4.md
│           └── ...
├── .gitignore                       ← .marketingskills/ added
└── ... your project files
```

The `AGENTS.md` and `GEMINI.md` files contain a marked block:

```markdown
# >>> marketingskills
@./.marketingskills/index.md
# <<< marketingskills
```

Antigravity reads the `@file` reference and loads the skill index as a system rule.

### Updating Skills

Re-run the installer. It's idempotent — running it again overwrites skill files with the latest versions and updates references cleanly:

```bash
# Pull latest marketingskills
cd /path/to/marketingskills && git pull

# Rebuild the distribution
./scripts/build-antigravity-dist.sh

# Re-install into your project
./scripts/antigravity-install.sh /path/to/your/project
```

### Uninstalling

```bash
./scripts/antigravity-install.sh /path/to/your/project --uninstall
```

This removes:
- The `.marketingskills/` directory and all skill files
- The marketingskills reference block from `AGENTS.md` and `GEMINI.md`
- The `.marketingskills/` entry from `.gitignore`

If `AGENTS.md` or `GEMINI.md` are empty after cleanup, they are deleted automatically.

#### Options

| Flag | Description |
|------|-------------|
| `--skills <list>` | Install specific skills (comma-separated) |
| `--category <name>` | Install a category of skills |
| `--with-tools` | Include tools registry and integration guides |
| `--no-gitignore` | Don't add `.marketingskills/` to `.gitignore` |
| `--uninstall` | Remove marketing skills from the project |
| `--list` | List all available skills and categories |
| `--help` | Show help |

---

## Skills Reference

### Conversion Optimization (CRO)

| Skill | What It Does | Activate By Saying |
|-------|--------------|--------------------|
| **page-cro** | Optimize any marketing page for conversions | "CRO," "improve conversions," "this page isn't converting" |
| **signup-flow-cro** | Optimize signup/registration flows | "signup conversions," "people aren't signing up" |
| **onboarding-cro** | Optimize post-signup onboarding and activation | "onboarding," "user activation," "time to value" |
| **form-cro** | Optimize lead capture and contact forms | "form optimization," "form abandonment," "too many fields" |
| **popup-cro** | Create and optimize popups, modals, overlays | "exit intent," "popup conversions," "email popup" |
| **paywall-upgrade-cro** | Create in-app upgrade screens and paywalls | "paywall," "upgrade screen," "convert free to paid" |

### Content & Copy

| Skill | What It Does | Activate By Saying |
|-------|--------------|--------------------|
| **copywriting** | Write marketing page copy | "write copy," "headline help," "value proposition" |
| **copy-editing** | Edit and improve existing copy | "edit this copy," "proofread," "tighten this up" |
| **cold-email** | Write B2B cold outreach emails | "cold email," "cold outreach," "prospecting email" |
| **email-sequence** | Design automated email flows | "email sequence," "drip campaign," "welcome sequence" |
| **social-content** | Create social media content | "LinkedIn post," "Twitter thread," "content calendar" |

### SEO & Discovery

| Skill | What It Does | Activate By Saying |
|-------|--------------|--------------------|
| **seo-audit** | Audit and diagnose SEO issues | "SEO audit," "why am I not ranking," "traffic dropped" |
| **ai-seo** | Optimize for AI search engines | "AI search," "get cited by LLMs," "AI SEO" |
| **programmatic-seo** | Create SEO pages at scale | "programmatic SEO," "template pages," "pSEO" |
| **site-architecture** | Plan website structure and navigation | "sitemap," "site structure," "information architecture" |
| **competitor-alternatives** | Create comparison/alternative pages | "competitor comparison," "vs page," "battle card" |
| **schema-markup** | Add structured data and rich snippets | "schema markup," "JSON-LD," "rich snippets" |
| **content-strategy** | Plan what content to create | "content strategy," "content plan," "editorial calendar" |
| **aso-audit** | Optimize App Store/Google Play listings | "ASO," "App Store optimization," "app ranking" |

### Paid & Distribution

| Skill | What It Does | Activate By Saying |
|-------|--------------|--------------------|
| **paid-ads** | Run ad campaigns on Google, Meta, LinkedIn | "paid ads," "Google Ads," "PPC," "ad campaign" |
| **ad-creative** | Generate ad headlines and copy at scale | "ad creative," "ad copy," "ad variations" |

### Measurement & Testing

| Skill | What It Does | Activate By Saying |
|-------|--------------|--------------------|
| **analytics-tracking** | Set up event tracking and measurement | "analytics," "GA4," "event tracking," "UTM" |
| **ab-test-setup** | Design and run A/B tests | "A/B test," "experiment," "split test" |

### Growth & Retention

| Skill | What It Does | Activate By Saying |
|-------|--------------|--------------------|
| **referral-program** | Build referral and affiliate programs | "referral," "affiliate," "refer a friend" |
| **free-tool-strategy** | Plan free tools for lead generation | "free tool," "calculator tool," "lead gen tool" |
| **churn-prevention** | Reduce churn with cancel flows and dunning | "churn," "cancel flow," "retention," "save offer" |
| **community-marketing** | Build community-led growth | "community," "community-led growth," "community strategy" |
| **lead-magnets** | Create lead magnets for email capture | "lead magnet," "ebook," "checklist," "free download" |

### Strategy & Monetization

| Skill | What It Does | Activate By Saying |
|-------|--------------|--------------------|
| **marketing-ideas** | 140 SaaS marketing ideas | "marketing ideas," "growth ideas," "what should I try" |
| **marketing-psychology** | Apply psychological principles to marketing | "marketing psychology," "persuasion," "cognitive bias" |
| **launch-strategy** | Plan product launches | "product launch," "go-to-market," "launch plan" |
| **pricing-strategy** | Make pricing and packaging decisions | "pricing," "freemium," "what should I charge" |
| **customer-research** | Conduct and analyze customer research | "customer research," "user interviews," "JTBD" |

### Sales & RevOps

| Skill | What It Does | Activate By Saying |
|-------|--------------|--------------------|
| **revops** | Revenue operations and lead management | "RevOps," "lead scoring," "pipeline stages" |
| **sales-enablement** | Create sales decks, one-pagers, demo scripts | "sales deck," "pitch deck," "objection handling" |

### Foundation

| Skill | What It Does | Activate By Saying |
|-------|--------------|--------------------|
| **product-marketing-context** | Create foundational product/audience context | "product context," "set up context," "positioning" |

---

## Product Marketing Context

The `product-marketing-context` skill is the foundation. All other skills check for a product context document first, so they understand your product, audience, and positioning without asking repetitive questions.

### First-Time Setup

When you first start using marketing skills, say:

```
"Set up my product marketing context"
```

This creates `.agents/product-marketing-context.md` with your:
- Product overview and positioning
- Target audience and personas
- Problems and pain points
- Competitive landscape
- Differentiation
- Customer language
- Brand voice
- Proof points

### Why This Matters

With product context set up, every other skill just works:
- **copywriting** uses your brand voice and customer language
- **page-cro** understands your conversion goals
- **email-sequence** knows your audience stages
- **seo-audit** understands your target keywords
- **pricing-strategy** knows your market position

Without it, each skill has to ask you foundational questions first.

---

## How It Works

Antigravity loads user rules from `AGENTS.md` and `GEMINI.md` at the project root. The `@file` syntax tells it to read and inject referenced files into its system prompt.

```
┌─────────────────────────────────────────────────────────────┐
│  Antigravity starts conversation                            │
│  ├── Reads AGENTS.md / GEMINI.md                            │
│  ├── Loads @file → .marketingskills/index.md                │
│  ├── Index injected as system rules (~120 lines)            │
│  └── All 36 skills available via trigger phrases            │
│                                                             │
│  User says "Help me optimize this landing page"             │
│  ├── Matches "page-cro" from trigger phrases in index       │
│  ├── Reads .marketingskills/skills/page-cro.md              │
│  ├── Reads .agents/product-marketing-context.md (if exists) │
│  └── Applies CRO analysis framework                        │
│                                                             │
│  Skill says "See references/experiments.md"                 │
│  ├── Reads .marketingskills/references/page-cro/experiments │
│  └── Uses detailed experiment templates                     │
└─────────────────────────────────────────────────────────────┘
```

The index is intentionally lightweight (~120 lines) — it tells Antigravity what's available without loading all 36 skills into context at once. Full skill files are read on demand, keeping the system prompt lean.

---

## Configuration

### Committing Skills to Your Repo

By default, `.marketingskills/` is added to `.gitignore` so skills are local to your machine. If you want your whole team to use the skills:

```bash
# Install without gitignore exclusion
./scripts/antigravity-install.sh /path/to/project --no-gitignore

# Then commit .marketingskills/ to your repo
```

### Coexisting with Other Rules

The installer adds a clearly marked block to `AGENTS.md` / `GEMINI.md`. Your existing rules are untouched. If you already have rules in these files, the marketingskills block is appended at the end.

### Selective Skills After Installation

If you installed all skills but want to slim down, you can manually delete unwanted skill files from `.marketingskills/skills/`. The index still lists them but the agent won't find the file when trying to load.

---

## FAQ

**Q: Do I need to install skills into the marketingskills repo itself?**
No. If you're using Antigravity inside the marketingskills repo, skills work natively. The `AGENTS.md` already contains the `@file` reference to the skill index.

**Q: Can I use skills in every project?**
Yes. Run the installer on each project directory. Each install is independent.

**Q: Does this affect other AI agents in the same project?**
The `AGENTS.md` file is read by multiple agents (Copilot, Cursor, etc.). If you have other agents that read `AGENTS.md`, they will also see the marketingskills index. The `GEMINI.md` file is specific to Gemini-based agents.

**Q: How do skills know about my product?**
All skills check for `.agents/product-marketing-context.md` first. Set it up by saying "Set up my product marketing context."

**Q: Can I use multiple skills in one conversation?**
Yes. Skills cross-reference each other. Ask for CRO, then copywriting, then A/B testing — the agent will read each skill file as needed.

**Q: How much token overhead does this add?**
The index is ~120 lines (~3KB), which is injected into every conversation. Individual skills are only loaded when needed, keeping overhead minimal.

**Q: What if I only need CRO skills?**
Install by category: `./scripts/antigravity-install.sh /path/to/project --category cro`

---

## Troubleshooting

### Skills Not Loading

1. Check that `AGENTS.md` or `GEMINI.md` exists at your project root
2. Verify the `@file` reference points to an existing file:
   ```bash
   cat AGENTS.md | grep marketingskills
   ls -la .marketingskills/index.md
   ```
3. Make sure Antigravity is opened in the project root directory

### Agent Not Finding a Skill

1. Verify the skill file exists:
   ```bash
   ls .marketingskills/skills/page-cro.md
   ```
2. Try being explicit: "Use the page-cro skill to analyze this page"
3. Start a new conversation (rules load at conversation start)

### Product Context Not Found

1. Verify the file exists:
   ```bash
   cat .agents/product-marketing-context.md
   ```
2. If it doesn't exist, say "Set up my product marketing context"
3. The file goes in `.agents/` (cross-agent standard), not `.marketingskills/`

### Conflict with Other Rules

If you have other rules that instruct the model in conflicting ways, they may interact. The marketingskills index is additive — it adds skill awareness without overriding existing behavior.

---

## License

MIT — use these however you want.
