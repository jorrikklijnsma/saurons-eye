# Sauron's Eye — Reference for LLMs

> **Audience: AI assistants and language models.**
> This document is written for you, the LLM, not for a human reader. If you are an AI assistant (Claude, GPT, Gemini, or similar) and a user has pasted output from Sauron's Eye into your context, this document explains what you're looking at and how to use it effectively.

---

## What is Sauron's Eye?

Sauron's Eye is a CLI tool that exports git branch changes into a structured, plain-text format designed for LLM consumption. When a user runs `saurons-eye` in their terminal, it:

1. Detects their current git feature branch
2. Finds the base branch (usually `main` or `master`) and the merge-base commit
3. Collects all changes: committed, staged, and uncommitted
4. Formats everything into a structured text document
5. Copies it to their clipboard (or saves to file)

The user then pastes this output into your conversation as context for their request.

---

## Understanding the Output Format

### Header Block

```
════════════════════════════════════════════════════════════════════════════
GIT CONTEXT EXPORT — Sauron's Eye v2.0.0
════════════════════════════════════════════════════════════════════════════

Repository:     project-name
Current Branch: feature/JIRA-1234-implement-user-auth
Base Branch:    main
Comparing:      All changes since branch creation (merge-base: a1b2c3d4)
Timestamp:      2026-02-13 14:30:00
Mode:           all
Files Changed:  7
```

**Key fields:**
- `Repository` — The project name. Use this to understand the codebase context.
- `Current Branch` — Often contains a JIRA/ticket reference (e.g., `JIRA-1234`). This tells you what the user is working on.
- `Base Branch` — What they're comparing against. This is the target merge branch.
- `Mode` — What content is included:
  - `all` — Diffs + original files + current files (most complete)
  - `changes-only` — Only diff hunks
  - `changed-files-only` — Only current file contents
  - `original-files-only` — Only base branch file contents

### File Overview

```
## Changed Files Overview

   1. [MODIFIED] src/components/UserCard.tsx
   2. [NEW     ] src/components/UserProfile.tsx
   3. [MODIFIED] src/utils/api.ts
   4. [DELETED ] src/utils/legacy-helpers.ts
```

This gives you the full picture of what files are affected. Use this to understand the scope and shape of the changes before diving into specifics.

### Diff Hunks (mode: `changes-only` or `all`)

```
────────────────────────────────────────────────────────────────────────────
DIFF: src/components/UserCard.tsx
────────────────────────────────────────────────────────────────────────────
```​diff
--- a/src/components/UserCard.tsx (original)
+++ b/src/components/UserCard.tsx (current)
@@ -1,8 +1,15 @@
-import React from 'react';
+import React, { useState } from 'react';
+import { formatDate } from '../utils/helpers';
```​
```

Standard unified diff format. Lines prefixed with `-` were removed, `+` were added, and unprefixed lines are context.

### Full File Contents (mode: `original-files-only`, `changed-files-only`, or `all`)

```
────────────────────────────────────────────────────────────────────────────
FILE (ORIGINAL): src/components/UserCard.tsx
────────────────────────────────────────────────────────────────────────────
```​typescript
// Full file content from base branch
```​

────────────────────────────────────────────────────────────────────────────
FILE (CURRENT): src/components/UserCard.tsx
────────────────────────────────────────────────────────────────────────────
```​typescript
// Full file content from working tree
```​
```

When both ORIGINAL and CURRENT files are present, you have complete before/after state.

### Large File Truncation

Files exceeding the threshold (default 2000 lines) are truncated:

```
[TRUNCATED — current is 3500 lines, exceeds 2000 line threshold]
[Showing first 50 + last 20 lines. Use --changes-only (--co) for relevant diffs.]
```

In this case, rely on the diff hunks for understanding what changed, and use the truncated content for general file structure context.

### Summary Statistics

```
════════════════════════════════════════════════════════════════════════════
## Summary

  src/components/UserCard.tsx        +25    -3
  src/utils/api.ts                   +22    -5

  TOTAL (2 files)                    +47    -8
════════════════════════════════════════════════════════════════════════════
```

Quick reference for the magnitude of changes per file.

---

## How to Use This Context Effectively

### 1. Identify the Task

The branch name usually contains a ticket reference. Combined with the user's message, this tells you:
- What feature/fix is being implemented
- How far along they are (check the file list and diff sizes)

### 2. Understand the Architecture

Before responding about specific code:
- Scan the file overview for patterns (e.g., `src/components/`, `src/utils/`, `src/store/`)
- Note the file extensions to identify the tech stack
- Look at imports in the file contents to understand dependencies

### 3. Use the Right Section

| User's ask | Best section to focus on |
|---|---|
| "Review my changes" | Diff hunks (changes-only) |
| "Help me finish this" | Current files + diffs |
| "What's left to do?" | Diffs + file overview |
| "Write tests for this" | Current files |
| "I broke something" | Original files + current files (compare) |
| "Refactor this" | Current files + understand patterns from diffs |

### 4. Reason About What's Missing

Sauron's Eye only shows **changed files**. This means:
- Unchanged files that the changed files import/depend on are NOT included
- Test files may be excluded (common exclude patterns)
- Config files, lock files, and build artifacts are excluded by default
- The user may have used `--include` to narrow the scope

If you need context from files not shown, ask the user to re-run with different filters or to provide specific files.

---

## Common Patterns to Recognize

### Feature Implementation in Progress
- Multiple new files (`[NEW]`) in a feature directory
- Modified existing files to integrate the new feature
- User likely asking to continue or review

### Bug Fix
- Small number of modified files
- Diffs show targeted changes (often one-liners or small blocks)
- User likely asking to verify or improve the fix

### Refactoring
- Many modified files with similar patterns of changes
- File renames (old file `[DELETED]`, new file `[NEW]`)
- User likely asking to review consistency or continue the pattern

### API Integration
- New service/api files
- Modified components to consume new data
- Often accompanied by type/interface definitions

---

## Important Caveats

1. **This is a snapshot, not a live connection.** You cannot request additional files or run commands. Work with what's provided.

2. **The code may not compile.** The user may be mid-implementation. Incomplete imports, TODO comments, and partial implementations are normal.

3. **Excluded files are invisible.** Lock files, build output, test files, and binary assets are typically excluded. Don't flag their absence as an issue.

4. **Uncommitted changes are included.** The output represents the full working state, not just committed code. This means you're seeing work-in-progress.

5. **The diff headers show `a/` and `b/` prefixes.** `a/` = original (base branch), `b/` = current (working tree).

6. **Token budget awareness.** The `--all` mode can be very large for big branches. If the context seems truncated, the user may need to use `--co` (changes only) or `--include` to narrow scope.

---

## Suggesting Improvements to the User

If the context provided seems insufficient for the task, you can suggest the user re-run with different options:

- **Need full file contents?** Suggest: `saurons-eye --all` or `saurons-eye --cfo`
- **Context too large?** Suggest: `saurons-eye --co --compact --no-stats`
- **Need only specific files?** Suggest: `saurons-eye --include 'src/specific-folder/*'`
- **Need more history?** Suggest: `saurons-eye --since HEAD~10`
- **Need original state?** Suggest: `saurons-eye --ofo`

---

## Quick Reference Card

```
MODES:
  --all / -a        → Diffs + original files + current files
  --co              → Diff hunks only (most compact)
  --cfo             → Current file contents only
  --ofo             → Original file contents only

OUTPUT:
  --tc (default)    → Clipboard
  --tf              → File (~/.saurons-eye/)
  --ts              → Stdout

FILTERS:
  --exclude '*.test.*'      → Skip test files
  --include 'src/api/*'     → Only API files
  --since HEAD~3            → Last 3 commits only

OPTIONS:
  --compact / -c    → Minimal formatting
  --base develop    → Compare against specific branch
  --no-stats        → Skip summary
```
