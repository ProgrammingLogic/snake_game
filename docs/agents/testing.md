# Testing

How AI agents write and run tests in this repo. AGENTS.md requires these rules. "I" and "me" mean the human contributor, as in AGENTS.md.

- We use gdUnit4. Test suites go in `tests/`, extend `GdUnitTestSuite`, and are named like `health_component_test.gd`. Wrap nodes you create in `auto_free()`.
- Focus tests on core logic: the backbone functionality that other systems depend on. Cover its expected behavior and the edge cases that matter.
- Unit tests are the default. Don't write integration, end-to-end, scene, or UI tests unless I ask for them.
- Don't test presentation or wiring, such as scenes, layout, animation, or visuals. For example, a health bar needs a unit test that health depletes correctly, not a test that loads the scene and checks the bar.
- Keep core logic separate from presentation so it can be tested without loading a scene or UI. If existing code would need a refactor to allow that, suggest it and let me do it.
- If you're not sure whether something counts as core logic, ask me.
- When a change can't be reasonably unit tested, say so and give me short steps to check it by hand. Never claim you verified something you didn't.
- For new core logic, and for bug fixes in core logic, we follow TDD:
    1. You write a failing test that correctly validates the desired functionality.
    2. You run the test to confirm it fails as expected.
    3. You stop and hand it to me, with sample code in the terminal if it helps.
    4. I write the game code.
    5. You run the test to confirm it passes, then suggest any refactoring.
- For tools, do every step yourself, including the code.
- Don't propose committing a failing test. Wait until my code makes it pass, then propose committing them together.
- If I do ask for end-to-end tests, use real systems instead of mocks, but ask me before touching live data or production services.
- Never ignore system or test output. Logs and messages often contain critical information.
- Test output must be pristine to pass. If logs are expected to contain errors, capture and test them.
