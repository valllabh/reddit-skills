---
stepsCompleted: [1]
inputDocuments: ['_bmad-output/prd.md', '_bmad-output/planning-artifacts/architecture.md']
---

# reddit-skills - Epic Breakdown

## Overview

This document provides the complete epic and story breakdown for reddit-skills, decomposing the requirements from the PRD and Architecture requirements into implementable stories.

## Requirements Inventory

### Functional Requirements

R1: Route to Thread Analysis when input contains a Reddit URL (`reddit.com/r/.../comments/...`) - Highest priority
R2: Route to User Profile when input contains `u/username` pattern - High priority
R3: Route to Subreddit Profile when input contains `r/subreddit` without a topic query - High priority
R4: Route to Comparison when input contains comparison language ("vs", "versus", "compare", "or" between topics) - Medium priority
R5: Route to Scoped Search when input contains `r/subreddit` with a topic query - Medium priority
R6: Route to Topic Research for any other text input - Default priority

T1: Extract post ID from any valid Reddit URL format (old.reddit.com, www.reddit.com, short links)
T2: Fetch post content and comment tree via `.json` endpoint
T3: Present post title, author, score, subreddit, and age
T4: Summarize the main discussion points
T5: Extract and present top comments with score and author context
T6: Identify areas of agreement and disagreement in the discussion
T7: Handle threads with 0 comments gracefully
T8: Variation: "best comments", "top comments", "highlights" focus on highest value individual comments
T9: Variation: "contrarian", "dissenting", "minority view" surface well argued disagreements
T10: Variation: "quotes", "quotable", "extract" pull standalone paragraphs for quoting
T11: Default variation (just a URL): full summary with discussion points and top comments

S1: Search Reddit via `/search.json` with the user's query
S2: For scoped search (R5), restrict to the specified subreddit
S3: Select top 3 to 5 most relevant results by score and relevance
S4: Fetch comment data for each selected thread
S5: Synthesize a single research report combining insights from all threads
S6: Report must include: key takeaways, common advice, points of disagreement, and links to source threads
S7: Report must NOT be a list of thread summaries. It must be a synthesized narrative
S8: Variation: "unanswered", "no answers", "gaps" filter for posts with low comment counts
S9: Variation: "should I use", "is X good", "worth it" focus on experience reports and pros/cons
S10: Variation: "problems with", "issues with", "complaints" filter for negative experiences
S11: Variation: "how to", "tutorial", "learn" focus on educational content

C1: Fetch subreddit metadata via `/r/{sub}/about.json`
C2: Fetch current hot posts via `/r/{sub}/hot.json` (limit 10)
C3: Present: display name, description, subscriber count, active user count, creation date
C4: Summarize subreddit rules
C5: List current hot topics with scores
C6: Characterize the community: primary focus, tone, activity level
C7: Handle private or nonexistent subreddits with a clear error message
C8: Variation: Two `r/subreddit` mentions with "compare", "vs", "difference" fetch both, side by side
C9: Variation: "related to", "similar to", "like r/X" discover related communities
C10: Variation: "rules", "posting guidelines" focus on subreddit rules

U1: Fetch user profile via `/user/{name}/about.json`
U2: Fetch recent posts via `/user/{name}/submitted.json` (limit 25)
U3: Fetch recent comments via `/user/{name}/comments.json` (limit 25)
U4: Present: account age, total karma, post karma vs comment karma ratio
U5: Identify top subreddits by posting frequency
U6: Summarize areas of interest and expertise based on activity
U7: Highlight recent notable posts or comments (high score)
U8: Handle deleted, suspended, or nonexistent accounts gracefully

V1: Parse 2 to 4 comparison topics from the query
V2: Search Reddit for each topic independently
V3: For each topic: determine discussion volume, overall sentiment, common praise, common complaints
V4: Present side by side comparison table
V5: Highlight key differentiators and areas where one topic clearly leads
V6: Include a brief synthesis paragraph with the overall landscape

### NonFunctional Requirements

N1: All requests must include a descriptive User Agent header: `reddit-skill:v1.0 (claude-code-skill)`
N2: Must not exceed 10 requests per minute (unauthenticated rate limit)
N3: Must use `https://www.reddit.com` with `.json` suffix, not the OAuth endpoint
N4: Must handle HTTP 429 (rate limited) responses gracefully with a user facing message
N5: Must handle HTTP 403 (forbidden/private) responses gracefully
N6: Must handle HTTP 404 (not found) responses gracefully
P1: Thread analysis (single URL) must complete in under 30 seconds
P2: Topic research (search + fetch top threads) must use no more than 6 API calls
P3: Subreddit profile must use no more than 2 API calls
P4: User profile must use no more than 3 API calls
P5: Comparison of N topics must use no more than N+1 API calls
X1: Must work on macOS (primary development platform)
X2: Must work on Linux
X3: Must require only `curl` and `jq` as external dependencies
X4: Zero configuration required for first use
Q1: All output must be valid markdown that renders well in terminal
Q2: Research reports must be synthesized narratives, not lists of thread summaries
Q3: All Reddit links in output must be full URLs, not relative paths
Q4: Scores and metadata must be included to help users gauge credibility
Q5: Output must clearly indicate which subreddit and time period data came from

### Additional Requirements

- Architecture specifies single file design: all logic in SKILL.md, no shell helper scripts for v1
- jq is a required dependency with install check on first invocation
- Comment depth: 2 levels deep by default
- Time range detection from query cues: "recent" maps to t=week, "this month" to t=month, "all time" to t=all, default t=year
- Soft output word limits: research 3000 words, thread analysis 2000 words, subreddit/user 1000 words
- curl command pattern must use `-s -A "reddit-skill:v1.0 (claude-code-skill by u/valllabh)"` on every request
- jq filters must extract only signal fields (title, author, score, num_comments, permalink, selftext/body, created_utc, subreddit) and never awards, flair, or media metadata
- All paths must follow consistent output format: h2 header, Source/Period/Results metadata line, main content, source links
- Error messages must follow Error/Action format and never show raw curl output or JSON errors
- Makefile with install, validate, and test targets
- Install copies only SKILL.md to ~/.claude/skills/reddit/

### FR Coverage Map

{{requirements_coverage_map}}

## Epic List

{{epics_list}}
