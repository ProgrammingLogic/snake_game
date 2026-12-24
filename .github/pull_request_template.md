<!--
Title: use the commit message format, such as `feat(player): add dash`.
Add `!` for a breaking change, such as `feat(save)!: store inventory by item ID`.
The squash merge makes the title the commit message on `master`.
See CONTRIBUTING.md#pull-requests.
-->

## What changed

<!-- What this pull request does and why. Group by system if it touches more than one. -->

## Breaking changes

<!--
Delete this section if there are none.
List renamed or removed methods, signals, and resource fields, and anything that stops
saves, settings, or mods from working. Say what others need to do.
Request a review and tell the team before merging (CONTRIBUTING.md#review).
When squash-merging, paste this section into the commit message as the `BREAKING CHANGE:` footer.
-->

## How to test

<!-- Numbered steps. Add a screenshot or video for visual changes. -->

1. Open the project in Godot and check the Output panel for errors
2. Press F5 to run the game
3.

## Checklist

- [ ] The title follows Conventional Commits, since it becomes the squash commit message
- [ ] `./tools/check.sh` passes
- [ ] The game still runs from `master` after this merges
- [ ] About 300 changed lines or fewer in `.gd` files, or the description says why it can't be split (CONTRIBUTING.md#size)
