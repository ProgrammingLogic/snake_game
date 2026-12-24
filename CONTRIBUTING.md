# Contributing

How changes get from an idea to `master` to a release.

- `master` is always the newest version of the project. It isn't necessarily what players have.
- Players get a new version only when we publish a GitHub release.
- A human writes and commits all game code. AI agents follow [AGENTS.md](AGENTS.md).

## Workflow

We use [trunk-based development](https://trunkbaseddevelopment.com/): everyone works from one main branch, `master`, using short-lived branches. One difference is on purpose: pull requests don't wait for a review before merging, because the team is very small and waiting would block all work. See [Review](#review).

1. Create a branch from the latest `master`
2. Where possible, write the tests before the code is finished. They can refer to code that doesn't exist yet, so expect them to fail or not load.
3. Make the change, and commit as you go
4. Make sure the tests pass, and run the [required checks](#required-checks)
5. Open a pull request into `master`
6. Squash-merge it, then delete the branch

Each pull request becomes one commit on `master`, so commits on your branch can be work in progress or backups. Git doesn't count a squash-merged branch as merged, so delete it locally with `git branch -D`.

Don't commit directly to `master`. Aim to merge a branch within a couple of days. `master` must always run, so finish a large feature in small steps that each leave the game working.

### Branch names

Use a type and a short description in lowercase, with hyphens between words. The types match the [commit types](#commit-messages).

| Type | Use it for | Example |
|---|---|---|
| `feat/` | New behavior or content | `feat/player-dash` |
| `fix/` | Fixing something broken | `fix/negative-health` |
| `chore/` | Everything else: docs, tests, tools, cleanup | `chore/update-gdunit4` |

## Setup

1. Install [pre-commit](https://pre-commit.com/) and run `pre-commit install`. See the [README](README.md). The hooks format and lint your GDScript on every commit. They don't run the unit tests.
2. Install [gdscript-formatter](https://github.com/GDQuest/GDScript-formatter) and put it on your `PATH`. The version should match the `rev` in `.pre-commit-config.yaml`.
3. Set `GODOT_BIN` to the path of your Godot executable.
4. Make sure [gdUnit4](https://github.com/godot-gdunit-labs/gdUnit4) is installed in `addons/gdUnit4`.

## Required checks

Run them before every commit and every push. All of them must pass, except that formatting errors can wait for the commit hook. Nothing runs them on GitHub, so it's up to you.

```bash
./tools/check.sh
```

The script runs three checks and prints PASS or FAIL for each. If a check can't run, for example because a tool is missing, it counts as a failure.

1. **Formatting:** `gdscript-formatter --check` on every `.gd` file outside `addons/`. The commit hook fixes the files you commit, then stops the commit so you can check the result. Stage the files and commit again. To fix a file yourself, run `gdscript-formatter --safe path/to/file.gd`.
2. **Linting:** `gdscript-formatter lint` on the same files.
3. **Unit tests:** imports the project, then runs gdUnit4 on `res://tests`. Exit code 0 is the only pass. 100 means tests failed, 101 means there were warnings, and 105 means a test script didn't load, which stops every suite in the run. To run one suite, run `./addons/gdUnit4/runtest.sh --headless --ignoreHeadlessMode -a` followed by its path.

The script skips `addons/`. If you changed one of our own editor plugins, also run `gdscript-formatter --check` and `gdscript-formatter lint` on its folder.

Code style is covered in [STYLE.md](STYLE.md).

## Commit messages

We use [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/):

```text
type(scope): description

Optional body explaining why.
```

| Type | Use it for |
|---|---|
| `feat` | New behavior or content |
| `fix` | A bug fix |
| `refactor` | Restructuring code without changing behavior |
| `perf` | Better performance |
| `test` | Adding or fixing tests |
| `docs` | Documentation and comments |
| `style` | Formatting only |
| `build`, `ci` | Builds, exports, and automation |
| `chore` | Anything else |

- The scope is optional and names the game system, such as `player`, `ui`, or `save`
- Write the description as a command, in lowercase, with no period: `feat(player): add dash`
- Keep each commit to one logical change

### Breaking changes

A change is breaking if it does either of these:

- Stops existing save files, settings, or mods from working
- Forces other people to change their code or scenes, such as by renaming a shared method, signal, or resource field

Mark it with `!` and explain what others need to do:

```text
feat(save)!: store inventory by item ID

BREAKING CHANGE: saves made before this version no longer load.
```

## Pull requests

- **One purpose:** Each pull request does one thing and doesn't depend on another open pull request
- **Title:** Use the commit message format, such as `feat(player): add dash`. The squash merge makes the title the commit message on `master`.
- **Description:** Say what changed, why, and how to check it. Add a screenshot or video for visual changes. For a breaking change, add the `BREAKING CHANGE:` footer to the squash commit message when you merge.

### Size

Aim for about 300 changed lines or fewer in `.gd` files, counting both added and removed lines. This is a guideline, not a limit. If a pull request goes well over, split it or say in the description why it can't be split.

Don't count:

- Any other file type, such as `.md`, `.tscn`, `.tres`, `.import`, and `.uid`
- Third-party addons
- Deleted files
- Renames and formatting done by a tool. Put these in their own pull request.

### Review

You can merge your own pull request once you've run the [required checks](#required-checks) and they pass. No approval is needed. This is a deliberate change from standard trunk-based development, which reviews before merging. It keeps a very small team from being blocked.

Breaking changes are reviewed **after** they're merged:

1. Before merging, request a review from another developer and tell the team what will break
2. Merge without waiting
3. The reviewer looks at it before the next release. Fixes go in a new pull request.

## Versions

Versions look like `MAJOR.MINOR.PATCH`, following [Semantic Versioning](https://semver.org/), plus the project's stage. The `-alpha` and `-beta` suffixes name the stage. They don't mean a version is a preview of a later version without the suffix, which is what SemVer uses them for.

| Stage | Meaning | Example |
|---|---|---|
| Alpha | Very early development. The idea is still being tested. | `0.1.0-alpha` |
| Beta | The idea works, and we've committed to taking it further | `0.8.0-beta` |
| Release | The game is out, such as on Steam | `1.0.0` |

Projects start at `0.1.0-alpha`. The number never goes down or starts over. Moving to beta raises the middle number and changes the suffix, so `0.7.2-alpha` is followed by `0.8.0-beta`. The full release is always `1.0.0`, with no suffix.

Within a stage, the biggest change since the last release decides the next number:

| Change | Alpha and beta | After `1.0.0` |
|---|---|---|
| Breaking change | `0.1.0-alpha` → `0.2.0-alpha` | `1.2.3` → `2.0.0` |
| New feature (`feat`) | `0.1.0-alpha` → `0.2.0-alpha` | `1.2.3` → `1.3.0` |
| Bug fix (`fix`) | `0.1.0-alpha` → `0.1.1-alpha` | `1.2.3` → `1.2.4` |

Moving to a new stage is a team decision. A commit never triggers it.

## Releases

Publishing a GitHub release is what sends a version to players. Merging to `master` doesn't.

1. Check that `master` passes the required checks, the game runs, and every breaking change has been reviewed
2. Pick the [version number](#versions)
3. Set it in the Godot project settings under **Application > Config > Version**, and merge that as `chore(release): 0.2.0-alpha`
4. On GitHub, create a release from `master` with a new tag: `v` plus the version, such as `v0.2.0-alpha`
5. List what changed. Mark alpha and beta versions as a pre-release.
6. Export the game from that tag, attach the builds, and publish the release
7. Upload the same builds to the store, if the game is on one

GitHub adds the source code for the tag to the release automatically.

If a release has a bug, fix it on `master` like any other bug and publish a new release. Never move or reuse a tag.
