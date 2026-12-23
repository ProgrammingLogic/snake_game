# Debugging process

How AI agents debug in this repo. AGENTS.md requires this process for every technical issue. Always find the root cause. Never fix a symptom or add a workaround instead, even if it's faster or the human seems to be in a hurry.

## 1. Find the root cause before fixing anything

- **Read error messages carefully.** Don't skip past errors or warnings. They often contain the exact solution.
- **Reproduce it reliably.** Make sure you can trigger the issue every time before you investigate.
- **Check recent changes.** Look at `git diff` and recent commits for what could have caused it.

## 2. Analyze the pattern

- **Find working examples.** Look for similar code in this codebase that works.
- **Compare against references.** If you're implementing a pattern, read the reference implementation completely.
- **Identify the differences.** Work out what differs between the working and the broken code.
- **Understand the dependencies.** Work out what other components or settings the pattern needs.

## 3. Form and test one hypothesis

1. **State one theory** of the root cause clearly, with the facts that support it.
2. **Test it minimally.** Use the smallest experiment that can confirm or rule it out, preferably a unit test. If it needs a change to game code, such as a `print()`, tell the human what to add and where.
3. **Check the result before going on.** If the theory was wrong, form a new one. Don't pile on more fixes.
4. **Say when you don't know.** Label it **Unknown** rather than guessing.

## 4. Fix it

- If the fix is in game code, explain the root cause and show the fix in the terminal. The human makes the change. In tests and tools, fix it yourself.
- For core logic, always have the simplest possible failing test case. If there's no test framework, a one-off test script outside the game's folders is fine. For scene, UI, or visual bugs, give clear steps to reproduce instead.
- Make or suggest one fix at a time.
- Don't claim to implement a pattern without reading it completely first.
- Check the result after each change, with a test or the steps to reproduce.
- If the first fix doesn't work, stop and re-analyze rather than adding more fixes.
