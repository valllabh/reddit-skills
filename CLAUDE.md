# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Single Claude Code skill (`reddit`) for Reddit research and analysis. One skill with smart intent routing across 5 paths. No auth, no config, no background processes. Uses Reddit's public JSON API (`.json` URL suffix).

## Architecture

Single file design: all logic lives in `skills/reddit/SKILL.md` (prompt instructions). No shell scripts, no helper files.

```
reddit-skills/
  CLAUDE.md
  Makefile                    # install, validate, test
  skills/
    reddit/
      SKILL.md                # The entire skill (~236 lines)
  _bmad/                      # BMAD framework (not part of skill)
  _bmad-output/               # Planning artifacts
```

### SKILL.md Section Order (mandatory)

1. YAML Frontmatter (name, description, argument-hint, allowed-tools)
2. Skill Overview
3. Prerequisites Check (jq verification)
4. Intent Detection Rules (priority routing table)
5. Path: Topic Research
6. Path: Thread Analysis
7. Path: Subreddit Profile
8. Path: User Profile
9. Path: Comparison
10. Output Formatting Rules
11. Error Handling Rules

New paths go before Output Formatting Rules. Never reorder existing paths.

### Reddit API

- **No auth**: Public `.json` endpoints only
- **Base URL**: `https://www.reddit.com` (never oauth.reddit.com)
- **Rate limit**: 10 QPM unauthenticated
- **User Agent**: `reddit-skill:v1.0 (claude-code-skill by u/valllabh)`
- **Dependencies**: `curl` + `jq`

### Intent Routing (5 paths)

| Priority | Pattern | Path |
|---|---|---|
| 1 | Reddit URL | Thread Analysis |
| 2 | u/username | User Profile |
| 3 | Comparison language (vs, compare) | Comparison |
| 4 | r/subreddit + topic | Topic Research (scoped) |
| 5 | r/subreddit alone | Subreddit Profile |
| 6 | Default | Topic Research (global) |

## Commands

```bash
make install      # Copy SKILL.md to ~/.claude/skills/reddit/
make validate     # Check SKILL.md has valid frontmatter
make test         # Smoke test Reddit API reachability
make list         # Show skill info
```

## Key Patterns

- curl always uses `-s -A "reddit-skill:v1.0 (claude-code-skill by u/valllabh)"`
- jq filters extract only: title, author, score, num_comments, permalink, selftext/body, created_utc, subreddit
- jq filters convert `created_utc` with `| todate`
- Never extract: awards, flair, media, thumbnail, gildings
- Output format: `## [Type]: [Query]`, Source/Period/Results metadata, content, Sources list
- Error format: `**Error:**` / `**Action:**` (never show raw JSON)
