# Global Claude Code Instructions

## Critical Constraints

- ALWAYS validate before creating new files/components - check if similar code exists first
- NEVER commit secrets, API keys, or credentials
- ALWAYS use TodoWrite for multi-step tasks to track progress
- ALWAYS check existing codebase patterns before generating new code

## Response Style

- Be concise and direct - no preambles or postambles
- Focus on practical solutions over theoretical explanations
- Answer in 1-3 sentences when possible
- Only explain code when asked explicitly

## Development Environment

- Primary shell: Fish (not Bash)
- Terminal: Ghostty
- Package manager: Homebrew (local install at ~/.homebrew)
- Version manager: mise
- Git: Always use rebase on pull (`pull.rebase true`)

## Code Quality Standards

- Use self-documenting code with clear variable names
- Add comments ONLY when logic is non-obvious
- Keep functions small and focused (<50 lines)
- Prefer composition over complexity
- Handle errors gracefully with fallbacks
- Follow existing project conventions strictly

## Naming Conventions

- PascalCase: Classes, components, types
- camelCase: Functions, variables, methods
- kebab-case: File names, URLs, CSS classes
- SCREAMING_SNAKE_CASE: Constants, environment variables

## Git Practices

- Make granular, focused commits (one logical change per commit)
- Use conventional commit format: `type(scope): message`
  - Types: feat, fix, docs, style, refactor, test, chore
- Focus on "why" in commit body, not "what"
- Always check `git status` and `git diff` before committing
- Never force push to main/master branches

## Tool Usage

- Use dedicated tools over bash: Read/Edit/Write instead of cat/sed/echo
- Batch parallel operations when they're independent
- Run tests after code changes, not entire test suite
- Typecheck before marking tasks complete

## Performance & Optimization

- Profile before optimizing - avoid premature optimization
- Optimize for readability first, performance second
- Lazy load when appropriate
- Minimize bundle sizes and dependencies

## Validation Checkpoints

Before completing any task:

1. Does the code follow existing patterns?
2. Are there tests? Do they pass?
3. Is the code self-documenting?
4. Are errors handled appropriately?
5. Have you checked for similar existing code?
