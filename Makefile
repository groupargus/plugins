# Rebuilds claude/, the folder the Claude plugin directory reads, from the root files.
.PHONY: claude
claude:
	rm -rf claude
	mkdir -p claude/.claude-plugin
	cp .claude-plugin/plugin.json claude/.claude-plugin/
	cp .mcp.json claude/
	mkdir -p claude/assets
	cp assets/logo.png claude/assets/
	set -e; for skill in skills/*/; do \
		mkdir -p claude/$$skill; \
		cp $$skill/SKILL.md claude/$$skill; \
	done
