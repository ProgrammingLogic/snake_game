# Lessons and decisions

Things that cost time to learn and will matter again. AI agents maintain this file. Problems with a single class go in `classes.md`.

## Lessons

Entry format:

```markdown
### Short description of the problem

- **What happened:** the symptom
- **Cause:** the confirmed cause, or **Theory** if it wasn't confirmed
- **Source:** the test, commit, issue, or documentation page that shows it
- **Next time:** what to do instead
```

### The first test failure hides later ones

- **What happened:** `tools/check.sh` reported 6 failing cases out of 13. The full suite had 11 failing out of 19.
- **Cause:** gdUnit4 stops after the first failed assertion unless it gets `-c`, and `tools/check.sh` doesn't pass it
- **Source:** the `--continue` help text in `addons/gdUnit4/src/core/runners/GdUnitTestCIRunner.gd`, and a run with and without `-c`
- **Next time:** when a test fails, run `./addons/gdUnit4/runtest.sh --headless --ignoreHeadlessMode -c -a res://tests` to see every failure

### Testing movement that depends on frame time

- **What happened:** `_process()` gets a different delta every frame, and the linter rejects tests that call it directly
- **Cause:** `process_frame` is emitted before nodes are processed, so a test that awaits it can read the delta the node is about to receive
- **Source:** `_travel()` in `tests/game/snake/snake_test.gd`, which gave the same results in repeated runs
- **Next time:** turn processing off in `before_test()`, then let the node process one frame with a speed worked out from that delta

## Decisions

Entry format:

```markdown
### What was decided

- **Why:** the reason, and who decided it
- **Ruled out:** the alternatives and why they lost
```

### Body parts follow a recorded path

- **Why:** the head can turn at any angle on any frame, and each part has to go exactly where the head went. A human contributor chose to record the path in a `Curve2D`.
- **Ruled out:** moving in 64-pixel steps, because the path only bent once per step. Making each part chase the one ahead, because of the **Theory** that parts would cut corners and spiral inward during a long turn.
