# nvim-markdown-viewer

![Demo](demo.png)

A rendered Markdown view for Neovim: clean typography, drawn tables and highlighted code, in the buffer you are editing.

- Headings, bold, italic, inline code, links, lists, task lists and block quotes in color, with the markup hidden
- Links shown as their label only, and clickable
- Tables drawn as a grid that fills the window, or the width up to `'colorcolumn'` if you set one, with long cells wrapped inside their column
- Horizontal rules drawn across the same width, and text wrapped at it
- Wrapped list items indented under their text
- Fenced code blocks without their fences, syntax highlighted
- Ready-made themes, each dark and light and picked to match your colorscheme, or the colors of your own colorscheme
- Per window: edit the source on one side with a live rendered preview on the other
- The source comes back, still colored, in the window you are inserting in

The view renders in place: the buffer stays your file and stays editable.

## Requirements

- Neovim 0.11 or newer
- A terminal with true color
- Tree-sitter parsers for the languages you want highlighted inside code blocks. Neovim bundles Markdown, Lua, C, Vim script and a few others; [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) installs the rest.

## Install

With lazy.nvim:

```lua
{
  'tuunit/nvim-markdown-viewer',
  ft = 'markdown',
  opts = { auto = true },
}
```

## Use

| Command | Effect |
| --- | --- |
| `:MarkdownView` | Toggle the view in the current window |
| `:MarkdownView on` / `off` | Turn it on or off in the current window |
| `:MarkdownView theme NAME` | Switch the theme for this session |
| `:MarkdownView split` | Keep the source here and open a rendered preview to the right |

The view is per window. The same file can be rendered in one window and shown as source in another, and the preview updates as you type. Turning the view off in the last window that shows it hands the buffer back to Neovim's normal highlighting.

From Lua, with `local viewer = require('markdown-viewer')`:

- `viewer.toggle(win)`, `viewer.enable_win(win)`, `viewer.disable_win(win)` and `viewer.split()` act on one window.
- `viewer.enable(buf)` and `viewer.disable(buf)` act on every window of a buffer.
- `viewer.set_theme(name)` switches the theme and `viewer.themes()` lists them.
- `viewer.is_view(win)` and `viewer.is_enabled(buf)` report the state.

## Links

A link shows its label; the target is hidden.

- **Ctrl+click** opens the link from inside Neovim. Web addresses and non-Markdown files go to the system opener, Markdown files open in Neovim, and `#anchor` links jump to the heading.
- **Cmd+click** is handled by your terminal, not Neovim: labels are emitted as terminal hyperlinks (OSC 8), which iTerm2, Ghostty, kitty and WezTerm open on Cmd+click. Terminal.app does not support them.
- `gx` on a link opens it too.

Links inside tables show their label but are not clickable.

## Configure

`setup()` is optional. These are the defaults:

```lua
require('markdown-viewer').setup({
  -- Enable the view for every Markdown buffer.
  auto = false,
  -- Where colors come from:
  --   'auto':        the theme that matches your Neovim colorscheme, else 'opencode'
  --   a theme name:  'catppuccin', 'dracula', 'gruvbox', 'nord', 'opencode', 'rose-pine',
  --                  'solarized', 'tokyo-night', or one of your own
  --   'colorscheme': your Neovim colorscheme's tree-sitter groups
  theme = 'auto',
  -- Paint the theme's page background. false keeps your own background.
  background = true,
  -- Show the source (colored, markers visible) in the window you are inserting in.
  raw_in_insert = true,
  -- The widest the content may get: text wraps here, tables and rules stop here. It never
  -- exceeds the window either way.
  --   'colorcolumn': stop before the window's 'colorcolumn', if one is set
  --   a number:      that many columns
  --   false:         the full window
  max_width = 'colorcolumn',
  -- Stretch tables to the available width.
  table = { fill = true },
  -- Clicks that open the link under the mouse. Cmd+click only reaches Neovim in GUIs; in a
  -- terminal the terminal itself opens the link.
  open_link_keys = { '<C-LeftMouse>', '<D-LeftMouse>' },
  -- Window options while the view is on; the previous values come back when it goes off.
  win_options = {
    conceallevel = 2,
    concealcursor = 'nvc',
    wrap = true,
    linebreak = true,
    breakindent = true,
    showbreak = 'NONE', -- no 'showbreak' marker on rows the view wraps
  },
  -- Palette overrides per 'background'.
  colors = {
    -- dark = { md_heading = '#ff9e64' },
  },
})
```

## Themes

By default (`theme = 'auto'`) the view uses the theme that matches your Neovim colorscheme, and `opencode` when there is none. Variants count as their family: `tokyonight-storm` gets `tokyo-night`, `catppuccin-latte` gets `catppuccin`. The view follows when you switch colorschemes.

To pick one yourself, set `theme` to one of these names. Each has a dark and a light variant, picked by `'background'`:

| Name | Dark | Light | Source | License |
|:--|:--|:--|:--|:--|
| [`opencode`](lua/markdown-viewer/themes/opencode.lua) | the default | the same | [opencode](https://github.com/anomalyco/opencode) | [MIT](https://github.com/anomalyco/opencode/blob/HEAD/LICENSE) |
| [`gruvbox`](lua/markdown-viewer/themes/gruvbox.lua) | Gruvbox dark | Gruvbox light | [Gruvbox](https://github.com/morhetz/gruvbox) | [MIT](https://github.com/morhetz/gruvbox#license) |
| [`catppuccin`](lua/markdown-viewer/themes/catppuccin.lua) | Mocha | Latte | [Catppuccin](https://github.com/catppuccin/catppuccin) | [MIT](https://github.com/catppuccin/catppuccin/blob/HEAD/LICENSE) |
| [`tokyo-night`](lua/markdown-viewer/themes/tokyo-night.lua) | Night | Day | [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) | [Apache-2.0](https://github.com/folke/tokyonight.nvim/blob/HEAD/LICENSE) |
| [`nord`](lua/markdown-viewer/themes/nord.lua) | Nord | unofficial, Nord has no light palette | [Nord](https://github.com/nordtheme/nord) | [MIT](https://github.com/nordtheme/nord/blob/HEAD/license) |
| [`dracula`](lua/markdown-viewer/themes/dracula.lua) | Dracula | Alucard | [Dracula](https://github.com/dracula/dracula-theme) | [MIT](https://github.com/dracula/dracula-theme/blob/HEAD/LICENSE) |
| [`rose-pine`](lua/markdown-viewer/themes/rose-pine.lua) | Rosé Pine | Dawn | [Rosé Pine](https://github.com/rose-pine/rose-pine-theme) | [MIT](https://github.com/rose-pine/rose-pine-theme/blob/HEAD/LICENSE) |
| [`solarized`](lua/markdown-viewer/themes/solarized.lua) | Solarized dark | Solarized light | [Solarized](https://github.com/altercation/solarized) | [MIT](https://github.com/altercation/solarized/blob/HEAD/LICENSE) |

The palettes belong to their authors. Each theme file carries the license text of its source at the top. They are the same palettes [squint](https://github.com/tuunit/squint#themes) ships.

```lua
require('markdown-viewer').setup({
  theme = 'gruvbox',
  -- Optional: change single colors on top of the theme.
  colors = {
    dark = { md_heading = '#ff9e64' },
    light = { md_heading = '#b15c00' },
  },
})
```

`:MarkdownView theme gruvbox` tries one without touching your config, and `:MarkdownView theme auto` goes back to matching. `'builtin'` is another name for `'opencode'`.

**Change single colors** with `colors`, on top of whichever theme is in use. The names are those in [`opencode.lua`](lua/markdown-viewer/themes/opencode.lua).

**Add your own theme** by copying one of the files to `lua/markdown-viewer/themes/NAME.lua` in your Neovim config directory. Colors it leaves out come from the default theme; `diff_*_bg` are derived from its `background` instead.

A theme's page background is painted unless you set `background = false`. Scopes map to highlight groups named `@mdview.<scope>`, for example `@mdview.markup.heading.1` or `@mdview.keyword`.

**`theme = 'colorscheme'`** uses whatever your Neovim colorscheme defines. Text and code are highlighted with the standard tree-sitter groups (`@markup.heading.1.markdown`, `@markup.strong`, `@keyword.lua`, ...), so the view matches the rest of your editor and follows `:colorscheme` changes. Your window background is kept.

Either way the table frame and rules use `MdViewBorder` and `MdViewRule`. With `theme = 'colorscheme'` they link to `Comment`.

## Limits

- A table with too many columns for the window (each needs about five characters) still overflows.
- With `wrap = false` in `win_options`, wide tables are not wrapped either.

## Related

[squint](https://github.com/tuunit/squint) applies the same rendering rules and palettes in the terminal: `squint README.md` prints or pages a rendered file. See its [README](https://github.com/tuunit/squint/blob/main/README.md).

## Acknowledgements

Inspired by the Markdown renderer in [opencode](https://github.com/anomalyco/opencode) (MIT), which the default theme and highlight queries are adapted from. The queries derive from nvim-treesitter (Apache-2.0) and tree-sitter-markdown.
