-- Catppuccin for nvim-markdown-viewer. https://github.com/catppuccin/catppuccin
-- dark is Mocha, light is Latte.
--
-- Source:  Catppuccin
--          https://github.com/catppuccin/catppuccin
-- License: MIT
--          https://github.com/catppuccin/catppuccin/blob/HEAD/LICENSE
--
-- MIT License
--
-- Copyright (c) 2021 Catppuccin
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
    text = '#cdd6f4', -- text
    muted = '#6c7086', -- overlay0
    background = '#1e1e2e', -- base
    border = '#585b70', -- surface2
    error = '#f38ba8', -- red
    warning = '#fab387', -- peach
    success = '#a6e3a1', -- green
    info = '#89b4fa', -- blue

    comment = '#6c7086', -- overlay0
    keyword = '#cba6f7', -- mauve
    ['function'] = '#89b4fa', -- blue
    variable = '#eba0ac', -- maroon
    string = '#a6e3a1', -- green
    number = '#fab387', -- peach
    type = '#f9e2af', -- yellow
    operator = '#89dceb', -- sky
    punctuation = '#9399b2', -- overlay2

    md_text = '#cdd6f4', -- text
    md_heading = '#cba6f7', -- mauve
    md_link = '#89b4fa', -- blue
    md_link_text = '#74c7ec', -- sapphire
    md_code = '#a6e3a1', -- green
    md_block_quote = '#9399b2', -- overlay2
    md_emphasis = '#f9e2af', -- yellow
    md_strong = '#fab387', -- peach
    md_list_item = '#94e2d5', -- teal

    diff_added = '#a6e3a1', -- green
    diff_removed = '#f38ba8', -- red
    diff_context = '#89b4fa', -- blue
  },
  light = {
    text = '#4c4f69', -- text
    muted = '#9ca0b0', -- overlay0
    background = '#eff1f5', -- base
    border = '#acb0be', -- surface2
    error = '#d20f39', -- red
    warning = '#fe640b', -- peach
    success = '#40a02b', -- green
    info = '#1e66f5', -- blue

    comment = '#9ca0b0', -- overlay0
    keyword = '#8839ef', -- mauve
    ['function'] = '#1e66f5', -- blue
    variable = '#e64553', -- maroon
    string = '#40a02b', -- green
    number = '#fe640b', -- peach
    type = '#df8e1d', -- yellow
    operator = '#04a5e5', -- sky
    punctuation = '#7c7f93', -- overlay2

    md_text = '#4c4f69', -- text
    md_heading = '#8839ef', -- mauve
    md_link = '#1e66f5', -- blue
    md_link_text = '#209fb5', -- sapphire
    md_code = '#40a02b', -- green
    md_block_quote = '#7c7f93', -- overlay2
    md_emphasis = '#df8e1d', -- yellow
    md_strong = '#fe640b', -- peach
    md_list_item = '#179299', -- teal

    diff_added = '#40a02b', -- green
    diff_removed = '#d20f39', -- red
    diff_context = '#1e66f5', -- blue
  },
}
