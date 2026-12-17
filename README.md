# niri-float-kit

Three small scripts for floating windows in [niri](https://github.com/YaLTeR/niri): hide them all and
bring them back, keep one on screen across workspaces, and open a dropdown terminal that remembers
where you were.

![hide-niri: two floating windows over an editor, then the editor alone](docs/hide-niri.png)

| Tool | What it does | Example key |
| --- | --- | --- |
| `hide-niri` | Hides every floating window. Press again to bring the same ones back. | `Mod+Shift+H` |
| `float-toggle` | Switches the focused window between floating and tiling. With `nsticky`, a floating window also follows you across workspaces. | `Mod+F` |
| `foot-dropdown` | Shows or hides a terminal. Its shell keeps running while it is hidden. | `Mod+Grave` |

They are plain shell scripts that talk to niri through `niri msg`. Nothing runs in the background.

## Install

You need `niri` and `jq`. `foot-dropdown` also needs `foot` and `tmux`. The sticky windows of
`float-toggle` need [`nsticky`](https://github.com/lonerOrz/nsticky); without it, the script only
toggles floating.

```sh
git clone https://github.com/devtoubkal/niri-float-kit
cd niri-float-kit
./install.sh
```

The script links the tools into `~/.local/bin`, so keep the folder where it is. Then copy what you
need from [`config.kdl`](config.kdl) into `~/.config/niri/config.kdl` and run `niri validate`.

## Good to know

- `hide-niri` parks windows on a workspace named `stash`, which must exist in your config. niri puts
  it first, so the example config starts the session on the second workspace.
- Hidden windows come back to the workspace you are on, not the one they left. Tiled windows are
  never moved.
- `hide-niri` has only been tested with one monitor. With several, windows may come back on the
  monitor that holds the stash.
- `foot-dropdown` closes its window to hide it. The shell lives in a tmux session named `dropdown`;
  set `FOOT_DROPDOWN_SESSION` to use another name.

For a scratchpad that works with any application, see
[gvolpe/niri-scratchpad](https://github.com/gvolpe/niri-scratchpad).

## Tests

`tests/run.sh` checks `hide-niri` and `float-toggle` against a stand-in for niri. It needs only `jq`.

## Uninstall

```sh
rm ~/.local/bin/hide-niri ~/.local/bin/float-toggle ~/.local/bin/foot-dropdown
```

Then remove the lines you copied from `config.kdl`.

## License

[MIT](LICENSE)
