# rex.nvim

Neovim integration for the [Rex](https://www.superlogical.com/rex) terminal.

- **Theme:** the colorscheme follows the active Rex theme, including switches
  between light and dark mode.
- **Navigation:** Cmd+Opt+arrows move between Neovim windows and Rex panes
  as if they were one layout, the same keys Rex uses for panes by default.

## Requirements

- Rex for macOS, with the `rex` CLI on your `PATH`
- Neovim 0.10 or later
- [mini.nvim](https://github.com/nvim-mini/mini.nvim), for the theme

## Installation

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
    "mjrmyr/rex.nvim",
    main = "rex",
    lazy = false,
    priority = 1000,
    dependencies = { "nvim-mini/mini.nvim" },
    opts = {},
}
```

Then run `:RexInstallKeys` once. Rex handles Cmd+Opt+arrows itself, so the
keys only reach Neovim once your Rex config loads the Rex half of this plugin.
The command adds that line to your Rex config (usually
`~/.config/rex/init.lua`, created if needed) and reloads Rex. Run it again if
the plugin's install path changes; it replaces the old line.

To set it up by hand instead, add this to your Rex config and run
`rex config reload`:

```lua
dofile("/path/to/rex.nvim/rex/navigate.lua")
```

Run `:checkhealth rex` to check both halves.

## Configuration

These are the defaults:

```lua
opts = {
    -- Derive the colorscheme from the active Rex theme.
    theme = true,
    -- Keys that move between Neovim windows and Rex panes, or false to disable.
    navigation = { left = "<D-M-Left>", down = "<D-M-Down>", up = "<D-M-Up>", right = "<D-M-Right>" },
}
```

## How it works

**Theme.** Rex doesn't answer the terminal query Neovim uses to detect the
background color. rex.nvim reads the selected light and dark theme from Rex's
settings instead, picks one by the macOS appearance, loads its colors from the
theme catalog in the app and passes them to `mini.base16`. It checks again
whenever Neovim regains focus.

**Navigation.** Cmd+Opt+arrows run the Rex action `nvim_focus` (also in the
command palette as "Focus Pane or Neovim Window"). When the focused pane runs
Neovim, the action sends the key to Neovim, which moves between its windows
and asks Rex to focus the next pane at the edge. Otherwise it focuses the
neighboring pane, like Rex's default.

## Limitations

- The theme catalog lives inside the Rex app, so a Rex update may move it.
  Themes imported into Rex aren't found.
- The light or dark theme is chosen by the macOS appearance, so an appearance
  set only in Rex isn't picked up.
- Theme switches show up when Neovim regains focus.
- Plain Vim, or Neovim over SSH, isn't recognized as Neovim, so the keys just
  switch Rex panes.
- A Cmd+Opt+arrow shortcut set in the Rex app itself overrides the config.
