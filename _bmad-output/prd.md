# Product Requirements Document: Reddit Skill for Claude Code

**Version:** 1.0
**Date:** 2026-02-25
**Author:** VJ
**Status:** Draft

## 1. Overview

### 1.1 Product Name

`reddit` - A Claude Code skill for Reddit research and analysis

### 1.2 Summary

A single Claude Code skill that provides intelligent access to Reddit's public data. Users type natural language queries and the skill automatically detects intent, fetches relevant Reddit data via public JSON endpoints, and presents AI processed insight in the terminal. No authentication, no configuration, no context switching to a browser.

### 1.3 Core Principle

One skill. Smart routing. No auth. Fetch, analyze, present.

## 2. User Personas

### 2.1 Developer Researcher

Evaluating libraries, frameworks, or architectural decisions. Wants to know what real developers think, not just what the docs say. Typical queries: "should I use Prisma or Drizzle", "problems with Next.js app router", "compare fastapi vs django".

### 2.2 Tech Lead / Decision Maker

Needs synthesized insight to share with a team or inform a decision. Wants structured output, not raw links. Typical queries: "what does r/devops think about terraform", "compare kubernetes vs docker swarm".

### 2.3 Content Creator

Looking for what developers are talking about, what questions remain unanswered, and what the best takes are on a topic. Typical queries: "trending in r/programming", "unanswered questions about gRPC", "best comments about microservices".

### 2.4 Curious Developer

Wants to quickly understand a community, a person, or a topic without browsing Reddit manually. Typical queries: "tell me about r/rust", "who is u/antirez", a thread URL.

## 3. Functional Requirements

### 3.1 Intent Detection and Routing

The skill must analyze the user's input and route to the correct processing path. Routing is based on input shape, not explicit flags or subcommands.

| ID | Input Pattern | Detected Intent | Priority |
|---|---|---|---|
| R1 | Contains a Reddit URL (`reddit.com/r/.../comments/...`) | Thread Analysis | Highest (most specific) |
| R2 | Contains `u/username` pattern | User Profile | High |
| R3 | Contains `r/subreddit` without a topic query | Subreddit Profile | High |
| R4 | Contains comparison language ("vs", "versus", "compare", "or" between topics) | Comparison | Medium |
| R5 | Contains `r/subreddit` with a topic query | Scoped Search | Medium |
| R6 | Any other text input (default) | Topic Research | Default |

**Priority resolution**: When multiple patterns match, use the highest priority. Example: "compare r/flask and r/django" matches both R3 and R4, but R4 wins because comparison language is present.

### 3.2 Path 1: Thread Analysis

**Trigger**: Reddit URL detected in input (R1)

**Requirements**:

| ID | Requirement |
|---|---|
| T1 | Extract post ID from any valid Reddit URL format (old.reddit.com, www.reddit.com, short links) |
| T2 | Fetch post content and comment tree via `.json` endpoint |
| T3 | Present post title, author, score, subreddit, and age |
| T4 | Summarize the main discussion points |
| T5 | Extract and present top comments with score and author context |
| T6 | Identify areas of agreement and disagreement in the discussion |
| T7 | Handle threads with 0 comments gracefully |

**Variation Detection** (from surrounding query text):

| ID | Query Signal | Behavior |
|---|---|---|
| T8 | "best comments", "top comments", "highlights" | Focus output on extracting the highest value individual comments |
| T9 | "contrarian", "dissenting", "minority view", "unpopular opinion" | Surface well argued comments that disagree with the majority |
| T10 | "quotes", "quotable", "extract" | Pull standalone paragraphs suitable for quoting with attribution |
| T11 | No modifier (just a URL) | Default: full summary with discussion points and top comments |

### 3.3 Path 2: Topic Research

**Trigger**: Default path when no other pattern matches (R6), or subreddit with topic query (R5)

**Requirements**:

| ID | Requirement |
|---|---|
| S1 | Search Reddit via `/search.json` with the user's query |
| S2 | For scoped search (R5), restrict to the specified subreddit |
| S3 | Select top 3 to 5 most relevant results by score and relevance |
| S4 | Fetch comment data for each selected thread |
| S5 | Synthesize a single research report combining insights from all threads |
| S6 | Report must include: key takeaways, common advice, points of disagreement, and links to source threads |
| S7 | Report must NOT be a list of thread summaries. It must be a synthesized narrative |

**Variation Detection**:

| ID | Query Signal | Behavior |
|---|---|---|
| S8 | "unanswered", "no answers", "gaps" | Filter for posts with low comment counts, surface unresolved questions |
| S9 | "should I use", "is X good", "worth it" | Focus on experience reports, pros/cons, alternatives mentioned |
| S10 | "problems with", "issues with", "complaints" | Filter for negative experience threads, common pain points |
| S11 | "how to", "tutorial", "learn" | Focus on educational content, step by step advice, resource recommendations |

### 3.4 Path 3: Subreddit Profile

**Trigger**: `r/subreddit` mentioned without topic query (R3)

**Requirements**:

| ID | Requirement |
|---|---|
| C1 | Fetch subreddit metadata via `/r/{sub}/about.json` |
| C2 | Fetch current hot posts via `/r/{sub}/hot.json` (limit 10) |
| C3 | Present: display name, description, subscriber count, active user count, creation date |
| C4 | Summarize subreddit rules |
| C5 | List current hot topics with scores |
| C6 | Characterize the community: primary focus, tone, activity level |
| C7 | Handle private or nonexistent subreddits with a clear error message |

**Variation Detection**:

| ID | Query Signal | Behavior |
|---|---|---|
| C8 | Two `r/subreddit` mentions with "compare", "vs", "difference" | Fetch both subreddits, present side by side comparison |
| C9 | "related to", "similar to", "like r/X" | Use subreddit search to discover related communities |
| C10 | "rules", "posting guidelines" | Focus output on subreddit rules and posting requirements |

### 3.5 Path 4: User Profile

**Trigger**: `u/username` detected in input (R2)

**Requirements**:

| ID | Requirement |
|---|---|
| U1 | Fetch user profile via `/user/{name}/about.json` |
| U2 | Fetch recent posts via `/user/{name}/submitted.json` (limit 25) |
| U3 | Fetch recent comments via `/user/{name}/comments.json` (limit 25) |
| U4 | Present: account age, total karma, post karma vs comment karma ratio |
| U5 | Identify top subreddits by posting frequency |
| U6 | Summarize areas of interest and expertise based on activity |
| U7 | Highlight recent notable posts or comments (high score) |
| U8 | Handle deleted, suspended, or nonexistent accounts gracefully |

### 3.6 Path 5: Comparison

**Trigger**: Multiple topics with comparison language (R4)

**Requirements**:

| ID | Requirement |
|---|---|
| V1 | Parse 2 to 4 comparison topics from the query |
| V2 | Search Reddit for each topic independently |
| V3 | For each topic: determine discussion volume, overall sentiment, common praise, common complaints |
| V4 | Present side by side comparison table |
| V5 | Highlight key differentiators and areas where one topic clearly leads |
| V6 | Include a brief synthesis paragraph with the overall landscape |

## 4. Non Functional Requirements

### 4.1 Reddit API Compliance

| ID | Requirement |
|---|---|
| N1 | All requests must include a descriptive User Agent header: `reddit-skill:v1.0 (claude-code-skill)` |
| N2 | Must not exceed 10 requests per minute (unauthenticated rate limit) |
| N3 | Must use `https://www.reddit.com` with `.json` suffix, not the OAuth endpoint |
| N4 | Must handle HTTP 429 (rate limited) responses gracefully with a user facing message |
| N5 | Must handle HTTP 403 (forbidden/private) responses gracefully |
| N6 | Must handle HTTP 404 (not found) responses gracefully |

### 4.2 Performance

| ID | Requirement |
|---|---|
| P1 | Thread analysis (single URL) must complete in under 30 seconds |
| P2 | Topic research (search + fetch top threads) must use no more than 6 API calls |
| P3 | Subreddit profile must use no more than 2 API calls |
| P4 | User profile must use no more than 3 API calls |
| P5 | Comparison of N topics must use no more than N+1 API calls |

### 4.3 Platform Compatibility

| ID | Requirement |
|---|---|
| X1 | Must work on macOS (primary development platform) |
| X2 | Must work on Linux |
| X3 | Must require only `curl` and `jq` as external dependencies (commonly available) |
| X4 | Zero configuration required for first use |

### 4.4 Output Quality

| ID | Requirement |
|---|---|
| Q1 | All output must be valid markdown that renders well in terminal |
| Q2 | Research reports must be synthesized narratives, not lists of thread summaries |
| Q3 | All Reddit links in output must be full URLs, not relative paths |
| Q4 | Scores and metadata must be included to help users gauge credibility |
| Q5 | Output must clearly indicate which subreddit and time period data came from |

## 5. Skill Definition

### 5.1 SKILL.md Frontmatter

```yaml
name: reddit
description: >
  Search, analyze, and research Reddit content. Triggers on
  "reddit search", "reddit thread", "reddit research",
  "what does reddit think", "reddit user", "reddit compare",
  "reddit subreddit", "analyze reddit".
argument-hint: [query, URL, r/subreddit, u/username, or comparison]
allowed-tools:
  - Bash
  - Read
  - WebFetch
```

### 5.2 Trigger Phrases

The skill must activate on these natural language patterns:
- "reddit [anything]"
- "search reddit for..."
- "what does reddit think about..."
- "analyze this reddit thread..."
- "tell me about r/..."
- "who is u/..."
- "compare X vs Y on reddit"

## 6. Data Flow

### 6.1 Request Flow

```
User query
  -> SKILL.md instructions (Claude reads and follows)
  -> Intent detection (pattern matching on input)
  -> Bash: curl to Reddit .json endpoints
  -> Claude: parse JSON response
  -> Claude: analyze/summarize/compare
  -> Terminal: formatted markdown output
```

### 6.2 Reddit JSON Endpoints Used

| Endpoint | Used By | Returns |
|---|---|---|
| `/search.json?q={query}&sort=relevance&t=year&limit=10` | Research, Comparison | Search results listing |
| `/r/{sub}/search.json?q={query}&restrict_sr=on&limit=10` | Scoped Search | Subreddit specific search |
| `/comments/{id}.json` | Thread Analysis | Post + comment tree |
| `/r/{sub}/about.json` | Subreddit Profile | Community metadata |
| `/r/{sub}/hot.json?limit=10` | Subreddit Profile | Current hot posts |
| `/user/{name}/about.json` | User Profile | Account metadata |
| `/user/{name}/submitted.json?limit=25` | User Profile | Recent posts |
| `/user/{name}/comments.json?limit=25` | User Profile | Recent comments |
| `/subreddits/search.json?q={query}&limit=5` | Subreddit Discovery | Related communities |

## 7. Error Handling

| Error | User Facing Message |
|---|---|
| HTTP 429 (rate limited) | "Reddit rate limit reached. Wait a minute and try again." |
| HTTP 403 (private/quarantined) | "This subreddit is private or quarantined and cannot be accessed via public API." |
| HTTP 404 (not found) | "Could not find that Reddit resource. Check the URL, username, or subreddit name." |
| Network error | "Could not connect to Reddit. Check your internet connection." |
| Empty search results | "No Reddit discussions found for that query. Try different keywords." |
| Malformed URL | "Could not parse that Reddit URL. Provide a full link to a Reddit post." |
| `jq` not installed | "This skill requires jq for JSON parsing. Install with: brew install jq (macOS) or apt install jq (Linux)." |

## 8. File Structure

```
reddit-skills/
  CLAUDE.md                           # Project guidance for Claude Code
  Makefile                            # install, validate, test targets
  skills/
    reddit/
      SKILL.md                        # Skill definition (routing + all paths)
      lib/
        reddit-fetch.sh               # curl wrappers, User Agent, pagination
  _bmad-output/
    brainstorming/                    # Brainstorming session artifacts
    project-brief.md                  # Project brief
    prd.md                            # This document
```

## 9. Build Phases

### Phase 1: Foundation

**Scope**: Core skill with two highest value paths

| ID | Deliverable |
|---|---|
| B1 | `reddit-fetch.sh` with curl helpers, User Agent, JSON fetching |
| B2 | SKILL.md with intent routing logic |
| B3 | Topic Research path (R6) with synthesis |
| B4 | Thread Analysis path (R1) with summary |
| B5 | Makefile with `install` and `validate` targets |
| B6 | Manual testing across 10+ real queries |

### Phase 2: Complete Routing

**Scope**: All five routing paths operational

| ID | Deliverable |
|---|---|
| B7 | Subreddit Profile path (R3) |
| B8 | User Profile path (R2) |
| B9 | Comparison path (R4) |
| B10 | Scoped Search path (R5) |
| B11 | All variation detection within each path |
| B12 | Error handling for all documented error cases |

### Phase 3: Enhancements

**Scope**: Quality of life improvements

| ID | Deliverable |
|---|---|
| B13 | RSS transport for listing endpoints (reduced rate limit usage) |
| B14 | Auto pagination (transparent multi page fetching) |
| B15 | Topic aliases config (`~/.config/reddit-skills/topics.yaml`) |
| B16 | Multireddit support (`r/python+golang+rust`) |
| B17 | `--format json` output option for piping |

## 10. Out of Scope

- Reddit OAuth authentication
- Write operations (posting, commenting, voting)
- Continuous monitoring, alerts, or background processes
- Integration with external tools (Jira, Slack, Notion, clipboard)
- Scheduled or cron based execution
- Persistent state between skill invocations
- Web UI or dashboard
- Rate limit handling beyond user facing warnings

## 11. Open Questions

1. **jq dependency**: Should the skill require `jq` for JSON parsing or should it use Python's `json` module as an alternative for environments where `jq` is not available?
2. **Comment depth**: How many levels of nested comments should thread analysis include? Top level only, or 2 to 3 levels deep?
3. **Search time range**: Default is `t=year`. Should the skill accept time range modifiers like "recent" (week) or "all time"?
4. **Output length**: Should there be a default max output length to prevent overwhelming the terminal with a massive research report?

## 12. References

- [Reddit JSON API](https://www.reddit.com/dev/api/) (append `.json` to any Reddit URL)
- [Reddit Rate Limits](https://support.reddithelp.com/hc/en-us/articles/16160319875092-Reddit-Data-API-Wiki)
- [Brainstorming Session](brainstorming/brainstorming-session-2026-02-25.md) (74 ideas across 3 techniques)
- [Project Brief](project-brief.md)
