# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This repository contains a collection of Claude Code skills (plugins) for interacting with Reddit. Skills are developed here and installed globally for use across projects. Each skill follows the established SKILL.md convention used in `~/.claude/skills/`.

## Architecture

### Skill Structure

Each skill lives in its own directory under `skills/`:

```
skills/
  reddit-search/
    SKILL.md          # Skill definition with YAML frontmatter + workflow docs
    lib/              # Supporting scripts (Python/shell)
  reddit-thread/
    SKILL.md
    lib/
  ...
shared/
  reddit-auth.sh      # Shared OAuth2 token management
  reddit-api.sh       # Common API helper functions
  config.env.example   # Template for credentials
```

### SKILL.md Convention

Every skill must have a `SKILL.md` with:
- YAML frontmatter: `name`, `description` (with trigger phrases in quotes), `argument-hint`, `allowed-tools`
- Markdown body: Configuration, Before You Begin, numbered Steps, Error Handling table
- Skill names use kebab case prefixed with `reddit-` (e.g., `reddit-search`, `reddit-thread`)

### Reddit API

- **Auth**: OAuth2 script type app using password grant (`client_id:client_secret` via HTTP Basic Auth)
- **Base URL**: `https://oauth.reddit.com` (not www.reddit.com)
- **Rate limit**: 100 queries per minute (OAuth), 10 QPM unauthenticated
- **Required**: Descriptive `User-Agent` header (Reddit blocks generic agents)
- **Pagination**: `after`, `before`, `limit` (max 100 per request)
- **Credentials**: Stored in `~/.config/reddit-skills/config.env` (never committed)

### Shared Utilities

`shared/` contains reusable auth and API helpers that all skills source. Token refresh is handled automatically. Rate limit headers (`X-Ratelimit-Used`, `X-Ratelimit-Remaining`, `X-Ratelimit-Reset`) are tracked.

## Planned Skills

| Skill | Purpose | Reddit Scopes |
|---|---|---|
| `reddit-search` | Search posts across Reddit or within specific subreddits | `read` |
| `reddit-thread` | Fetch and analyze a thread (post + comments) with AI summary | `read` |
| `reddit-subreddit` | Explore subreddit metadata, rules, stats | `read` |
| `reddit-trending` | Fetch hot/rising/top posts from subreddits | `read` |
| `reddit-user` | Summarize a user's recent activity and interests | `read` |
| `reddit-monitor` | Watch subreddits for keyword matches | `read` |
| `reddit-digest` | Generate digest of top posts from a subreddit list | `read` |
| `reddit-sentiment` | Analyze sentiment around a topic across subreddits | `read` |

## Commands

```bash
# Install a skill globally
make install SKILL=reddit-search

# Install all skills globally
make install-all

# Validate all SKILL.md files have correct frontmatter
make validate

# Run tests
make test

# List all available skills
make list
```

## Development Guidelines

- All skills are read only (scope: `read`). Write operations (post, vote, comment) require explicit user confirmation and separate scope grants.
- Skills must handle rate limiting gracefully and surface remaining quota to the user.
- Each skill should work independently but share auth/API helpers from `shared/`.
- Trigger phrases in skill descriptions should cover natural language variations (minimum 5 triggers).
- Error handling tables must cover auth failures, rate limits, not found, and API errors.
- Log execution to `logs/skill-executions/{skill-name}/` using timestamped markdown files.
