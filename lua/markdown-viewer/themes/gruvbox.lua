-- Gruvbox for nvim-markdown-viewer. https://github.com/morhetz/gruvbox
-- dark and light are its dark and light modes.
--
-- Source:  Gruvbox
--          https://github.com/morhetz/gruvbox
-- License: MIT
--          https://github.com/morhetz/gruvbox#license
--
-- Upstream ships no license file: its README and package.json declare MIT/X11,
-- with Pavel Pertsev (morhetz) as author. The standard MIT text follows.
--
-- MIT License
--
-- Copyright (c) Pavel Pertsev (morhetz)
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in all
-- copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
-- SOFTWARE.
return {
  dark = {
    text = '#ebdbb2', -- fg
    muted = '#928374', -- gray
    background = '#282828', -- bg
    border = '#665c54', -- bg3
    error = '#fb4934', -- red
    warning = '#fe8019', -- orange
    success = '#b8bb26', -- green
    info = '#83a598', -- blue

    comment = '#928374', -- gray
    keyword = '#fb4934', -- red
    ['function'] = '#8ec07c', -- aqua
    variable = '#83a598', -- blue
    string = '#b8bb26', -- green
    number = '#d3869b', -- purple
    type = '#fabd2f', -- yellow
    operator = '#fe8019', -- orange
    punctuation = '#a89984', -- fg4

    md_text = '#ebdbb2', -- fg
    md_heading = '#fabd2f', -- yellow
    md_link = '#83a598', -- blue
    md_link_text = '#8ec07c', -- aqua
    md_code = '#b8bb26', -- green
    md_block_quote = '#a89984', -- fg4
    md_emphasis = '#d3869b', -- purple
    md_strong = '#fe8019', -- orange
    md_list_item = '#fb4934', -- red

    diff_added = '#b8bb26', -- green
    diff_removed = '#fb4934', -- red
    diff_context = '#83a598', -- blue
  },
  light = {
    text = '#3c3836', -- fg
    muted = '#928374', -- gray
    background = '#fbf1c7', -- bg
    border = '#bdae93', -- bg3
    error = '#9d0006', -- red
    warning = '#af3a03', -- orange
    success = '#79740e', -- green
    info = '#076678', -- blue

    comment = '#928374', -- gray
    keyword = '#9d0006', -- red
    ['function'] = '#427b58', -- aqua
    variable = '#076678', -- blue
    string = '#79740e', -- green
    number = '#8f3f71', -- purple
    type = '#b57614', -- yellow
    operator = '#af3a03', -- orange
    punctuation = '#7c6f64', -- fg4

    md_text = '#3c3836', -- fg
    md_heading = '#b57614', -- yellow
    md_link = '#076678', -- blue
    md_link_text = '#427b58', -- aqua
    md_code = '#79740e', -- green
    md_block_quote = '#7c6f64', -- fg4
    md_emphasis = '#8f3f71', -- purple
    md_strong = '#af3a03', -- orange
    md_list_item = '#9d0006', -- red

    diff_added = '#79740e', -- green
    diff_removed = '#9d0006', -- red
    diff_context = '#076678', -- blue
  },
}
