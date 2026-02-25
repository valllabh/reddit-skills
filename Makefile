SKILL_SRC = plugins/reddit/skills/reddit/SKILL.md
SKILL_DEST = $(HOME)/.claude/skills/reddit/SKILL.md

.PHONY: install validate test list dev

install: validate
	@mkdir -p $(dir $(SKILL_DEST))
	@cp $(SKILL_SRC) $(SKILL_DEST)
	@echo "Installed reddit skill to $(SKILL_DEST)"

validate:
	@test -f $(SKILL_SRC) || (echo "ERROR: $(SKILL_SRC) not found" && exit 1)
	@head -1 $(SKILL_SRC) | grep -q "^---" || (echo "ERROR: SKILL.md missing YAML frontmatter" && exit 1)
	@grep -q "^name:" $(SKILL_SRC) || (echo "ERROR: SKILL.md missing name field" && exit 1)
	@grep -q "^description:" $(SKILL_SRC) || (echo "ERROR: SKILL.md missing description field" && exit 1)
	@grep -q "^allowed-tools:" $(SKILL_SRC) || (echo "ERROR: SKILL.md missing allowed-tools field" && exit 1)
	@echo "SKILL.md validation passed"

test:
	@echo "Smoke test: checking Reddit API reachability..."
	@curl -s -o /dev/null -w "%{http_code}" -A "reddit-skill:v1.0 (claude-code-skill by u/valllabh)" "https://www.reddit.com/r/programming/hot.json?limit=1" | grep -q "200" && echo "Reddit API: OK" || echo "Reddit API: UNREACHABLE"

list:
	@echo "reddit skill"
	@echo "  Source: $(SKILL_SRC)"
	@echo "  Installed: $(SKILL_DEST)"

dev: validate
	@mkdir -p $(dir $(SKILL_DEST))
	@cp $(SKILL_SRC) $(SKILL_DEST)
	@echo "Dev: copied skill to $(SKILL_DEST) for local testing"
