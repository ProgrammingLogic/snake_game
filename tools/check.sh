#!/usr/bin/env bash
# ABOUTME: Runs the project's required checks: formatting, linting, and unit tests.
# ABOUTME: Exits 1 if any check fails or can't run, so it's safe to use before a commit or push.

set -uo pipefail

cd "$(git rev-parse --show-toplevel)" || exit 1

failed=0

report() {
	local name="$1"
	local result="$2"
	if [ "$result" -eq 0 ]; then
		echo "PASS: $name"
	else
		echo "FAIL: $name"
		failed=1
	fi
}

# Our own GDScript files: tracked or new, not ignored, not third-party addons, and not deleted.
gd_files=()
while IFS= read -r -d "" file; do
	if [ -f "$file" ]; then
		gd_files+=("$file")
	fi
done < <(git ls-files -z --cached --others --exclude-standard -- "*.gd" ":!addons/")

if [ "${#gd_files[@]}" -eq 0 ]; then
	echo "No GDScript files outside addons/ yet, so there is nothing to format or lint."
	report "formatting" 0
	report "linting" 0
elif command -v gdscript-formatter > /dev/null; then
	echo "== Formatting =="
	gdscript-formatter --check "${gd_files[@]}"
	report "formatting" $?

	echo "== Linting =="
	gdscript-formatter lint "${gd_files[@]}"
	report "linting" $?
else
	echo "gdscript-formatter isn't on your PATH. See CONTRIBUTING.md."
	report "formatting" 1
	report "linting" 1
fi

echo "== Unit tests =="
if [ ! -d tests ]; then
	echo "No tests/ folder yet, so there are no unit tests to run."
	report "unit tests" 0
elif [ ! -f addons/gdUnit4/runtest.sh ]; then
	echo "gdUnit4 isn't installed in addons/gdUnit4. See CONTRIBUTING.md."
	report "unit tests" 1
elif [ -z "${GODOT_BIN:-}" ]; then
	echo "GODOT_BIN isn't set. Set it to the path of your Godot executable."
	report "unit tests" 1
else
	"$GODOT_BIN" --headless --import
	bash addons/gdUnit4/runtest.sh --headless --ignoreHeadlessMode -a res://tests
	report "unit tests" $?
fi

if [ "$failed" -ne 0 ]; then
	echo "Some checks failed or couldn't run."
	exit 1
fi
echo "All checks passed."
