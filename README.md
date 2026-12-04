# pane-nav

Ctrl+h/j/k/l across Neovim splits and [herdr](https://herdr.dev), tmux and
[Rex](https://www.superlogical.com/rex) panes, even when they are nested.

Think [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator), but for every
layer at once: Neovim inside herdr inside Rex, Neovim inside tmux inside Rex, herdr beside tmux
in two Rex panes, and so on.

## How it works

The key always goes to the innermost layer first. Each layer moves inside itself, and when it
is already at its own edge it runs `pane-nav`, which tries the outer layers in turn:

```
nvim split  →  herdr pane  →  tmux pane  →  Rex pane
```

- **Rex** (`rex/keys.lua`): if the focused terminal runs Neovim, herdr, tmux, fzf or ssh, the
  key goes in. Otherwise Rex moves its own pane focus.
- **herdr** (`herdr/`, a herdr plugin): Neovim and fzf get the key. Otherwise `pane-nav` moves
  herdr's focus, or an outer layer's at herdr's edge.
- **tmux** (`tmux/pane-nav.tmux`): the vim-tmux-navigator bindings, plus `pane-nav` at the edge.
- **Neovim** (`nvim/`): `wincmd`, plus `pane-nav` at the edge of the layout.

`pane-nav` knows which layers it is in from `HERDR_PANE_ID`, `TMUX` and `REX_BLOCK`. It moves
Rex panes only from inside a Rex terminal, so a herdr or tmux started in another terminal
never moves a Rex window in the background. It never starts a Rex server.

## Install with Nix (home-manager)

```nix
{
  inputs.pane-nav = {
    url = "github:t0m0h1de/pane-nav";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # in your home-manager modules:
  #   pane-nav.homeManagerModules.default
}
```

```nix
programs.pane-nav = {
  enable = true;
  # tmux.enable defaults to programs.tmux.enable.
  # rex.enable defaults to programs.rex.enable, when Rex's home-manager module is imported.
  herdr.enable = true; # links the herdr plugin on activation
};
```

Then:

- **herdr**: bind the plugin actions in `~/.config/herdr/config.toml`:

  ```toml
  [[keys.command]]
  key = "ctrl+h"
  type = "plugin_action"
  command = "pane-nav.left"
  # ... and ctrl+j = pane-nav.down, ctrl+k = pane-nav.up, ctrl+l = pane-nav.right
  ```

- **Neovim**: add `pane-nav.packages.${system}.pane-nav-nvim` to your plugins and call

  ```lua
  require("pane-nav").setup({ cmd = "pane-nav" })
  ```

## Install without Nix

`pane-nav` needs bash and jq. Clone the repository somewhere and:

- put `bin/pane-nav` on your `PATH` (it finds `rex/edge.lua` next to itself),
- **Rex**: append `rex/keys.lua` to `~/.config/rex/init.lua` and run `rex config reload`,
- **herdr**: `herdr plugin link /path/to/pane-nav/herdr`, then bind the keys as above,
- **tmux**: copy `tmux/pane-nav.tmux`, replace `@PANE_NAV@` with the path to `pane-nav`, and
  `source-file` it after your other bindings,
- **Neovim**: add `nvim/` to your runtime path and call `require("pane-nav").setup()`.

## Options

| Variable | Default | Meaning |
|---|---|---|
| `PANE_NAV_HERDR_PASSTHROUGH_RE` | `fzf` | Programs (an ERE on the lower-cased process name) that get Ctrl+h/j/k/l in herdr besides Vim |

## Limits

- From a plain `ssh` session, pane-nav can't move the Rex pane on your own machine: the remote
  side has no way to reach it. Inside a Rex remote session (a session on the remote host's Rex
  server), it works, because herdr or tmux and Rex run on the same machine.
- If two Rex sessions both have herdr (or tmux) in their focused pane, a call from that herdr's
  edge moves the one whose pane started the herdr server, or the first one found.
- In Rex, a function bound to a key may run for 5 seconds. pane-nav needs about 0.1 s.

## Credits

`herdr/navigate.sh` is based on
[vim-herdr-navigation](https://github.com/paulbkim-dev/vim-herdr-navigation) by Paul B. Kim (MIT).
The tmux bindings follow [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator).

## License

MIT
