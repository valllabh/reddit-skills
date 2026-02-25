---
stepsCompleted: [1, 2, 3, 4]
inputDocuments: []
session_topic: 'Reddit Claude Code skills: what to build, how they work together, creative use cases, architecture, and unexplored possibilities'
session_goals: 'Comprehensive exploration of the entire solution space, discover non obvious skill ideas, find powerful skill combinations, and identify the highest value capabilities'
selected_approach: 'ai-recommended'
techniques_used: ['SCAMPER Method', 'Cross Pollination', 'Morphological Analysis']
ideas_generated: 74
session_active: false
workflow_completed: true
---

# Brainstorming Session Results

**Facilitator:** VJ
**Date:** 2026-02-25

## Session Overview

**Topic:** Reddit Claude Code skills: what to build, how they work together, creative use cases, architecture, and unexplored possibilities
**Goals:** Comprehensive exploration of the entire solution space, discover non obvious skill ideas, find powerful skill combinations, and identify the highest value capabilities

### Context Guidance

We have researched the Reddit public JSON API (no auth, 10 QPM). Initially identified 8 separate skills. Skills follow the SKILL.md convention with YAML frontmatter. Shared utilities in shared/ directory. Makefile based workflow.

### Session Setup

VJ wanted to explore all dimensions: skill set, architecture/design, use cases, and creative possibilities. Broad and deep exploration across the entire solution space. AI recommended technique approach selected.

## Technique Selection

**Approach:** AI Recommended Techniques
**Analysis Context:** Reddit Claude Code skills with focus on comprehensive solution space exploration

**Recommended Techniques:**

- **SCAMPER Method:** Systematically mutate the 8 existing skill concepts through Substitute, Combine, Adapt, Modify, Put to other uses, Eliminate, Reverse
- **Cross Pollination:** Bring in ideas from completely different domains (journalism, finance, security, gaming, ecology, medicine) to discover novel skill concepts
- **Morphological Analysis:** Map the parameter space (inputs, outputs, processing modes, time behavior, scope, persistence) to find architectural patterns and missing combinations

**AI Rationale:** Starting with structured mutation of known ideas, then exploding into foreign domains, then systematically mapping the solution space ensures both depth on existing concepts and genuine novelty from unexpected directions.

## Technique Execution Results

### SCAMPER Method (43 ideas)

**S = Substitute:**
- #1: RSS as alternative transport (lighter, no rate limits for listings)
- #2: Multireddit support (`r/python+golang+rust`) as first class input
- #3: Local snapshot cache for heavy offline analysis
- #4: Transport agnostic layer (RSS for listings, JSON for detail, auto selected)
- #5: Topic aliases in `~/.config/reddit-skills/topics.yaml` (user defined vocabulary)
- #6: Natural language input instead of requiring URLs or exact subreddit names

**C = Combine:**
- #7: Search + Sentiment = mood scored search results
- #8: Thread + User = discussion map with commenter credibility context
- #9: Trending + Monitor = velocity based smart alerts
- #10: Digest + Sentiment = mood report per subreddit
- #11: Subreddit + Subreddit = community comparison
- #12: Search + Thread + Synthesis = deep research (the killer composite skill)

**A = Adapt:**
- #13: Hacker News "Who's Hiring" pattern for Reddit hiring threads
- #14: Google Alerts model (persistent watch configs)
- #15: Stack Overflow "Related Questions" pattern for thread discovery
- #16: Wikipedia "Talk Page" concept for cross subreddit controversy mapping
- #17: RSS reader read/unread state tracking
- #18: Git diff applied to subreddit state over time

**M = Modify:**
- #19: Pluggable output formats (markdown, json, csv, html)
- #20: Multi query comparative mode (`"vue" "react" "svelte"`)
- #21: Timeline view instead of point in time snapshots
- #22: Recursive thread depth (follow linked threads)
- #23: Audience adapted output (executive brief vs technical detail)
- #24: Scheduled/cron execution for passive skills

**P = Put to Other Uses:**
- #25: Library/package evaluator using real developer experience
- #26: Product launch reaction monitor
- #27: Interview prep via user activity profiling
- #28: Quote extraction for content creation
- #29: Writing prompt / content gap detection from trending
- #30: Competitive intelligence from product mentions
- #31: Self updating learning curriculum from educational subreddits

**E = Eliminate:**
- #32: Single unified `reddit` skill with natural language routing (THE key architectural decision)
- #33: Eliminate mandatory subreddit input (auto discover relevant communities)
- #34: Eliminate summarization, show raw high signal comments
- #35: Eliminate config files (zero setup, learn from usage)
- #36: Eliminate terminal constraint (output to clipboard, integrations)
- #37: Eliminate pagination (auto fetch behind the scenes)

**R = Reverse:**
- #38: Reddit finds you (profile based recommendations)
- #39: Gap analysis (what is NOT being talked about)
- #40: Trend prediction (velocity based, what WILL trend)
- #41: Self analysis (analyze your own Reddit footprint)
- #42: Consensus finding (what everyone agrees on despite disagreements)
- #43: Comment trace (search comments to find the source thread)

### Cross Pollination (25 ideas)

**Journalism:** #44 wire service feed model, #45 source verification/credibility scoring, #46 editorial meeting briefing format

**Finance:** #47 ticker watch (mention volume as stock price), #48 portfolio dashboard view, #49 insider signal / unusual activity detection

**Epidemiology:** #50 idea spread / contagion mapping across subreddits, #51 symptom surveillance for crowd sourced outage detection

**Archaeology:** #52 cultural artifact collection (defining posts of an era), #53 language evolution tracking (rising/falling terminology)

**Gaming:** #54 achievement/quest system for research, #55 fog of war topic map (explored vs unexplored areas)

**Intelligence:** #56 network analysis (bridge users across communities), #57 dead drop / silent accumulation, #58 astroturf / inauthentic promotion detection

**Music:** #59 remix / mashup (intersection narrative from multiple subreddits), #60 sampling (extract the single best paragraph from each thread)

**Ecology:** #61 ecosystem health index for communities, #62 developer migration pattern tracking, #63 invasive topic detection

**Medicine:** #64 differential diagnosis for tech problems, #65 second opinion / contrarian finder

**Cartography:** #66 terrain mapping (full topic landscape), #67 expedition log (cumulative research journal)

**Hospitality:** #68 tasting menu (curated sampler of a community's variety)

### Morphological Analysis (6 combinations + architecture)

**Dimension Grid:**
- Inputs: keyword, subreddit, multireddit, URL, username, natural language, auto/profile, comparison set
- Processing: fetch, summarize, analyze patterns, compare, filter/extract, track over time, map/discover, predict
- Outputs: terminal markdown, JSON, clipboard, file, notification, integration, CSV, HTML
- Time: one shot, stateful, scheduled, continuous, snapshot, timeline, on demand accumulation
- Scope: single thread, single subreddit, multi subreddit, topic cluster, all Reddit, single user, cross user
- Persistence: stateless, seen/unseen, cache, watch config, journal, aliases, profile

**Novel Combinations:**
- #69 `reddit-explore`: No input, profile based, discovers new subreddits
- #70 `reddit-benchmark`: Multi tech comparison with CSV output over time
- #71 `reddit-answer`: Natural language question to synthesized answer
- #72 `reddit-pulse`: Subreddit health monitor with change alerts
- #73 `reddit-dossier`: Silent collection with on demand comprehensive report
- #74 `reddit-profile-track`: User interest evolution over time

**Architecture Discovery:** Three layer model emerged (transport/data, skills/processing, output/delivery). Key insight: most ideas are combinations of 5 to 6 atomic operations with different configurations.

## Key Architectural Decision

**Session converged from 8 separate skills to 1 unified `reddit` skill with smart routing.**

Rationale: Claude Code skills are one shot executions. No continuous monitoring, no alerts, no cron, no integrations with external tools. The skill should focus on what it is good at: fetch Reddit data, process with Claude's intelligence, present insight in terminal. One entry point with intent detection is cleaner than making users pick between 8+ commands.

**Routing Model:**

| Intent Detected | Action |
|---|---|
| URL provided | Fetch and analyze that specific thread |
| `r/subreddit` mentioned without query | Subreddit profile and health |
| `u/username` mentioned | User activity analysis |
| Comparison keywords (vs, compare) | Multi topic search and compare |
| Topic or question | Search, fetch top threads, synthesize report |

## Idea Organization and Prioritization

### Thematic Organization

**Theme 1: Core Routing Intents**
- Thread analysis (#8, #22, #34, #60)
- Topic research / synthesis (#12, #25, #64)
- Subreddit profiling (#11, #61, #63)
- User profiling (#27, #41)
- Comparison (#20, #42, #62)

**Theme 2: Infrastructure (shared utilities)**
- RSS vs JSON transport (#1, #4)
- Multireddit and topic aliases (#2, #5)
- Auto pagination (#37)
- Natural language intent detection (#6, #33)
- Pluggable output format (#19)

**Theme 3: Analytical Lenses (processing modes)**
- Sentiment analysis (#7, #10)
- Gap detection (#39)
- Trend/velocity detection (#40, #47)
- Consensus finding (#42)
- Credibility scoring (#45, #56)

**Theme 4: Advanced Features (post v1)**
- Fog of war / topic map (#55, #66)
- Community diff (#18)
- Migration tracking (#62)
- Language evolution (#53)
- Astroturf detection (#58)

### Prioritization Results

**Top Priority (build first):**
1. Single `reddit` skill with intent routing
2. Topic research / synthesis path (highest value differentiator)
3. Thread analysis path (URL in, insight out)

**Quick Wins (after core exists):**
- Subreddit profiling
- User profiling
- Comparison mode

**Later Enhancements:**
- Topic aliases config
- Sentiment as optional lens
- Gap detection mode
- Output format flag

### Action Plan

**Architecture:**
```
reddit (SKILL.md - single entry point)
  -> Intent detection (URL? username? subreddit? comparison? topic query?)
  -> Fetch layer (shared curl helpers, RSS/JSON, auto pagination)
  -> Processing (Claude analyzes/summarizes/compares inline)
  -> Output (terminal markdown, optional --format json)
```

**Next Steps:**
1. Design the `reddit` SKILL.md with routing logic and all intent paths
2. Build shared utility for Reddit JSON/RSS fetching (curl wrapper with rate limit awareness and user agent)
3. Implement core paths: research, thread, subreddit, user, compare
4. Test with real queries across all routing categories

## Session Summary and Insights

**Key Achievements:**
- Generated 74 ideas across 3 techniques (SCAMPER, Cross Pollination, Morphological Analysis)
- Converged from 8 separate skills to 1 unified skill with smart routing
- Discovered three layer architecture (transport, processing, output)
- Identified that most ideas are combinations of atomic operations, not separate tools
- Cross domain pollination revealed practical features (credibility scoring from journalism, migration tracking from ecology, differential diagnosis from medicine)

**Breakthrough Moments:**
- SCAMPER Eliminate (#32): Realizing one skill with routing beats many separate skills
- Cross Pollination Finance (#47): Treating topic mentions like stock tickers with volume/velocity
- Morphological grid: Exposing that 74 ideas collapse into ~6 atomic operations with different configurations
- Constraints grounding: Claude Code skills are one shot, no monitoring/alerts/integrations, which focused the design

**Session Reflections:**
The brainstorming started broad (8 skills, full feature set) and through systematic exploration arrived at a much simpler, more powerful design (1 skill, smart routing, focused on fetch + analyze + present). The constraints of the Claude Code skill platform turned out to be a feature, forcing simplicity. The richness lives in the analytical lenses Claude can apply, not in the number of separate commands.
