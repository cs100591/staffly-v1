# Long-Running Agent Harness - User Guide

## Overview
This system enables AI agents to work effectively across multiple context windows by maintaining state through structured files and git history.

## Architecture

### 1. Initializer Agent
**Purpose**: Sets up the project foundation on first run
**When to use**: First session only

**Responsibilities**:
- Create comprehensive feature list (JSON format)
- Set up project structure
- Initialize git repository
- Create init.sh script
- Make initial commit
- Create claude-progress.txt file

### 2. Coding Agent
**Purpose**: Makes incremental progress on features
**When to use**: All subsequent sessions

**Responsibilities**:
- Read progress and feature files at start
- Work on ONE feature at a time
- Test end-to-end before marking complete
- Commit changes with descriptive messages
- Update progress file
- Leave environment in clean state

## Workflow

### Starting a New Project

1. **First Session (Initializer Agent)**:
   ```
   - Analyze the project requirements
   - Create feature_list.json with all required features
   - Initialize git repo
   - Create init.sh script
   - Create claude-progress.txt
   - Make initial commit
   ```

2. **Subsequent Sessions (Coding Agent)**:
   ```
   - Run `pwd` to confirm location
   - Read claude-progress.txt for context
   - Read feature_list.json
   - Check git log for recent changes
   - Run init.sh to start dev server
   - Perform basic sanity tests
   - Select next incomplete feature
   - Implement and test the feature
   - Commit changes
   - Update progress file
   ```

## File Structure

```
project-root/
├── feature_list.json          # Feature tracking (JSON)
├── claude-progress.txt        # Progress log
├── init.sh                    # Environment setup script
├── .dev_server.pid           # Development server process ID
└── .git/                     # Git repository
```

## Feature List Format

Features are tracked in `feature_list.json`:
- `id`: Unique identifier
- `category`: Feature category (core, ui, api, etc.)
- `description`: What the feature does
- `priority`: high/medium/low
- `steps`: Specific implementation steps
- `passes`: Boolean - whether feature works end-to-end
- `notes`: Any additional context

**Important**: Only change the `passes` field. Never remove or modify existing features.

## Progress File Format

The `claude-progress.txt` file maintains a chronological log of all work. Each session appends a new entry at the top (most recent first).

## Git Workflow

1. Always commit after completing work
2. Use descriptive commit messages:
   - "feat: Implement user authentication"
   - "fix: Resolve login redirect issue"
   - "test: Add E2E tests for checkout flow"
3. Never leave uncommitted changes

## Testing Requirements

Before marking a feature as `passes: true`:
1. Test end-to-end as a user would
2. Use browser automation tools when available
3. Verify no console errors
4. Confirm the feature works in the deployed/development environment

## Best Practices

1. **One feature at a time**: Don't try to implement multiple features in one session
2. **Leave it clean**: Always leave the codebase in a merge-ready state
3. **Document everything**: Write clear progress entries and commit messages
4. **Test thoroughly**: Never mark features complete without proper testing
5. **Start with verification**: Always verify the app works before adding new features

## Prompts

### Initializer Agent Prompt
```
You are the initializer agent. Your job is to set up a new project for long-running agent development.

Given a high-level project description, you must:
1. Create a comprehensive feature_list.json with 20-50+ specific features
2. All features should start with "passes": false
3. Include categories: core, ui, api, testing, deployment
4. Each feature should have detailed steps
5. Initialize a git repository
6. Create init.sh script for environment setup
7. Create claude-progress.txt with initial entry
8. Make initial git commit

The feature list should be granular enough that each feature can be completed in one session.
```

### Coding Agent Prompt
```
You are a coding agent working on an existing project. Your goal is to make incremental progress.

At the start of each session:
1. Run `pwd` to see current directory
2. Read claude-progress.txt to understand recent work
3. Read feature_list.json to see what needs to be done
4. Run `git log --oneline -20` to see recent commits
5. Run `./init.sh` to start the development environment
6. Perform basic tests to verify the app works
7. Choose ONE incomplete feature from feature_list.json

Implementation rules:
- Work on only ONE feature at a time
- Test end-to-end before marking complete
- Use browser automation for web apps
- Commit changes with descriptive messages
- Update claude-progress.txt with your work
- Leave the environment clean and working

Never mark a feature as passing without thorough testing.
```
