# Story 1.1: SKILL.md Frontmatter, Overview, and Makefile

Status: in-progress

## Story

As a developer,
I want to install the reddit skill into Claude Code,
so that the skill is registered and ready for use.

## Acceptance Criteria

1. SKILL.md exists at skills/reddit/SKILL.md with valid YAML frontmatter (name: reddit, description, argument-hint, allowed-tools)
2. SKILL.md contains a skill overview paragraph explaining what the skill does
3. Makefile exists with `install` target that copies SKILL.md to ~/.claude/skills/reddit/
4. Makefile has `validate` target that checks SKILL.md exists and has valid frontmatter
5. Makefile has `test` target placeholder for smoke testing

## Tasks / Subtasks

- [ ] Task 1: Create SKILL.md with YAML frontmatter and overview (AC: #1, #2)
  - [ ] Write YAML frontmatter: name, description, argument-hint, allowed-tools
  - [ ] Write skill overview paragraph
- [ ] Task 2: Create Makefile with install, validate, test targets (AC: #3, #4, #5)
  - [ ] install target: copy skills/reddit/SKILL.md to ~/.claude/skills/reddit/SKILL.md
  - [ ] validate target: check SKILL.md structure
  - [ ] test target: placeholder smoke test

## Dev Notes

- Architecture: Single file design. All logic in SKILL.md. No shell helper scripts.
- YAML frontmatter spec from PRD section 5.1
- allowed-tools: Bash, Read, WebFetch
- Makefile targets: install, validate, test (lowercase with hyphens for compound names)
- Install path: ~/.claude/skills/reddit/SKILL.md

### References

- [Source: _bmad-output/prd.md#Section 5.1]
- [Source: _bmad-output/planning-artifacts/architecture.md#Starter Template Evaluation]

## Dev Agent Record

### Agent Model Used

Claude Opus 4.6

### Completion Notes List

### File List
