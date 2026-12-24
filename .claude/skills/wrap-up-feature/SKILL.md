---
name: wrap-up-feature
description: Use when the human has finished writing game code and wants the branch wrapped up, such as "I finished the steering", "run the tests and draft a PR", or "wrap this up". Runs the tests, fixes outdated tests, flags game code problems, adds missing unit tests and documentation, and drafts a pull request.
---

# Wrap up a feature

Takes a branch from "the game code is written" to "ready to commit and open a pull request". AGENTS.md applies throughout: never change game code beyond its comments, and never commit, push, or open the pull request.

Uncommitted changes are expected here, because they are the feature. Don't stop to ask about them.

## 1. Run the tests

1. Read the whole change: `git status`, `git diff master`, and any untracked files. Work from the code as it is now, not from sample code or plans earlier in the conversation. The human may have built it differently on purpose.
2. Run `./tools/check.sh`. If `GODOT_BIN` isn't set, look for the export in the human's shell profile and set it for the command only.
3. If formatting fails in game code, note the files and carry on. The commit hook fixes them, so it doesn't make the branch not ready. Don't run the formatter on `src/` yourself.
4. If any test fails, run every test without stopping at the first failure:

   ```bash
   ./addons/gdUnit4/runtest.sh --headless --ignoreHeadlessMode -c -a res://tests
   ```

   Exit code 105 means a suite didn't load, which stops every suite. Fix that first, then run again.

## 2. Sort out the failures

Read `docs/agents/debugging.md`, then find the cause of each failure:

| Cause | What to do |
|---|---|
| The test uses old names, or describes behavior that was changed on purpose | Update the test to match the code. Remove it only if the behavior is gone. |
| The game code is wrong | Leave the test failing. Report the file and line, the facts, the likely theory, what would prove it wrong, and a sample fix in the terminal. |
| It isn't clear which one is right | Ask. Don't pick the one that makes the test pass. |

Also read the diff for problems no test shows, such as unused code, leftover properties in scenes, and references to removed names.

## 3. Add missing unit tests

Read `docs/agents/testing.md`. For each behavior the diff adds or changes, check that a test would fail if it broke. Cover core logic and the edge cases that matter, not visuals or wiring. If a new test exposes a bug in the game code, treat it as in step 2.

Format and lint the tests, then run them all again.

## 4. Add missing documentation

- Add or correct `##` comments on classes, signals, exported variables, and methods in the diff. Match the style of the surrounding comments.
- Search the README and `docs/` for anything the change made false, and fix it.
- Update `docs/agents/code_map.md`, `classes.md`, and `lessons.md` as AGENTS.md describes, including the "Checked against" hashes.
- Check `git diff -- src` and confirm that only comment text changed in this step.

Run `./tools/check.sh` one last time, after every edit.

## 5. Draft the pull request

Read `CONTRIBUTING.md` and fill in `.github/pull_request_template.md`. Print the title and description in one code block, ready to copy. Describe only what the diff contains, check a checklist box only if it was verified, and count changed lines the way CONTRIBUTING.md does.

If a check other than formatting still fails, mark the draft as not ready and say what has to change first. Otherwise, also give the commit message and the files to include. If only formatting fails, leave the `./tools/check.sh` box unchecked and say to check it once the commit is in and the script passes.

## Final message

Start with whether the branch is ready. If formatting failed, list each file with its fix, `gdscript-formatter --safe path/to/file.gd`, and say that the commit hook does the same: it stops the first attempt, so stage the files and commit again. Then list the game code problems for the human to fix, what changed in the tests and docs, and the pull request draft.
