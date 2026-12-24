# Testing

How AI agents write and run tests in this repo. AGENTS.md requires these rules. "I" and "me" mean the human contributor, as in AGENTS.md.

- We use gdUnit4. Test suites go in `tests/`, extend `GdUnitTestSuite`, and are named like `health_component_test.gd`. Wrap nodes you create in `auto_free()`.
- Focus tests on core logic: the backbone functionality that other systems depend on. Cover its expected behavior and the edge cases that matter.
- Unit tests are the default. Don't write integration, end-to-end, scene, or UI tests unless I ask for them.
- Don't test presentation or wiring, such as scenes, layout, animation, or visuals. For example, a health bar needs a unit test that health depletes correctly, not a test that loads the scene and checks the bar.
- Keep core logic separate from presentation so it can be tested without loading a scene or UI. If existing code would need a refactor to allow that, suggest it and let me do it.
- If you're not sure whether something counts as core logic, ask me.
- When a change can't be reasonably unit tested, say so and give me short steps to check it by hand. Never claim you verified something you didn't.
- We write tests before the code is finished. This applies to every feature, bug fix, or other change that can reasonably be unit tested:
    1. You write tests that describe the finished behavior. They can use classes, methods, and signals that don't exist yet, so the suite may not even load.
    2. You run the tests and confirm they fail because the code is missing or wrong, not because of a mistake in the test. A missing name shows up as a parse error and exit code 105.
    3. You stop and hand them to me, with sample code in the terminal if it helps. List the names the tests expect to exist.
    4. I write the game code.
    5. You run the tests to confirm they pass, then suggest any refactoring. The work isn't finished until they do.
- One suite that doesn't load stops every suite in the run. Until the code exists, run other suites by their own path.
- Don't stub game code, comment out tests, or weaken them to make a suite load early.
- A script or scene that doesn't exist yet has no UID. Refer to a planned script by its `class_name`, and never make up a UID.
- If the finished code uses different names than the tests, update the tests to match. If it behaves differently, ask me which one is right.
- For tools, do every step yourself, including the code.
- Don't propose committing a failing or broken test. Wait until my code makes it pass, then propose committing them together.
- If I do ask for end-to-end tests, use real systems instead of mocks, but ask me before touching live data or production services.
- Never ignore system or test output. Logs and messages often contain critical information.
- Test output must be pristine to pass. If logs are expected to contain errors, capture and test them.
