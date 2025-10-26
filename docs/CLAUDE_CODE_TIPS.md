# Claude Code Best Practices & Optimization Guide

## 🤖 What is Claude Code?

Claude Code is an AI-powered coding assistant that helps you write, review, debug, and understand code. This guide will help you get the most out of it.

## ⚡ Performance Optimization

### 1. Reduce Token Usage

**Why it matters:** Lower token usage = faster responses + lower costs

#### Use Plan Mode
```bash
# Instead of diving straight into coding
claude "Refactor the entire authentication system"

# Use plan mode first
claude --plan "Refactor the entire authentication system"
```

Plan mode analyzes the task and creates a strategy before executing, saving tokens.

#### Reference Specific Files
```bash
# ❌ Vague (searches everything)
claude "Fix the bug"

# ✅ Specific (focused search)
claude "Check /src/api/auth.ts line 42 for authentication bug"
```

#### Break Large Tasks
```bash
# ❌ Large task (high token usage)
claude "Refactor the entire codebase to use TypeScript"

# ✅ Broken down (manageable chunks)
claude "Convert /src/utils/*.js to TypeScript"
claude "Convert /src/components/*.js to TypeScript"
```

### 2. Project Memory (CLAUDE.md)

Create a `CLAUDE.md` file in your project root to provide context automatically.

**Example: `CLAUDE.md`**
```markdown
# Project Context

## Tech Stack
- Frontend: React 18, TypeScript, Tailwind CSS
- Backend: Node.js, Express, PostgreSQL
- Testing: Jest, React Testing Library
- Build: Vite

## Coding Standards
- Use functional components with hooks only
- Prefer composition over inheritance
- Use TypeScript strict mode
- All functions must have JSDoc comments
- Test coverage minimum: 80%

## File Structure
- `/src/components` - React components
- `/src/hooks` - Custom React hooks
- `/src/utils` - Utility functions
- `/src/api` - API client functions
- `/src/types` - TypeScript type definitions

## Common Patterns
- Use `useMutation` for API calls
- Error handling with React Error Boundaries
- State management with Zustand
- Forms with React Hook Form

## Do NOT
- Use class components
- Use `any` type in TypeScript
- Commit console.log statements
- Skip tests for new features
```

### 3. Use Sub-agents

Sub-agents are specialized for specific tasks.

```bash
# Code review
claude review /src/components/Auth.tsx

# Debugging
claude debug "API returns 500 error on POST /login"

# Testing
claude test /src/utils/validation.ts

# Refactoring
claude refactor /src/api/users.ts "use async/await instead of promises"
```

## 🛠️ Workflow Best Practices

### 1. Git Worktrees for Parallel Sessions

Run multiple Claude sessions on different features simultaneously.

```bash
# Create worktrees
git worktree add ../myapp-feature-a feature-a
git worktree add ../myapp-feature-b feature-b

# Run Claude in each
cd ../myapp-feature-a && claude "implement user authentication"
cd ../myapp-feature-b && claude "add dark mode support"
```

### 2. Custom Slash Commands

Create project-specific commands for repetitive tasks.

**Location:** `.claude/commands/`

**Example: `.claude/commands/test-all.md`**
```markdown
# Test All

Run all tests with coverage and fix any failures:

1. Run `npm test -- --coverage`
2. If any tests fail, analyze the failures
3. Fix the failing tests
4. Verify all tests pass
5. Ensure coverage is above 80%
```

**Usage:**
```bash
claude /test-all
```

**Example: `.claude/commands/deploy-staging.md`**
```markdown
# Deploy to Staging

1. Ensure all tests pass
2. Build production bundle
3. Check bundle size (should be < 500KB)
4. Deploy to staging environment
5. Run smoke tests on staging
6. Report deployment status
```

**Example: `.claude/commands/review-pr.md`**
```markdown
# Review Pull Request

Review the current branch changes:

1. Show git diff
2. Check for code quality issues
3. Verify tests exist for new features
4. Check for security vulnerabilities
5. Suggest improvements
6. Verify documentation is updated
```

### 3. Hooks Setup

Hooks run automatically on certain events.

**Location:** `.claude/hooks/`

**Example: `.claude/hooks/pre-commit.sh`**
```bash
#!/bin/bash
# Runs before every commit

echo "Running pre-commit checks..."

# Format code
npm run format

# Lint
npm run lint

# Type check
npm run type-check

# Run tests
npm test

echo "✓ Pre-commit checks passed"
```

**Example: `.claude/hooks/post-tool-use.sh`**
```bash
#!/bin/bash
# Runs after Claude uses any tool

# Log tool usage for analytics
echo "$(date): Claude used tool: $TOOL_NAME" >> .claude/tool-usage.log
```

## 💡 Advanced Techniques

### 1. Context-Aware Prompts

```bash
# ❌ No context
claude "Add error handling"

# ✅ With context
claude "Add error handling to /src/api/users.ts following the pattern in /src/api/auth.ts"
```

### 2. Iterative Refinement

```bash
# Initial implementation
claude "Create a user profile component"

# Refine
claude "Add loading state to the user profile component"

# Polish
claude "Add error handling and skeleton loader to user profile"

# Optimize
claude "Optimize user profile component for performance"
```

### 3. Code Explanation

```bash
# Understand complex code
claude explain /src/utils/cryptography.ts

# Get specific explanation
claude "Explain how the JWT verification works in /src/middleware/auth.ts"

# Learning
claude "Explain the design patterns used in /src/services/payment.ts"
```

### 4. Test Generation

```bash
# Generate tests
claude "Generate unit tests for /src/utils/validation.ts"

# Generate integration tests
claude "Generate integration tests for /src/api/users.ts"

# Generate E2E tests
claude "Generate Cypress E2E tests for the login flow"
```

### 5. Documentation Generation

```bash
# Generate JSDoc comments
claude "Add JSDoc comments to all functions in /src/utils/"

# Generate README
claude "Generate a README.md for the /src/api directory"

# Generate API docs
claude "Generate OpenAPI/Swagger documentation for all API endpoints"
```

## 🎯 Common Use Cases

### Bug Fixing
```bash
# 1. Describe the bug
claude "Users cannot login with email containing '+' symbol"

# 2. Claude will:
#    - Search for authentication code
#    - Identify the issue (likely URL encoding)
#    - Suggest fix
#    - Implement fix
#    - Add test case
```

### Feature Implementation
```bash
# 1. Describe the feature
claude "Add ability to export user data as CSV"

# 2. Break it down with plan mode
claude --plan "Add CSV export feature"

# 3. Implement step by step
claude /implement-csv-export
```

### Code Review
```bash
# Before committing
git add .
claude review

# Specific file
claude review /src/components/Dashboard.tsx

# Security review
claude "Review /src/api/* for security vulnerabilities"
```

### Refactoring
```bash
# Refactor to use better patterns
claude "Refactor /src/utils/api.ts to use axios interceptors"

# Modernize code
claude "Refactor /src/components/*.jsx to use hooks instead of class components"

# Performance optimization
claude "Optimize /src/components/Dashboard.tsx to reduce re-renders"
```

## 📊 Measuring Productivity

### Track Token Usage
```bash
# View token usage
claude stats

# Set budget alerts
claude config set token-budget 100000
```

### Monitor Performance
```bash
# Track response time
time claude "Fix linting errors"

# Compare approaches
time claude --plan "Large refactoring"
time claude "Large refactoring"
```

## 🔒 Security Best Practices

### 1. Never Commit Secrets
```bash
# Add to .gitignore
echo ".env" >> .gitignore
echo ".env.local" >> .gitignore
echo "secrets.json" >> .gitignore

# Ask Claude to check
claude "Scan codebase for accidentally committed secrets"
```

### 2. Review Generated Code
```bash
# Always review security-critical code
claude review /src/auth/*.ts

# Ask for security analysis
claude "Analyze /src/api/payment.ts for security vulnerabilities"
```

### 3. Use Environment Variables
```bash
# ✅ Good
claude "Update API calls to use process.env.API_URL"

# ❌ Bad
claude "Hardcode API URL as https://api.example.com"
```

## 🚀 Integration with VSCode

### VSCode Settings for Claude

Add to `.vscode/settings.json`:

```json
{
  "files.watcherExclude": {
    "**/.git/objects/**": true,
    "**/.git/subtree-cache/**": true,
    "**/node_modules/**": true,
    "**/dist/**": true,
    "**/build/**": true,
    "**/.claude/**": false
  },
  "search.exclude": {
    "**/node_modules": true,
    "**/dist": true,
    "**/.claude/logs": true
  }
}
```

### Workspace-Specific Tasks

`.vscode/tasks.json`:

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Claude: Review Changes",
      "type": "shell",
      "command": "claude review",
      "problemMatcher": []
    },
    {
      "label": "Claude: Run Tests",
      "type": "shell",
      "command": "claude /test-all",
      "problemMatcher": []
    }
  ]
}
```

## 📝 Prompt Engineering Tips

### Be Specific
```bash
# ❌ Vague
claude "Make it better"

# ✅ Specific
claude "Improve error messages in /src/api/users.ts to include error codes and user-friendly descriptions"
```

### Provide Examples
```bash
# ❌ No example
claude "Add validation"

# ✅ With example
claude "Add validation to user input following the pattern in /src/utils/validation.ts"
```

### Set Constraints
```bash
# ❌ No constraints
claude "Optimize the code"

# ✅ With constraints
claude "Optimize /src/utils/parser.ts to run in O(n) time without increasing memory usage"
```

### Request Documentation
```bash
claude "Add feature X and include JSDoc comments, unit tests, and update README"
```

## 🔍 Debugging with Claude

### 1. Error Analysis
```bash
# Paste error message
claude "Error: Cannot read property 'name' of undefined at line 42 in /src/components/User.tsx"

# With context
claude "Analyze this error and suggest fixes" --context "/src/components/User.tsx"
```

### 2. Log Analysis
```bash
# Analyze logs
claude "Analyze /var/log/app.log and find the root cause of 500 errors"

# Pattern detection
claude "Find patterns in errors occurring in the last 100 log entries"
```

### 3. Performance Debugging
```bash
# Profile code
claude "Profile /src/utils/parser.ts and suggest optimizations"

# Memory leaks
claude "Check /src/services/websocket.ts for potential memory leaks"
```

## 🎓 Learning Mode

Use Claude as a teaching tool:

```bash
# Understand concepts
claude "Explain the difference between useMemo and useCallback in this file"

# Code walkthrough
claude "Explain how /src/services/payment.ts processes payments step by step"

# Best practices
claude "Show me best practices for error handling in async/await code"

# Design patterns
claude "Identify design patterns used in /src/core/*.ts and explain them"
```

## 📚 Resources

- [Claude Code Documentation](https://docs.claude.com/claude-code)
- [Claude Code GitHub](https://github.com/anthropics/claude-code)
- [Prompt Engineering Guide](https://www.promptingguide.ai/)
- [Best Practices](https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering)

---

**Result:** 10x more productive coding with Claude! 🚀
