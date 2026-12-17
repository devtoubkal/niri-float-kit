#!/bin/sh
# Link the tools into ~/.local/bin (PREFIX changes the destination).
set -eu

for dep in niri jq; do
	command -v "$dep" >/dev/null || { echo "missing: $dep" >&2; exit 1; }
done
for dep in foot tmux; do
	command -v "$dep" >/dev/null || echo "note: $dep is missing, foot-dropdown needs it" >&2
done

src=$(dirname "$(readlink -f "$0")")/bin
dst=${PREFIX:-$HOME/.local/bin}
mkdir -p "$dst"
for t in "$src"/*; do
	link=$dst/${t##*/}
	if [ -e "$link" ] && [ ! -L "$link" ]; then
		echo "skipped: $link exists and is not a link" >&2
		continue
	fi
	ln -sf "$t" "$link"
	echo "linked $link"
done
echo "Next: copy what you need from config.kdl into your niri config."
