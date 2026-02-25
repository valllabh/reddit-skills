---
stepsCompleted: [1, 2, 3, 4, 5, 6, 7, 8]
lastStep: 8
status: 'complete'
completedAt: '2026-02-25'
inputDocuments: ['_bmad-output/prd.md', '_bmad-output/project-brief.md', '_bmad-output/brainstorming/brainstorming-session-2026-02-25.md']
workflowType: 'architecture'
project_name: 'reddit-skills'
user_name: 'VJ'
date: '2026-02-25'
---

# Architecture Decision Document

_This document builds collaboratively through step-by-step discovery. Sections are appended as we work through each architectural decision together._

## Project Context Analysis

### Requirements Overview

**Functional Requirements:**

30 requirements across 5 routing paths plus intent detection. The intent router (R1 through R6) is the skill's core logic, implemented entirely as SKILL.md prompt instructions. Each path has 4 to 8 requirements covering fetch, processing, and presentation. Variation detection within paths (T8 through T11, S8 through S11, C8 through C10) adds contextual behavior based on query phrasing.

**Non Functional Requirements:**

- API compliance (N1 through N6): User Agent header, 10 QPM rate limit, error handling for 429/403/404
- Performance budgets (P1 through P5): Thread analysis under 30s, research path max 6 API calls, user profile max 3 calls
- Platform (X1 through X4): macOS + Linux, curl + jq dependencies, zero config
- Output quality (Q1 through Q5): Valid markdown, synthesized narratives, full URLs, metadata included

**Scale and Complexity:**

- Primary domain: CLI prompt engineering + shell scripting
- Complexity level: Low
- Estimated architectural components: 2 (SKILL.md, reddit-fetch.sh)

### Technical Constraints and Dependencies

- Reddit public JSON API with `.json` URL suffix (no OAuth)
- 10 requests per minute rate limit (unauthenticated)
- Reddit blocks requests without descriptive User Agent header
- Pagination limited to 100 items per request, max ~250 via chaining
- `curl` required (available on macOS and Linux by default)
- `jq` required for JSON parsing (must be installed separately)
- Claude Code skill runtime: one shot, no background processes, terminal output only

### Cross Cutting Concerns

- **Rate limit management**: Every path makes API calls. Research path is the most expensive (up to 6). All paths must track calls and warn if approaching limit.
- **Error handling**: All paths hit the same Reddit endpoints. Error responses (429, 403, 404, network failure) must be handled uniformly in the fetch layer.
- **Output formatting**: All paths produce terminal markdown. Consistent structure (headers, tables, links) across all paths.
- **URL parsing**: Multiple paths need to parse Reddit URLs, extract subreddit names, post IDs, or usernames from various URL formats.

### Open Questions Resolution (from PRD Section 11)

1. **jq dependency**: Required. curl returns raw JSON, and parsing it in pure bash is impractical. The fetch layer should check for jq on first invocation and provide install instructions if missing.
2. **Comment depth**: 2 levels deep by default. Top level comments plus one reply level captures the key discussion without overwhelming output. Thread analysis variation "deep" can go 3 levels.
3. **Search time range**: Default `t=year`. Detect time cues from query: "recent" or "this week" maps to `t=week`, "this month" to `t=month`, "all time" to `t=all`. No explicit flag needed.
4. **Output length**: Cap research reports at approximately 3000 words. Thread analysis at 2000 words. Individual paths (subreddit, user) at 1000 words. These are soft limits guiding Claude's summarization, not hard truncation.

## Starter Template Evaluation

### Primary Technology Domain

CLI skill for Claude Code. No application framework, no build system, no database. The project is prompt engineering (SKILL.md) backed by shell utilities (bash).

### Starter Options Considered

| Option | Verdict |
|---|---|
| No starter / write from scratch | **Selected**. The project is 2 files. A starter would add unnecessary complexity. |
| Existing SKILL.md from VJ's skill collection as template | Useful as reference for YAML frontmatter convention, but not a copy/paste starter. Each skill has unique routing logic. |

### Selected Approach: Write from Scratch

**Rationale:** The project consists of a SKILL.md prompt file and a bash helper script. There is no boilerplate to scaffold. The SKILL.md convention is already established in VJ's skill ecosystem and will be followed directly.

**Technology Decisions:**

**Language and Runtime:**
- SKILL.md: Markdown with YAML frontmatter (interpreted by Claude Code runtime)
- Utilities: Bash (POSIX compatible, available on macOS and Linux by default)
- JSON parsing: `jq` (external dependency, must be installed)

**Build Tooling:**
- Makefile with targets: `install`, `install-all`, `validate`, `test`, `list`
- `make install` copies skill to `~/.claude/skills/reddit/`
- `make validate` checks SKILL.md frontmatter structure
- No compilation step. No transpilation. No bundling.

**Testing Approach:**
- Manual testing against real Reddit endpoints
- Test script (`make test`) runs sample queries and verifies non-empty JSON responses
- No unit test framework needed for 2 files

**Code Organization:**
```
reddit-skills/
  CLAUDE.md
  Makefile
  skills/
    reddit/
      SKILL.md
      lib/
        reddit-fetch.sh
```

**Development Workflow:**
- Edit SKILL.md
- `make install` to deploy to `~/.claude/skills/reddit/`
- Test by invoking `reddit "query"` in Claude Code
- Iterate

## Core Architectural Decisions

### Decision Priority Analysis

**Critical Decisions (Block Implementation):**
1. SKILL.md prompt architecture: Monolithic single file
2. Fetch strategy: Inline curl in SKILL.md instructions
3. JSON processing: jq extraction + Claude analysis
4. Error handling: In SKILL.md instructions
5. Output templates: Embedded in SKILL.md

**Deferred Decisions (Post v1):**
- Shell helper script (only if inline curl becomes unwieldy)
- Separate template files (only if SKILL.md exceeds manageable length)
- RSS transport layer (Phase 3 enhancement)

### Architecture: Single File Design

All logic lives in one `SKILL.md` file. No shell scripts, no helper files, no templates directory for v1.

**Rationale:** Claude Code loads a single SKILL.md per skill. The project has 8 distinct API calls total. The overhead of a multi-file architecture is not justified at this scale. If SKILL.md grows beyond ~600 lines, revisit this decision.

**Revised file structure:**
```
reddit-skills/
  CLAUDE.md
  Makefile
  skills/
    reddit/
      SKILL.md
```

### Fetch Strategy: Inline curl

SKILL.md instructs Claude to run curl commands directly via the Bash tool. Each routing path specifies the exact curl command with:
- User Agent header: `reddit-skill:v1.0 (claude-code-skill by u/valllabh)`
- `.json` suffix on all Reddit URLs
- Relevant query parameters per endpoint

No shell wrapper function. No abstraction layer. Direct curl calls.

**Rationale:** 8 endpoint calls total across all paths. The User Agent header is one line. Wrapping this in a script adds indirection without testability benefit.

### JSON Processing: jq Extraction then Claude Analysis

Each path specifies a jq filter that extracts only the relevant fields from Reddit's verbose JSON. Claude receives clean, structured text and applies analytical intelligence.

**Pattern:**
```
curl [reddit endpoint] | jq '[jq filter for this path]'
```

**Per path jq responsibilities:**
- **Search**: Extract title, subreddit, score, num_comments, permalink, selftext preview from each result
- **Thread**: Extract post body, then for each comment: author, score, body, depth, replies
- **Subreddit**: Extract display_name, subscribers, active_accounts, description, rules
- **User**: Extract name, karma, created, then from posts/comments: subreddit, score, body preview
- **Comparison**: Same as search, run per topic

**Rationale:** Reddit's JSON includes rendering metadata, awards, flair objects, and deeply nested structures that waste tokens. jq trims to signal. Claude analyzes clean data instead of parsing API noise.

### Error Handling: In SKILL.md Instructions

SKILL.md instructs Claude to check curl output for error conditions:
- HTTP 429: "Reddit rate limit reached. Wait a minute and try again."
- HTTP 403: "This subreddit is private or quarantined."
- HTTP 404: "Could not find that Reddit resource. Check the URL, username, or subreddit name."
- Empty results: "No Reddit discussions found for that query. Try different keywords."
- curl failure: "Could not connect to Reddit. Check your internet connection."
- jq not found: "This skill requires jq. Install with: brew install jq (macOS) or apt install jq (Linux)."

**Rationale:** Claude can inspect command output and respond naturally. A shell wrapper would produce the same messages but add an extra file to maintain.

### Output Templates: Embedded in SKILL.md

Each routing path section in SKILL.md includes the exact output structure Claude should follow.

**Consistent elements across all paths:**
- Header with path type and query
- Source metadata (subreddit, time range, post count)
- Main content (varies by path)
- Links to source material (full Reddit URLs)
- Footer with rate limit note if approaching 10 QPM

**Rationale:** One file means the output format is always visible alongside the routing logic and fetch instructions. No file loading needed.

### Decision Impact Analysis

**Implementation Sequence:**
1. Write SKILL.md with intent routing section
2. Add jq dependency check
3. Implement Topic Research path (highest value)
4. Implement Thread Analysis path
5. Implement Subreddit Profile path
6. Implement User Profile path
7. Implement Comparison path
8. Write Makefile
9. Test all paths against live Reddit

**Cross Component Dependencies:**
All decisions point to the same file. No cross component dependencies. The SKILL.md is self contained. The only external dependency is jq being installed on the system.

## Implementation Patterns and Consistency Rules

### Pattern Categories Defined

**Critical Conflict Points Identified:** 5 areas where different AI sessions could make inconsistent choices when editing SKILL.md

### SKILL.md Internal Structure Pattern

The SKILL.md must follow this exact section order:

```markdown
1. YAML Frontmatter (name, description, argument-hint, allowed-tools)
2. Skill Overview (one paragraph explaining what the skill does)
3. Prerequisites Check (jq dependency verification)
4. Intent Detection Rules (routing table with priority)
5. Path: Topic Research
6. Path: Thread Analysis
7. Path: Subreddit Profile
8. Path: User Profile
9. Path: Comparison
10. Output Formatting Rules (shared across all paths)
11. Error Handling Rules (shared across all paths)
```

**Rule:** New paths are always added before "Output Formatting Rules." Never reorder existing paths.

### curl Command Pattern

Every curl command in the SKILL.md must follow this exact pattern:

```bash
curl -s -A "reddit-skill:v1.0 (claude-code-skill by u/valllabh)" \
  "https://www.reddit.com/{endpoint}.json?{params}"
```

**Rules:**
- Always use `-s` (silent mode, no progress bar)
- Always include `-A` with the exact User Agent string above
- Always use `https://www.reddit.com` (never `oauth.reddit.com` or `old.reddit.com`)
- Always append `.json` to the path
- Always quote the URL
- Never add `-H` headers beyond User Agent

### jq Filter Pattern

Every jq filter must follow this pattern:

```bash
curl ... | jq '[filter]'
```

**Rules:**
- jq filters extract only: title, author, score, num_comments, permalink, selftext/body, created_utc, subreddit
- Never extract: awards, flair, media, thumbnail, gildings, report data
- Comment depth: access `.data.children[]` for top level, `.data.children[].data.replies.data.children[]` for replies
- Always handle null replies gracefully with `// empty` or `select(. != null)`
- Dates: convert `created_utc` to human readable with jq's `todate`

### Output Format Pattern

Every path must produce output following this structure:

```markdown
## [Intent Type]: [Query or Subject]

**Source:** [subreddit(s)] | **Period:** [time range] | **Results:** [count]

---

[Main content specific to the path]

---

**Sources:**
- [Full Reddit URL 1]
- [Full Reddit URL 2]
```

**Rules:**
- Always use h2 (`##`) for the main header, never h1
- Always include the Source/Period/Results metadata line
- All Reddit links must be full URLs starting with `https://www.reddit.com`
- Never use relative paths or short links
- Scores always shown in parentheses after relevant items: `(score: 142)`

### Error Message Pattern

All error messages must follow this format:

```
**Error:** [one sentence description]
**Action:** [one sentence telling user what to do]
```

**Rules:**
- Never show raw curl output or HTTP headers to the user
- Never show raw JSON error responses
- Always suggest a concrete next action
- jq missing error must include install commands for both macOS and Linux

### Naming Conventions

- Skill name: `reddit` (lowercase, no prefix)
- YAML frontmatter field names: kebab case (`argument-hint`, `allowed-tools`)
- Internal section headers in SKILL.md: Title Case
- jq variable names in filters: snake_case
- Makefile targets: lowercase with hyphens (`install-all`, not `installAll`)

### Anti Patterns

- Never hardcode a subreddit list. Always let the user specify or let search discover.
- Never fetch more than 100 items per request (Reddit's max). Use pagination if more needed.
- Never make more than 6 API calls in a single skill invocation (rate limit budget).
- Never include Reddit awards, flair, or media metadata in output.
- Never use `old.reddit.com` or `oauth.reddit.com` in curl commands.

## Project Structure and Boundaries

### Complete Project Directory Structure

```
reddit-skills/
  CLAUDE.md                                          # Project guidance for Claude Code
  Makefile                                           # install, validate, test targets
  skills/
    reddit/
      SKILL.md                                       # The entire skill (single file)
  _bmad/                                             # BMAD framework (not part of skill)
  _bmad-output/                                      # Planning artifacts (not part of skill)
    brainstorming/
      brainstorming-session-2026-02-25.md
    planning-artifacts/
      architecture.md
    project-brief.md
    prd.md
```

### Installed Structure (after `make install`)

```
~/.claude/skills/
  reddit/
    SKILL.md                                         # Only this file is installed
```

### SKILL.md Internal Structure Map

```
SKILL.md (~400-500 lines estimated)
  |
  +-- Lines 1-10: YAML Frontmatter
  +-- Lines 11-25: Skill Overview
  +-- Lines 26-40: Prerequisites Check (jq verification)
  +-- Lines 41-70: Intent Detection Rules (R1-R6 priority routing)
  +-- Lines 71-150: Path: Topic Research (S1-S11)
  +-- Lines 151-220: Path: Thread Analysis (T1-T11)
  +-- Lines 221-270: Path: Subreddit Profile (C1-C10)
  +-- Lines 271-320: Path: User Profile (U1-U8)
  +-- Lines 321-370: Path: Comparison (V1-V6)
  +-- Lines 371-400: Output Formatting Rules
  +-- Lines 401-430: Error Handling Rules
  +-- Lines 431-450: Rate Limit Awareness
```

### Requirements to Structure Mapping

| PRD Requirement | Location in SKILL.md |
|---|---|
| R1-R6 (Intent Detection) | Intent Detection Rules section |
| T1-T11 (Thread Analysis) | Path: Thread Analysis section |
| S1-S11 (Topic Research) | Path: Topic Research section |
| C1-C10 (Subreddit Profile) | Path: Subreddit Profile section |
| U1-U8 (User Profile) | Path: User Profile section |
| V1-V6 (Comparison) | Path: Comparison section |
| N1-N6 (API Compliance) | curl command pattern + Error Handling Rules |
| P1-P5 (Performance) | Embedded in each path's fetch instructions |
| Q1-Q5 (Output Quality) | Output Formatting Rules section |
| X1-X4 (Platform) | Prerequisites Check + curl/jq usage |

### Architectural Boundaries

**External Boundary: Reddit API**
- All outbound calls go to `https://www.reddit.com/*.json`
- Maximum 10 requests per minute
- Maximum 6 calls per skill invocation
- User Agent header required on every request

**Internal Boundary: SKILL.md sections**
- Each path section is self contained with its own curl commands, jq filters, and output template
- Shared rules (formatting, errors) are referenced by all paths but defined once at the bottom
- Intent detection is the only cross cutting section that routes to paths

**Install Boundary: Makefile**
- `make install` copies `skills/reddit/SKILL.md` to `~/.claude/skills/reddit/SKILL.md`
- Nothing else is installed. Planning artifacts, CLAUDE.md, and Makefile stay in the repo.

### Data Flow

```
User query (natural language)
  -> Claude reads SKILL.md instructions
  -> Intent Detection: pattern match on input
  -> Selected Path: Claude follows path instructions
  -> Bash: curl to Reddit .json endpoint | jq filter
  -> Claude receives clean extracted data
  -> Claude analyzes/synthesizes per path instructions
  -> Claude formats output per Output Formatting Rules
  -> Terminal: markdown rendered to user
```

## Architecture Validation Results

### Coherence Validation: PASS

- Single file design + inline curl + inline jq + inline error handling + inline templates = fully coherent
- Bash compatible with curl and jq (both CLI tools)
- Makefile compatible with file copy install pattern
- All patterns follow consistent naming conventions
- Anti patterns align with technical constraints

### Requirements Coverage Validation: PASS (30/30 FR, 15/15 NFR)

| PRD Section | Count | Status |
|---|---|---|
| Intent Detection (R1-R6) | 6 | Covered by Intent Detection Rules |
| Thread Analysis (T1-T11) | 11 | Covered by Path: Thread Analysis |
| Topic Research (S1-S11) | 11 | Covered by Path: Topic Research |
| Subreddit Profile (C1-C10) | 10 | Covered by Path: Subreddit Profile |
| User Profile (U1-U8) | 8 | Covered by Path: User Profile |
| Comparison (V1-V6) | 6 | Covered by Path: Comparison |
| API Compliance (N1-N6) | 6 | Covered by curl pattern + Error Handling |
| Performance (P1-P5) | 5 | Covered by per path API call budgets |
| Platform (X1-X4) | 4 | Covered by Prerequisites + curl/jq |
| Output Quality (Q1-Q5) | 5 | Covered by Output Formatting Rules |

All 4 open questions from PRD Section 11 resolved.

### Implementation Readiness Validation: PASS

- All 5 critical decisions documented with rationale
- SKILL.md internal structure mapped with line estimates
- Requirements to structure mapping complete
- 5 conflict categories identified and resolved with examples

### Gap Analysis

**Critical Gaps:** None.

**Important Gaps (non blocking):**
1. jq filter strings not written yet (will be developed against real Reddit JSON during implementation)
2. Intent detection edge cases resolved implicitly by priority ordering

**Nice to Have:**
1. `make test` target for smoke testing Reddit API reachability

### Architecture Completeness Checklist

- [x] Project context analyzed
- [x] Scale and complexity assessed (low)
- [x] Technical constraints identified
- [x] Cross cutting concerns mapped
- [x] Critical decisions documented (5/5)
- [x] Technology stack specified
- [x] Integration patterns defined
- [x] Performance considerations addressed
- [x] Naming conventions established
- [x] Structure patterns defined
- [x] Process patterns documented
- [x] Directory structure defined
- [x] Component boundaries established
- [x] Requirements to structure mapping complete

### Architecture Readiness Assessment

**Overall Status:** READY FOR IMPLEMENTATION
**Confidence Level:** High

**Key Strengths:**
- Extreme simplicity: one file, no dependencies beyond curl and jq
- Complete traceability: every PRD requirement maps to a specific SKILL.md section
- Clear patterns: any AI agent editing SKILL.md knows exactly what conventions to follow
- Zero configuration: works immediately after install

**Areas for Future Enhancement:**
- Shell helper script if SKILL.md exceeds 600 lines
- RSS transport for listing endpoints (Phase 3)
- Topic aliases config file (Phase 3)
- `--format json` output option (Phase 3)

### Implementation Handoff

**AI Agent Guidelines:**
- Follow all architectural decisions exactly as documented
- Use implementation patterns consistently across all paths
- Respect SKILL.md section order
- Refer to this document for all architectural questions

**First Implementation Priority:**
Write SKILL.md with YAML frontmatter, skill overview, prerequisites check, and intent detection rules. Then implement Topic Research path first (highest value, default path).

