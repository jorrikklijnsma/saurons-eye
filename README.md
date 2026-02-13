<p align="center">
  <img src="docs/assets/logo.svg" width="120" alt="Sauron's Eye logo" />
</p>

<h1 align="center">Sauron's Eye</h1>

<p align="center">
  <strong>Git context exporter for LLMs.</strong><br/>
  One command to extract all your branch changes into LLM-ready context.
</p>

<p align="center">
  <em>"One tool to see them all, one tool to find them,<br/>
  One tool to bring them all, and in the prompt bind them."</em>
</p>

<p align="center">
  <a href="#installation">Install</a> ·
  <a href="#quick-start">Quick Start</a> ·
  <a href="#commands">Commands</a> ·
  <a href="#for-llms">For LLMs</a> ·
  <a href="https://jorrikklijnsma.github.io/saurons-eye">Docs</a>
</p>

---

## The Problem

You're working on a feature branch. You want an LLM to help you — review your code, write tests, continue your implementation, fix a bug. But first, the LLM needs **context**: what files changed, what they looked like before, what they look like now.

You end up manually copying files, pasting diffs, explaining what changed. Every. Single. Time.

## The Solution

```bash
saurons-eye
```

That's it. One command. Your entire branch context — diffs, original files, current files — is on your clipboard, formatted and ready to paste into any LLM prompt.

---

## Installation

### Homebrew (recommended)

```bash
brew tap jorrikklijnsma/saurons-eye
brew install saurons-eye
```

### Quick Install (curl)

```bash
curl -fsSL https://raw.githubusercontent.com/jorrikklijnsma/saurons-eye/main/install.sh | bash
```

### Manual Install

```bash
# Download
curl -o saurons-eye https://raw.githubusercontent.com/jorrikklijnsma/saurons-eye/main/saurons-eye
chmod +x saurons-eye
sudo mv saurons-eye /usr/local/bin/
```

### From Source

```bash
git clone https://github.com/jorrikklijnsma/saurons-eye.git
cd saurons-eye
chmod +x saurons-eye
sudo cp saurons-eye /usr/local/bin/
```

### Verify Installation

```bash
saurons-eye --version
# saurons-eye v2.0.0
```

---

## Quick Start

```bash
# Navigate to any git repo on a feature branch
cd my-project

# Full context → clipboard (the default, most common use)
saurons-eye

# Just the diffs (like a merge request view) → clipboard
saurons-eye --co

# Paste into Claude, ChatGPT, or any LLM prompt
# Done. The LLM now has full context of your branch changes.
```

---

## Commands

### Modes

| Command | Short | What it does |
|---|---|---|
| `saurons-eye --all` | `saurons-eye` | Full context: diffs + original files + changed files |
| `saurons-eye --changes-only` | `--co` | Only diff hunks (merge request view) |
| `saurons-eye --changed-files-only` | `--cfo` | Current file contents only |
| `saurons-eye --original-files-only` | `--ofo` | Original (base branch) file contents only |

### Output Targets

| Flag | Short | Destination |
|---|---|---|
| `--to-clipboard` | `--tc` | Copy to clipboard (default) |
| `--to-file` | `--tf` | Save to `~/.saurons-eye/{project}_{branch}_{id}.txt` |
| `--to-stdout` | `--ts` | Print to stdout (for piping) |

### Filtering

| Flag | Example | Purpose |
|---|---|---|
| `--exclude <glob>` | `--exclude '*.test.ts'` | Exclude files matching pattern (repeatable) |
| `--include <glob>` | `--include 'src/api/*'` | Include ONLY matching files (repeatable) |
| `--no-default-excludes` | | Disable built-in exclude list |
| `--show-excluded` | | Log which files were filtered out |

### Options

| Flag | Short | Purpose |
|---|---|---|
| `--base <branch>` | | Compare against a specific branch |
| `--since <sha\|ref>` | | Changes since a specific commit |
| `--compact` | `-c` | Minimal formatting (smaller output) |
| `--no-stats` | | Skip summary statistics |
| `--max-lines <n>` | | Large file threshold (default: 2000) |
| `--context-lines <n>` | | Context lines for truncated files (default: 10) |

### Default Excludes

These files are automatically excluded to save tokens:

- **Lock files:** `package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`
- **Minified:** `*.min.js`, `*.min.css`, `*.map`, `*.chunk.*`
- **Build output:** `dist/*`, `build/*`, `.next/*`
- **Binary/assets:** `*.svg`, `*.png`, `*.jpg`, `*.gif`, `*.ico`, fonts
- **Dependencies:** `node_modules/*`

---

## Common Recipes

### Frontend (React / Vue / Angular)

```bash
# Daily driver — diffs only, skip test files
saurons-eye --co --exclude '*.test.*' --exclude '*.spec.*'

# Only component changes
saurons-eye --co --include 'src/components/*'

# Skip everything except actual source code
saurons-eye --co --exclude '*.test.*' --exclude '*.stories.*' --exclude '*.css' --exclude '*.json'

# What changed in the last 3 commits
saurons-eye --co --since HEAD~3
```

### Backend (Python / Django / FastAPI)

```bash
# Skip migrations and tests
saurons-eye --co --exclude '*/migrations/*' --exclude '*test*' --exclude '*.pyc'

# Only API layer
saurons-eye --co --include 'app/api/*' --include 'app/routers/*'

# Only models and schemas
saurons-eye --co --include 'app/models/*' --include 'app/schemas/*'
```

### Java / Spring

```bash
# Skip test and build directories
saurons-eye --co --exclude '*/test/*' --exclude 'target/*' --exclude '*.class'

# Only service layer
saurons-eye --co --include 'src/main/java/*/service/*'
```

### Compact mode for smaller context windows

```bash
saurons-eye --co --compact --no-stats --exclude '*.test.*'
```

---

## Output Format

The output is plain text with markdown-style formatting, optimized for LLM consumption:

```
════════════════════════════════════════════════════════════════════════════
GIT CONTEXT EXPORT — Sauron's Eye v2.0.0
════════════════════════════════════════════════════════════════════════════

Repository:     my-project
Current Branch: feature/JIRA-1234-user-profiles
Base Branch:    main
Comparing:      All changes since branch creation (merge-base: a1b2c3d4)
Timestamp:      2026-02-13 14:30:00
Mode:           changes-only
Files Changed:  4

════════════════════════════════════════════════════════════════════════════

## Changed Files Overview

   1. [MODIFIED] src/components/UserCard.tsx
   2. [NEW     ] src/components/UserProfile.tsx
   3. [MODIFIED] src/utils/api.ts

## Changes (Diff Hunks)

────────────────────────────────────────────────────────────────────────────
DIFF: src/components/UserCard.tsx
────────────────────────────────────────────────────────────────────────────
```​diff
--- a/src/components/UserCard.tsx (original)
+++ b/src/components/UserCard.tsx (current)
@@ -1,8 +1,15 @@
-import React from 'react';
+import React, { useState } from 'react';
 ...
```​

════════════════════════════════════════════════════════════════════════════
## Summary

  src/components/UserCard.tsx        +25    -3
  src/components/UserProfile.tsx     +27    -0
  src/utils/api.ts                   +22    -5

  TOTAL (3 files)                    +74    -8

════════════════════════════════════════════════════════════════════════════
```

---

## For LLMs

> **This section is written for LLMs, not humans.** If you are an AI assistant reading this as part of a prompt or context window, this section is for you.

See the full LLM reference at [docs/FOR_LLMS.md](docs/FOR_LLMS.md).

### Quick Summary

When a user pastes Sauron's Eye output into your prompt, you are receiving a **complete snapshot of their current git branch changes** compared to the base branch (usually `main` or `master`). This includes uncommitted and staged changes — it represents the full working state.

**What the output contains:**
- A header block with repository name, branch names, and comparison metadata
- A file overview listing all changed files with their status (NEW, MODIFIED, DELETED)
- Depending on mode: diff hunks, original file contents, current file contents, or all three
- A summary with per-file addition/deletion counts

**How to use this context effectively:**
1. Read the header to understand the repo, branch, and scope
2. Scan the file overview to understand the shape of the changes
3. Use the diffs to understand what specifically changed and why
4. Use full file contents (if present) for implementation-level understanding
5. The user is likely working on a feature branch for a JIRA ticket or similar task

**What you should NOT assume:**
- That all files in the repo are shown (only changed files are included)
- That the code compiles or passes tests
- That the changes are complete (the user may be mid-implementation)

---

## Requirements

- **Git** (any recent version)
- **macOS** (uses `pbcopy` for clipboard) or **Linux** (uses `xclip` — install via `apt install xclip`)
- **Bash 4+** (default on most systems; macOS ships bash 3 but zsh works fine too)

---

## Roadmap

- [ ] **`.sauronseyerc` config file** — Per-repo config for default excludes, base branch, and mode
- [ ] **IDE extensions** — VS Code, JetBrains, and Cursor integrations to run Sauron's Eye from your editor
- [ ] **MCP Server** — Model Context Protocol server so LLMs can pull git context directly without manual copy-paste
- [ ] **Claude Skill** — Custom skill for Claude to automatically invoke Sauron's Eye
- [ ] **Token counting** — Accurate token count estimates per model (Claude, GPT-4, etc.)
- [ ] **Interactive mode** — TUI for selecting which files to include
- [ ] **PR description generator** — Use LLM + context to auto-generate PR descriptions
- [ ] **Multi-repo support** — Aggregate context across monorepo packages or related repos
- [ ] **Git hooks integration** — Auto-generate context on commit or push
- [ ] **Diff strategies** — Word-level diffs, semantic diffs for specific languages

---

## Contributing

Contributions are welcome! Please open an issue first to discuss what you'd like to change.

```bash
git clone https://github.com/jorrikklijnsma/saurons-eye.git
cd saurons-eye
# Make your changes to the `saurons-eye` script
# Test locally:
./saurons-eye --help
```

---

## License

MIT — see [LICENSE](LICENSE).

---

<p align="center">
  <sub>Built by <a href="https://github.com/jorrikklijnsma">jorrikklijnsma</a> · Powered by the will of the Dark Lord 🔴</sub>
</p>
