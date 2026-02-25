---
stepsCompleted: [1, 2, 3, 4]
status: 'complete'
completedAt: '2026-02-25'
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

R1: Epic 1 - Intent detection: route Reddit URLs to Thread Analysis
R2: Epic 1 - Intent detection: route u/username to User Profile
R3: Epic 1 - Intent detection: route r/subreddit to Subreddit Profile
R4: Epic 1 - Intent detection: route comparison language to Comparison
R5: Epic 1 - Intent detection: route r/subreddit + topic to Scoped Search
R6: Epic 1 - Intent detection: route default text to Topic Research
S1: Epic 2 - Search Reddit via /search.json
S2: Epic 2 - Scoped search restricted to subreddit
S3: Epic 2 - Select top 3 to 5 results by relevance
S4: Epic 2 - Fetch comment data for selected threads
S5: Epic 2 - Synthesize research report from all threads
S6: Epic 2 - Include takeaways, advice, disagreements, links
S7: Epic 2 - Synthesized narrative, not thread summaries
S8: Epic 2 - Variation: unanswered questions
S9: Epic 2 - Variation: experience reports and pros/cons
S10: Epic 2 - Variation: negative experiences and complaints
S11: Epic 2 - Variation: educational content
T1: Epic 3 - Extract post ID from Reddit URL
T2: Epic 3 - Fetch post and comment tree
T3: Epic 3 - Present post metadata
T4: Epic 3 - Summarize discussion points
T5: Epic 3 - Extract top comments with context
T6: Epic 3 - Identify agreement and disagreement
T7: Epic 3 - Handle zero comment threads
T8: Epic 3 - Variation: best/top comments
T9: Epic 3 - Variation: contrarian views
T10: Epic 3 - Variation: quotable extracts
T11: Epic 3 - Default: full summary
C1: Epic 4 - Fetch subreddit metadata
C2: Epic 4 - Fetch hot posts
C3: Epic 4 - Present subreddit info
C4: Epic 4 - Summarize rules
C5: Epic 4 - List hot topics
C6: Epic 4 - Characterize community
C7: Epic 4 - Handle private/nonexistent subreddits
C8: Epic 4 - Variation: subreddit comparison
C9: Epic 4 - Variation: related communities
C10: Epic 4 - Variation: rules focus
U1: Epic 5 - Fetch user profile
U2: Epic 5 - Fetch recent posts
U3: Epic 5 - Fetch recent comments
U4: Epic 5 - Present karma breakdown
U5: Epic 5 - Top subreddits by frequency
U6: Epic 5 - Summarize interests and expertise
U7: Epic 5 - Highlight notable contributions
U8: Epic 5 - Handle deleted/suspended accounts
V1: Epic 6 - Parse comparison topics
V2: Epic 6 - Search per topic
V3: Epic 6 - Determine volume, sentiment, praise, complaints
V4: Epic 6 - Side by side table
V5: Epic 6 - Key differentiators
V6: Epic 6 - Synthesis paragraph

## Epic List

### Epic 1: Project Foundation and Skill Skeleton
Users can install the reddit skill and have it detect intent from any input, routing to the correct processing path. Includes YAML frontmatter, skill overview, jq prerequisite check, intent detection with priority routing (R1 through R6), output formatting rules, error handling rules, rate limit awareness, and Makefile with install/validate/test targets.
**FRs covered:** R1, R2, R3, R4, R5, R6
**NFRs addressed:** N1-N6, P1-P5, X1-X4, Q1-Q5

### Epic 2: Topic Research
Users can research any topic on Reddit and receive a synthesized analysis report combining insights from multiple threads. Includes search, scoped search, result selection, comment fetching, narrative synthesis, and all variation detection (unanswered, experience reports, complaints, educational).
**FRs covered:** S1, S2, S3, S4, S5, S6, S7, S8, S9, S10, S11

### Epic 3: Thread Analysis
Users can paste any Reddit URL and receive a structured summary of the discussion including post metadata, main discussion points, top comments with context, agreement/disagreement areas, and variation modes (best comments, contrarian, quotable, default).
**FRs covered:** T1, T2, T3, T4, T5, T6, T7, T8, T9, T10, T11

### Epic 4: Subreddit Profile
Users can ask about any subreddit and receive a community profile with metadata, hot topics, rules summary, community characterization, plus variation modes for subreddit comparison, related community discovery, and rules focus.
**FRs covered:** C1, C2, C3, C4, C5, C6, C7, C8, C9, C10

### Epic 5: User Profile
Users can look up any Reddit user and receive an activity profile with karma breakdown, top subreddits, areas of expertise, notable contributions, and graceful handling of deleted or suspended accounts.
**FRs covered:** U1, U2, U3, U4, U5, U6, U7, U8

### Epic 6: Comparison
Users can compare 2 to 4 topics and receive a side by side analysis of Reddit discussion volume, sentiment, common praise, common complaints, key differentiators, and an overall synthesis.
**FRs covered:** V1, V2, V3, V4, V5, V6

## Epic 1: Project Foundation and Skill Skeleton

Users can install the reddit skill and have it detect intent from any input, routing to the correct processing path.

### Story 1.1: SKILL.md Frontmatter, Overview, and Makefile

As a developer,
I want to install the reddit skill into Claude Code,
So that the skill is registered and ready for use.

**Acceptance Criteria:**

**Given** the reddit-skills repository is cloned
**When** I run `make install`
**Then** SKILL.md is copied to `~/.claude/skills/reddit/SKILL.md`
**And** the SKILL.md contains valid YAML frontmatter with name: reddit, description, argument-hint, and allowed-tools (Bash, Read, WebFetch)
**And** the skill overview paragraph explains what the skill does

**Given** the Makefile exists
**When** I run `make validate`
**Then** it checks that SKILL.md exists and has valid frontmatter
**And** `make test` target exists for smoke testing

### Story 1.2: Prerequisites Check and Error Handling Rules

As a user,
I want the skill to verify jq is installed and handle all Reddit API errors clearly,
So that I get actionable feedback instead of cryptic failures.

**Acceptance Criteria:**

**Given** jq is not installed on the system
**When** the skill is invoked
**Then** it displays "This skill requires jq. Install with: brew install jq (macOS) or apt install jq (Linux)"
**And** no API calls are attempted

**Given** a curl request returns HTTP 429
**When** Claude processes the response
**Then** it displays "Error: Reddit rate limit reached." and "Action: Wait a minute and try again."

**Given** a curl request returns HTTP 403
**When** Claude processes the response
**Then** it displays "Error: This subreddit is private or quarantined." and "Action: Cannot be accessed via public API."

**Given** a curl request returns HTTP 404
**When** Claude processes the response
**Then** it displays "Error: Could not find that Reddit resource." and "Action: Check the URL, username, or subreddit name."

**Given** a curl request fails with a network error
**When** Claude processes the response
**Then** it displays "Error: Could not connect to Reddit." and "Action: Check your internet connection."

**And** all curl commands use `-s -A "reddit-skill:v1.0 (claude-code-skill by u/valllabh)"` with `https://www.reddit.com` and `.json` suffix

### Story 1.3: Intent Detection and Routing

As a user,
I want the skill to automatically detect what I am asking for from my natural language input,
So that I do not need to remember flags or subcommands.

**Acceptance Criteria:**

**Given** input contains a Reddit URL like `reddit.com/r/.../comments/...`
**When** the skill processes the input
**Then** it routes to Thread Analysis path (R1, highest priority)

**Given** input contains `u/username` pattern
**When** the skill processes the input
**Then** it routes to User Profile path (R2)

**Given** input contains `r/subreddit` without a topic query
**When** the skill processes the input
**Then** it routes to Subreddit Profile path (R3)

**Given** input contains comparison language ("vs", "versus", "compare", "or" between topics)
**When** the skill processes the input
**Then** it routes to Comparison path (R4)

**Given** input contains `r/subreddit` with a topic query
**When** the skill processes the input
**Then** it routes to Scoped Search within Topic Research path (R5)

**Given** input is any other text
**When** the skill processes the input
**Then** it routes to Topic Research path (R6, default)

**Given** multiple patterns match (e.g. "compare r/flask and r/django")
**When** the skill resolves priority
**Then** the highest priority pattern wins per the routing table

**And** each path section contains a placeholder message indicating the path is not yet implemented (for paths delivered in future epics)

### Story 1.4: Output Formatting and Rate Limit Awareness

As a user,
I want consistent, well structured output from every path,
So that results are easy to scan and act on.

**Acceptance Criteria:**

**Given** any path produces output
**When** Claude formats the response
**Then** it uses h2 (`##`) for the main header with `[Intent Type]: [Query or Subject]`
**And** includes a metadata line: `**Source:** [subreddit(s)] | **Period:** [time range] | **Results:** [count]`
**And** all Reddit links are full URLs starting with `https://www.reddit.com`
**And** scores are shown in parentheses: `(score: 142)`
**And** a Sources section lists all referenced Reddit URLs

**Given** the skill is approaching 10 API calls in one invocation
**When** the rate limit budget is nearing exhaustion
**Then** a note is included in the output footer

## Epic 2: Topic Research

Users can research any topic on Reddit and receive a synthesized analysis report combining insights from multiple threads.

### Story 2.1: Basic Topic Search and Synthesis

As a developer researcher,
I want to search Reddit for any topic and get a synthesized research report,
So that I get actionable insight without manually browsing threads.

**Acceptance Criteria:**

**Given** the user provides a general topic query (e.g. "problems with prisma")
**When** the skill routes to Topic Research (R6)
**Then** it searches via `curl ... "https://www.reddit.com/search.json?q={query}&sort=relevance&t=year&limit=10" | jq [filter]`
**And** selects top 3 to 5 results by score and relevance (S3)
**And** fetches comment data for each selected thread (S4), staying within 6 API call budget (P2)
**And** synthesizes a single research report combining insights from all threads (S5)
**And** the report includes key takeaways, common advice, points of disagreement, and links to source threads (S6)
**And** the report is a synthesized narrative, NOT a list of thread summaries (S7, Q2)
**And** output stays within approximately 3000 word soft limit

**Given** the user provides a scoped query like "r/python best testing framework"
**When** the skill routes to Scoped Search (R5)
**Then** it searches via `/r/{sub}/search.json?q={query}&restrict_sr=on&limit=10` (S1, S2)

**Given** the search returns zero results
**When** Claude processes the response
**Then** it displays "No Reddit discussions found for that query. Try different keywords."

### Story 2.2: Topic Research Variation Detection

As a developer researcher,
I want the skill to adjust its analysis based on what I am actually looking for,
So that I get focused insight matching my intent.

**Acceptance Criteria:**

**Given** the query contains "unanswered", "no answers", or "gaps"
**When** the skill processes results
**Then** it filters for posts with low comment counts and surfaces unresolved questions (S8)

**Given** the query contains "should I use", "is X good", or "worth it"
**When** the skill processes results
**Then** it focuses on experience reports, pros/cons, and alternatives mentioned (S9)

**Given** the query contains "problems with", "issues with", or "complaints"
**When** the skill processes results
**Then** it filters for negative experience threads and common pain points (S10)

**Given** the query contains "how to", "tutorial", or "learn"
**When** the skill processes results
**Then** it focuses on educational content, step by step advice, and resource recommendations (S11)

**Given** the query contains time cues like "recent" or "this week"
**When** constructing the search URL
**Then** it maps to `t=week`. "This month" maps to `t=month`. "All time" maps to `t=all`. Default remains `t=year`.

## Epic 3: Thread Analysis

Users can paste any Reddit URL and receive a structured summary of the discussion.

### Story 3.1: Thread Fetch and Summary

As a developer,
I want to paste a Reddit URL and get a structured summary of the discussion,
So that I can understand the conversation without reading every comment.

**Acceptance Criteria:**

**Given** input contains a Reddit URL (www.reddit.com, old.reddit.com, or short link format)
**When** the skill routes to Thread Analysis (R1)
**Then** it extracts the post ID from the URL (T1)
**And** fetches post content and comment tree via `/comments/{id}.json` (T2)
**And** presents post title, author, score, subreddit, and age (T3)
**And** summarizes the main discussion points (T4)
**And** extracts and presents top comments with score and author context (T5)
**And** identifies areas of agreement and disagreement (T6)
**And** comment depth is 2 levels (top level + one reply level)
**And** output stays within approximately 2000 word soft limit
**And** completes within 30 seconds (P1)

**Given** the thread has 0 comments
**When** Claude processes the response
**Then** it presents the post content and notes that no discussion has occurred yet (T7)

### Story 3.2: Thread Analysis Variation Detection

As a content creator,
I want different analysis modes for thread content,
So that I can extract exactly what I need from a discussion.

**Acceptance Criteria:**

**Given** the query includes "best comments", "top comments", or "highlights" alongside a URL
**When** the skill processes the thread
**Then** output focuses on extracting the highest value individual comments (T8)

**Given** the query includes "contrarian", "dissenting", "minority view", or "unpopular opinion"
**When** the skill processes the thread
**Then** it surfaces well argued comments that disagree with the majority (T9)

**Given** the query includes "quotes", "quotable", or "extract"
**When** the skill processes the thread
**Then** it pulls standalone paragraphs suitable for quoting with attribution (T10)

**Given** only a URL with no modifier text
**When** the skill processes the thread
**Then** it produces the default full summary with discussion points and top comments (T11)

## Epic 4: Subreddit Profile

Users can ask about any subreddit and receive a community profile with metadata, hot topics, and community characterization.

### Story 4.1: Subreddit Profile and Community Characterization

As a curious developer,
I want to ask about any subreddit and get a community profile,
So that I can quickly understand what a community is about before diving in.

**Acceptance Criteria:**

**Given** input contains `r/subreddit` without a topic query
**When** the skill routes to Subreddit Profile (R3)
**Then** it fetches metadata via `/r/{sub}/about.json` (C1)
**And** fetches hot posts via `/r/{sub}/hot.json?limit=10` (C2)
**And** stays within 2 API call budget (P3)
**And** presents display name, description, subscriber count, active user count, creation date (C3)
**And** summarizes subreddit rules (C4)
**And** lists current hot topics with scores (C5)
**And** characterizes the community: primary focus, tone, activity level (C6)
**And** output stays within approximately 1000 word soft limit

**Given** the subreddit is private, quarantined, or does not exist
**When** the API returns 403 or 404
**Then** it displays the appropriate error message (C7)

### Story 4.2: Subreddit Variation Detection

As a curious developer,
I want to compare subreddits, find related communities, or focus on rules,
So that I can navigate the Reddit ecosystem efficiently.

**Acceptance Criteria:**

**Given** input contains two `r/subreddit` mentions with "compare", "vs", or "difference"
**When** the skill processes the input
**Then** it fetches both subreddits and presents a side by side comparison (C8)

**Given** input contains "related to", "similar to", or "like r/X"
**When** the skill processes the input
**Then** it uses `/subreddits/search.json?q={query}&limit=5` to discover related communities (C9)

**Given** input contains "rules" or "posting guidelines" with a subreddit
**When** the skill processes the input
**Then** output focuses on subreddit rules and posting requirements (C10)

## Epic 5: User Profile

Users can look up any Reddit user and receive an activity profile with karma breakdown, top subreddits, and areas of expertise.

### Story 5.1: User Profile and Activity Analysis

As a curious developer,
I want to look up a Reddit user and understand their activity,
So that I can gauge their expertise and credibility.

**Acceptance Criteria:**

**Given** input contains `u/username`
**When** the skill routes to User Profile (R2)
**Then** it fetches profile via `/user/{name}/about.json` (U1)
**And** fetches recent posts via `/user/{name}/submitted.json?limit=25` (U2)
**And** fetches recent comments via `/user/{name}/comments.json?limit=25` (U3)
**And** stays within 3 API call budget (P4)
**And** presents account age, total karma, post karma vs comment karma ratio (U4)
**And** identifies top subreddits by posting frequency (U5)
**And** summarizes areas of interest and expertise based on activity (U6)
**And** highlights recent notable posts or comments with high scores (U7)
**And** output stays within approximately 1000 word soft limit

**Given** the user account is deleted, suspended, or does not exist
**When** the API returns an error
**Then** it displays an appropriate error message (U8)

## Epic 6: Comparison

Users can compare 2 to 4 topics and receive a side by side analysis of Reddit discussion volume, sentiment, and community opinion.

### Story 6.1: Multi Topic Comparison

As a tech lead,
I want to compare 2 to 4 topics based on Reddit discussions,
So that I can make informed technology decisions backed by community sentiment.

**Acceptance Criteria:**

**Given** input contains comparison language ("vs", "versus", "compare", "or" between topics)
**When** the skill routes to Comparison (R4)
**Then** it parses 2 to 4 comparison topics from the query (V1)
**And** searches Reddit for each topic independently (V2)
**And** stays within N+1 API call budget where N is the number of topics (P5)
**And** for each topic determines discussion volume, overall sentiment, common praise, common complaints (V3)
**And** presents a side by side comparison table (V4)
**And** highlights key differentiators and areas where one topic clearly leads (V5)
**And** includes a brief synthesis paragraph with the overall landscape (V6)
