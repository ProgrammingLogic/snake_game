# Classes

What the important classes do and where problems usually come up. AI agents maintain this file. Entries are in alphabetical order.

Add a class only if several systems use it, it has caused a bug, or it's hard to understand from its own file. Skip anything the code or its `##` comments already make clear.

## Entry format

```markdown
### ClassName

- **File:** `src/path/to/class_name.gd`
- **Checked against:** first 8 characters of `git hash-object src/path/to/class_name.gd`
- **Does:** one or two sentences
- **Used by:** the classes or scenes that depend on it
- **Common problems:** what goes wrong, the confirmed cause, and the source (test, commit, or issue)
- **Watch out for:** anything surprising about using or changing it
```

Leave out lines that don't apply. Label unconfirmed causes **Theory**.

## Entries
