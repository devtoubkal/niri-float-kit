#!/bin/sh
# Runs the tools against a stub niri and a made-up window list, then checks the end state.
set -eu

here=$(dirname "$(readlink -f "$0")")
export PATH="$here/stub:$PATH"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export NIRI_STUB_STATE=$tmp/state.json
export HIDE_NIRI_STATE=$NIRI_STUB_STATE.hidden

fail=0
check() {
	if [ "$2" = "$3" ]; then
		printf 'ok   %s\n' "$1"
	else
		printf 'FAIL %s (got %s, want %s)\n' "$1" "$2" "$3"
		fail=1
	fi
}
count_floating_outside_stash() {
	jq -r --argjson s "$(stash_id)" \
		'[.windows[] | select(.is_floating and .workspace_id != $s)] | length' "$NIRI_STUB_STATE"
}
stash_id() { jq -r '.workspaces[] | select(.name == "stash") | .id' "$NIRI_STUB_STATE"; }
sticky() { jq -c '.sticky' "$NIRI_STUB_STATE"; }

cp "$here/state.json" "$NIRI_STUB_STATE"

"$here/../bin/hide-niri" >/dev/null
check "hide-niri parks all 3 floating windows" "$(count_floating_outside_stash)" 0
check "hide-niri unsticks what it parked" "$(sticky)" '[]'

"$here/../bin/hide-niri" >/dev/null
check "second press restores all 3" "$(count_floating_outside_stash)" 3
check "restored windows are sticky again" "$(sticky)" '[10,11,12]'
check "tiled window never moved" \
	"$(jq -r '.windows[] | select(.id == 13) | .workspace_id' "$NIRI_STUB_STATE")" 3

"$here/../bin/float-toggle" >/dev/null
check "float-toggle tiles the focused window" \
	"$(jq -r '.windows[] | select(.id == 11) | .is_floating' "$NIRI_STUB_STATE")" false
check "tiled window leaves the sticky list" "$(sticky)" '[10,12]'

"$here/../bin/float-toggle" >/dev/null
check "second press floats it again" \
	"$(jq -r '.windows[] | select(.id == 11) | .is_floating' "$NIRI_STUB_STATE")" true
check "and it rejoins the sticky list" "$(sticky)" '[10,11,12]'

exit "$fail"
