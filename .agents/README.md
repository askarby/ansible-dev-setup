# .agents

Tool-agnostic resources for AI agents working in this repo. Start with `../AGENTS.md`.

- `skills/<name>/SKILL.md`: focused, step-by-step instructions for one kind of task. Each file has YAML frontmatter (`name`, matching the directory, and `description`) followed by Markdown.

To add a skill, create `skills/<name>/SKILL.md`, keep it short and concrete with real paths, and list it in the table in `AGENTS.md`.

If a tool expects skills in a different location, symlink that location to `.agents/skills` rather than duplicating files.
