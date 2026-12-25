---
name: commit
description: >-
  Audits this repository and, after explicit user confirmation, commits already-staged
  changes, records the progression in CHANGELOG.md, and pushes the resulting commits to
  origin. Use when the user invokes /commit or asks to audit or commit repository changes.
argument-hint: Audit the repository and review the report
disable-model-invocation: true
---

# Commit Progression Changelog Builder

This skill preserves the repository's read-only audit and two-commit Git progression workflow:

1. Audit the repository and report its files, tools, configuration, and Git state.
2. After the user explicitly confirms, commit only the files already staged, using their chosen message.
3. Generate a progression entry in `CHANGELOG.md` and commit it separately.
4. After confirmation, push both commits to `origin`.

The commit chain across runs is:
`<old_commit_a> --> <old_changelog_commit_a> --> <new_commit> --> <new_changelog_commit>`

## Safety

- The audit phase is read-only. Do not edit, stage, commit, or push during the audit.
- Never automatically stage or commit user files. Do not stage unstaged or untracked files.
- Do not commit or push until the user explicitly confirms. Ask for the commit message before the primary commit.
- Never use destructive Git commands such as `git reset --hard`, `git clean`, or force-push.
- Never display credentials, secrets, raw keylogger entries, Android device serials, or the contents of `android/local.properties`.
- Do not print remote URLs. Report whether `origin` is configured, with its URL redacted.
- Report missing tools, files, and command failures honestly. Do not invent command output or audit results.

## Step 1: Read-only audit

Do not make any changes in this step.

1. Print the files under `Source-Code/`, `apk/`, `assets/`, and `setup/`. Recursively omit any path containing `.dart_tool/`, `build/`, or `.idea/`, any `*.iml` file, and `android/local.properties`. Print paths only, not file contents. Report a missing root folder.
2. Check these tools and report **PASS** or **MISSING** for each:
   - Flutter: run `flutter --version`.
   - Git: run `git --version`.
   - Python: run `python --version`; on Windows, try `py -3 --version` if `python` is unavailable.
   - ADB: run `adb devices`, but report only whether it ran and the number/state of attached devices; never print device serials.
   - OpenCode: check whether the `opencode` command is installed and run `opencode --version` if available. Also verify `opencode.json` is valid JSON and its `skills`, `instructions`, and `commands.commit` entries resolve to existing repository paths. Never print the raw configuration.
3. Verify the repository wiring and report **PASS** or **MISSING** for each:
   - `.github/skills/commit/SKILL.md`
   - `.github/skills/commit/scripts/update_changelog.py`
   - `setup/AGENTS.md`
   - `setup/COMMIT_COMMAND.md`
   - `opencode.json`
   - `setup/keylogger/Windows/logs/.gitkeep`
4. Check Git using read-only commands: current branch, whether remote `origin` exists, staged paths, unstaged paths, untracked paths, and overall status. Do not print the remote URL or diff contents.
5. Display the complete audit report: the filtered file listing; tool and wiring PASS/MISSING results; branch and redacted origin status; staged, unstaged, untracked, and other uncommitted changes; and issues requiring attention.
6. Ask exactly: **"Commit these files?"** Then stop and wait for an explicit reply. A negative or unclear reply means do not proceed.

## Step 2: Confirm staged files

Only after the user answers yes, run `git diff --cached --name-only`. If no files are staged, stop and tell the user to stage the intended files themselves. Never stage files on their behalf.

## Step 3: Review the staged changes

1. Resolve the previous primary and changelog commit hashes from `HEAD` (and its parents when `HEAD` is a changelog commit).
2. Review `git diff --cached --stat` and the staged diff. Summarize relevant changes without reproducing credentials, secrets, or sensitive file contents.
3. If a keylogger log is present, compare it with the staged changes only as needed to prepare a concise changelog report. Never display raw log contents or sensitive captured text. If no non-empty log exists, say so.

## Step 4: Get the commit message

List the staged files and ask: **"What commit message would you like to use for this commit?"** Wait for the user's reply. Do not commit without it.

## Step 5: Create the primary commit

Keep `CHANGELOG.md` out of the primary commit so it can have its own follow-up commit. If it is already staged, stop and ask the user to unstage it themselves; do not change the index automatically.

Commit only the already-staged files with the user's message:
```text
git commit -m "<user_commit_message>"
```

Record the new short hash (`git rev-parse --short=7 HEAD`) and current IST timestamp (`YYYY-MM-DD HH:MM:SS IST`).

## Step 6: Generate the progression entry

Use the existing helper script at `./scripts/update_changelog.py` to preserve changelog formatting and hash generation. The entry belongs immediately below the `---` divider under `# Changelog` and includes:

- Progression and old/new commit hashes
- Timestamp and primary commit message
- A 3–4 line plain-English **Progression Summary**
- A 3–4 line **Keylogger Report** comparing the newest log with the commit, without exposing captured text

The helper can be run from the repository root:
```text
python .github/skills/commit/scripts/update_changelog.py --changelog CHANGELOG.md --from-git --summary "<3-4 line summary>" --keylog-comparison "<3-4 line report>"
```

On Windows, use `py -3` if `python` is unavailable. Review the generated changelog entry before proceeding.

## Step 7: Create the separate changelog commit

After the user has confirmed the primary commit and the generated changelog entry, stage only `CHANGELOG.md` and create its separate commit:
```text
git add CHANGELOG.md
git commit -m "docs(changelog): record progression for <new_commit>"
```

## Step 8: Push

Ask for explicit confirmation to push. Only after the user confirms, run:
```text
git push -u origin HEAD
```

Report both commit hashes, push status, and the generated changelog entry.
