# Project Brief: Reddit Skill for Claude Code

## Problem Statement

Developers and researchers need quick access to Reddit's collective knowledge during their workflow. Currently this requires context switching to a browser, manually searching Reddit, reading through threads, and mentally synthesizing insights. This breaks flow and wastes time.

## Solution

A single Claude Code skill called `reddit` that fetches and analyzes Reddit content using public JSON endpoints. The user types natural language queries and the skill intelligently routes to the right operation, fetches data, and presents AI processed insight directly in the terminal.

## Core Principle

One skill. Smart routing. No auth required. Focused on fetch, analyze, present.

## User Experience

```
reddit "what does r/devops think about terraform?"
reddit "https://reddit.com/r/golang/comments/abc123/..."
reddit "tell me about r/kubernetes"
reddit "who is u/antirez"
reddit "compare react vs vue vs svelte"
```

The user never thinks about which command to use. They describe what they want and the skill figures it out.

## Intent Routing

| Input Shape | Detected Intent | Behavior |
|---|---|---|
| Reddit URL | Thread Analysis | Fetch post and comments, summarize discussion, extract key insights and best comments |
| `r/subreddit` without query | Subreddit Profile | Show metadata, subscriber count, activity level, posting rules, topic breakdown |
| `u/username` | User Profile | Summarize recent activity, top subreddits, interests, expertise areas |
| Multiple topics with comparison language | Compare | Search each topic, produce side by side analysis |
| Topic keyword or natural language question | Research | Search Reddit, fetch top threads, synthesize a single report with key takeaways |

## Technical Constraints

- **No authentication**: Uses Reddit public JSON endpoints (append `.json` to any Reddit URL)
- **Rate limit**: 10 requests per minute (unauthenticated). Skills must be efficient with API calls
- **One shot execution**: Claude Code skills run once and exit. No background monitoring, no alerts, no cron, no persistent processes
- **Terminal output only**: Results render as markdown in the CLI. No integrations with external tools
- **User Agent required**: Reddit blocks requests without a descriptive User Agent header

## Architecture

```
reddit (SKILL.md)
  |
  +-- Intent Detection
  |     Claude analyzes the user query and determines the routing path
  |
  +-- Fetch Layer (shared shell utilities)
  |     curl wrappers with User Agent, auto pagination, RSS/JSON selection
  |
  +-- Processing
  |     Claude summarizes, compares, extracts, or analyzes the fetched data
  |
  +-- Output
        Terminal markdown (default), optional --format json for piping
```

### Fetch Layer Details

- **JSON endpoints**: `https://www.reddit.com/r/{sub}/search.json`, `https://www.reddit.com/comments/{id}.json`, etc.
- **RSS endpoints**: `https://www.reddit.com/r/{sub}/.rss` for lightweight listing fetches
- **Auto pagination**: Fetch up to 250 results behind the scenes using `after` parameter. User never sees pagination
- **Rate awareness**: Track requests and warn if approaching 10 QPM limit

### File Structure

```
skills/
  reddit/
    SKILL.md              # Skill definition with routing logic and all intent paths
    lib/
      reddit-fetch.sh     # Shared curl helpers, User Agent, pagination, rate tracking
```

## Routing Paths (Detailed)

### Path 1: Thread Analysis

**Trigger**: User provides a Reddit URL

**Steps**:
1. Extract post ID from URL
2. Fetch `https://www.reddit.com/comments/{id}.json`
3. Parse post body and top comments (sorted by best)
4. Present: post summary, key discussion points, best comments with context, areas of agreement/disagreement

**Variations** (detected from user query language):
- "summarize this thread" -> standard summary
- "best comments from this thread" -> extract top scored and most insightful comments
- "what are the contrarian views" -> surface well argued minority opinions
- "extract quotes from this thread" -> pull quotable paragraphs with attribution

### Path 2: Topic Research (default path)

**Trigger**: User provides a topic, keyword, or natural language question

**Steps**:
1. Search `https://www.reddit.com/search.json?q={query}&sort=relevance&t=year`
2. Pick top 3 to 5 most relevant threads (by score and relevance)
3. Fetch each thread's comments
4. Synthesize a single research report: key takeaways, common advice, disagreements, and links to best comments

**Variations**:
- "unanswered questions about X" -> filter for posts with few/no answers (gap analysis)
- "should I use X" -> focus on experience reports, pros/cons, alternatives mentioned
- "problems with X" -> filter for complaint/issue threads

### Path 3: Subreddit Profile

**Trigger**: User mentions `r/subreddit` without a specific query

**Steps**:
1. Fetch `https://www.reddit.com/r/{sub}/about.json` for metadata
2. Fetch `https://www.reddit.com/r/{sub}/hot.json` for current activity
3. Present: description, subscriber count, active users, rules summary, current hot topics, community character

**Variations**:
- "compare r/flask and r/django" -> fetch both, side by side comparison
- "subreddits related to X" -> use subreddit search to discover communities

### Path 4: User Profile

**Trigger**: User mentions `u/username`

**Steps**:
1. Fetch `https://www.reddit.com/user/{name}/about.json` for profile
2. Fetch `https://www.reddit.com/user/{name}/submitted.json` for recent posts
3. Fetch `https://www.reddit.com/user/{name}/comments.json` for recent comments
4. Present: account overview, top subreddits by activity, posting patterns, expertise areas, recent highlights

### Path 5: Comparison

**Trigger**: Multiple topics with "vs", "compare", "versus", or "or" between them

**Steps**:
1. Search Reddit for each topic separately
2. Analyze sentiment and common talking points for each
3. Present side by side: community size, sentiment, common praise, common complaints, key differentiators

## Build Phases

### Phase 1: Foundation

- SKILL.md with intent routing instructions
- `reddit-fetch.sh` with curl helpers, User Agent, basic JSON fetching
- Topic research path (the highest value, most common use case)
- Thread analysis path (URL input)

### Phase 2: Complete Routing

- Subreddit profile path
- User profile path
- Comparison path
- Auto pagination in fetch layer

### Phase 3: Enhancements

- RSS transport for listing endpoints
- Topic aliases (`~/.config/reddit-skills/topics.yaml`)
- `--format json` output option
- Multireddit support (`r/python+golang+rust`)

## Success Criteria

- User can type a natural language query and get useful Reddit insight without leaving the terminal
- Intent routing correctly identifies the right path at least 90% of the time
- Research path produces synthesized reports that are genuinely useful (not just links)
- Thread analysis surfaces insights that are not obvious from just reading the top comment
- Stays within 10 QPM rate limit for all operations
- Works on macOS and Linux
- Zero configuration required for first use

## Out of Scope

- Reddit authentication / OAuth
- Write operations (posting, commenting, voting)
- Continuous monitoring or alerts
- Integration with external tools (Jira, Slack, Notion)
- Scheduled/cron execution
- Persistent state between invocations
