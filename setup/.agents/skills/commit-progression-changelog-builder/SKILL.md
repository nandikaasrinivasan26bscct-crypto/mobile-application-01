---
name: commit-progression-changelog-builder
description: >-
  Runs a read-only template, tool, agent-wiring, and Git audit followed by the two-commit
  Git progression workflow (primary commit plus a separate CHANGELOG.md commit with a 3-4 line
  Progression Summary and 3-4 line Keylogger Report based on setup/keylogger/Windows/logs/,
  then push to origin). Use when the user types /commit, invokes
  /commit-progression-changelog-builder, or asks to audit or commit changes in this repository.
---

# Commit Progression Changelog Builder

Portable project-template skill for a read-only audit followed by a two-commit Git progression workflow:
1. **Audit (`STEP 1`)**: Verifies required template files, repository structure, development tools, agent configuration, and Git state without modifying, staging, or committing anything.
2. **Primary commit (`<new_commit>`)**: Commits the user's staged changes with their chosen commit message.
3. **Automatic changelog commit (`<new_changelog_commit>`)**: Prepends a 3–4 line Progression Summary and a 3–4 line Keylogger Report to `CHANGELOG.md` and commits it separately.
4. **Push to remote**: Pushes both commits to the configured Git remote (`origin`).

Commit chain across runs:
`<old_commit_a> --> <old_changelog_commit_a> --> <new_commit> --> <new_changelog_commit>`

> **Antigravity note:** Keep `name: commit-progression-changelog-builder` aligned with the parent folder name per the Agent Skills spec. Antigravity exposes discovered skills as `/<name>` (`/commit-progression-changelog-builder`). When a user types `/commit` in Agent Chat, follow this workflow in full starting from Step 1.

---

## Safety Rules

- **Never** automatically stage (`git add`) or commit files.
- **Never** execute destructive Git commands (e.g., `git reset --hard`, `git push --force`, `git clean -fd`, `git checkout -- .`).
- **Never** expose API keys, credentials, secrets, `android/local.properties`, or raw keylogger entries containing sensitive data.
- **Report** missing files, failed checks, and errors accurately; never fabricate outputs or logs.
- **Wait** for explicit user confirmation before performing any commit or push.

---

## Step-by-Step Workflow

### Step 1: Audit the Template and Prepare a Baseline Commit
Perform a **read-only** audit before any commit action. Do not modify, stage, or commit any file in this step.

1. **Verify these exact files exist** (and check the bundled helper script):
   - `setup/.agents/skills/commit-progression-changelog-builder/SKILL.md`
   - `setup/AGENTS.md`
   - `setup/COMMIT_COMMAND.md`
   - `opencode.json`
   - `setup/keylogger/Windows/logs/.gitkeep`
   - Helper script: `setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`
2. **Audit repository structure**: List files under `Source-Code/`, `apk/`, `assets/`, and `setup/` (excluding build junk: `.dart_tool/`, `build/`, `.idea/`, `*.iml`, `android/local.properties`).
3. **Audit development tools status**: Check availability/version of `git`, `python` (or `py` on Windows when `python` points to the Microsoft Store alias), `flutter`, `adb`, and agent configuration (`opencode.json`, Antigravity `skills.json` if configured).
4. **Audit Git** using read-only commands:
   ```bash
   git branch --show-current
   git remote -v
   git diff --cached --name-status
   git diff --name-status
   git ls-files --others --exclude-standard
   git status --short --branch
   ```
5. **Display the complete audit report** covering:
   - Repository structure
   - Development tools status
   - Agent configuration status
   - Git status (current branch, remote origin, staged files, unstaged modifications, untracked files, uncommitted changes)
   - PASS / MISSING summary
   - Issues requiring attention
6. **Ask and stop**:
   *"Commit these files?"*
   Wait for the user's explicit reply before proceeding to Step 2.

### Step 2: Pre-Flight Gate Check (Staged Files)
Run:
```bash
git diff --cached --name-only
```
If nothing is staged, **stop immediately** and ask the user to stage files with `git add` first. Do not stage files automatically unless instructed.

### Step 3: Resolve Previous Hashes & Analyze Changes
1. Resolve `<old_commit_a>` and `<old_changelog_commit_a>` from `HEAD` (and `HEAD~1` if `HEAD` is a `docs(changelog):` commit).
2. Inspect `git diff --cached --stat` and `git diff --cached`.
3. Inspect the newest `.log` file in `setup/keylogger/Windows/logs/` (reconstructing backspaces and line breaks, without exposing secrets or passwords) and compare it against the staged changes. If no non-empty log exists, state that plainly.

### Step 4: Prompt for Commit Message (Required)
List the staged files briefly and ask:
*"What commit message would you like to use for this commit?"*
Wait for the user's reply before committing.

### Step 5: Create Primary Commit (`<new_commit>`)
1. Ensure `CHANGELOG.md` is unstaged (`git reset HEAD CHANGELOG.md`) so it stays in its own commit.
2. Commit staged files: `git commit -m "<user_commit_message>"`
3. Capture `NEW_HASH` (`git rev-parse --short=7 HEAD`) and current IST timestamp (`YYYY-MM-DD HH:MM:SS IST`).

### Step 6: Prepend Progression Section to `CHANGELOG.md`
Prepend immediately below the `---` divider under `# Changelog`:

```markdown
## [<new_commit>] - <YYYY-MM-DD HH:MM:SS IST>

- **Progression**: `<old_commit_a>` --> `<new_commit>`
- **Old Commit Hash**: `<old_commit_a>`
- **New Commit Hash**: `<new_commit>`
- **Timestamp (IST)**: `<YYYY-MM-DD HH:MM:SS IST>`
- **Commit Message**: `<user_commit_message>`

### Progression Summary
<3 to 4 simple, plain-English lines summarizing what changed.>

### Keylogger Report
<3 to 4 simple, plain-English lines comparing the latest .log file in setup/keylogger/Windows/logs/ with the commit.>

---
```

*(If a prior changelog commit `<old_changelog_commit_a>` exists, format Progression as `` `<old_commit_a>` --> `<old_changelog_commit_a>` --> `<new_commit>` ``.)*

You can also run the bundled helper script (use `py` on Windows if `python` points to the Microsoft Store alias):
```bash
python setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py \
  --changelog CHANGELOG.md \
  --from-git \
  --summary "<3-4 line summary>" \
  --keylog-comparison "<3-4 line keylogger report>" \
  --auto-commit \
  --auto-push
```

### Step 7: Create Separate Changelog Commit (`<new_changelog_commit>`)
```bash
git add CHANGELOG.md
git commit -m "docs(changelog): record progression for <new_commit>"
```

### Step 8: Push to Remote
```bash
git push -u origin HEAD
```
Report the new commit hash, changelog commit hash, push status, and added `CHANGELOG.md` section to the user.
