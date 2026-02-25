# claude-reddit-skill

A Claude Code plugin for Reddit research and analysis. Search topics, analyze threads, profile subreddits and users, and compare technologies using Reddit's public API. No authentication required.

## What it does

The skill routes your query to one of five paths based on intent:

| Path | Trigger | Example |
|---|---|---|
| Topic Research | Any search query | `reddit search rust async patterns` |
| Thread Analysis | Reddit URL | `reddit https://reddit.com/r/python/comments/abc123/...` |
| Subreddit Profile | `r/subreddit` alone | `reddit r/golang` |
| User Profile | `u/username` | `reddit u/antirez` |
| Comparison | "vs", "compare" | `reddit compare fastapi vs django` |

All data comes from Reddit's public JSON API (`.json` endpoint suffix). No OAuth, no API keys, no configuration.

## Install

```
/plugin install valllabh/claude-reddit-skill
```

Restart Claude Code after installation.

## Uninstall

```
/plugin uninstall reddit
```

## Prerequisites

Requires `jq` for JSON parsing:

```bash
brew install jq    # macOS
apt install jq     # Linux
```

## Usage

Use the `/reddit` slash command or natural language triggers:

```
/reddit rust error handling best practices
/reddit https://www.reddit.com/r/programming/comments/abc123/some_post/
/reddit r/machinelearning
/reddit u/spez
/reddit compare nextjs vs remix vs astro
```

### Trigger phrases

The skill activates on: `reddit search`, `reddit thread`, `reddit research`, `what does reddit think`, `reddit user`, `reddit compare`, `reddit subreddit`, `analyze reddit`.

### Query modifiers

Topic Research supports modifiers that shape the output:

- "how to", "tutorial", "learn" focuses on educational content
- "problems with", "issues with" surfaces common pain points
- "should I use", "worth it" highlights experience reports and pros/cons
- "unanswered", "gaps" finds unresolved questions
- "recent", "this week" narrows to recent discussions

Thread Analysis supports:

- "best comments", "top comments" extracts highest value comments
- "contrarian", "minority view" surfaces dissenting opinions
- "quotes", "extract" pulls standalone quotable paragraphs

## Project Structure

```
claude-reddit-skill/
  .claude-plugin/
    marketplace.json           Marketplace manifest
  plugins/
    reddit/
      .claude-plugin/
        plugin.json            Plugin manifest
      skills/
        reddit/
          SKILL.md             Skill definition
  README.md
  LICENSE
```

## License

MIT
