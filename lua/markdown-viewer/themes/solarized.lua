-- Solarized for nvim-markdown-viewer. https://ethanschoonover.com/solarized
-- dark and light are its dark and light modes.
--
-- Source:  Solarized
--          https://github.com/altercation/solarized
-- License: MIT
--          https://github.com/altercation/solarized/blob/HEAD/LICENSE
--
-- Copyright (c) 2011 Ethan Schoonover
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in
-- all copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
-- THE SOFTWARE.
return {
  dark = {
    text = '#93a1a1', -- emphasis
    muted = '#586e75', -- secondary
    background = '#002b36', -- base03
    border = '#586e75', -- rule
    error = '#dc322f', -- red
    warning = '#b58900', -- yellow
    success = '#859900', -- green
    info = '#268bd2', -- blue

    comment = '#586e75', -- secondary
    keyword = '#859900', -- green
    ['function'] = '#268bd2', -- blue
    variable = '#839496', -- body
    string = '#2aa198', -- cyan
    number = '#d33682', -- magenta
    type = '#b58900', -- yellow
    operator = '#859900', -- green
    punctuation = '#839496', -- body

    md_text = '#839496', -- body
    md_heading = '#cb4b16', -- orange
    md_link = '#6c71c4', -- violet
    md_link_text = '#268bd2', -- blue
    md_code = '#2aa198', -- cyan
    md_block_quote = '#93a1a1', -- emphasis
    md_emphasis = '#b58900', -- yellow
    md_strong = '#d33682', -- magenta
    md_list_item = '#268bd2', -- blue

    diff_added = '#859900', -- green
    diff_removed = '#dc322f', -- red
    diff_context = '#268bd2', -- blue
  },
  light = {
    text = '#586e75', -- emphasis
    muted = '#93a1a1', -- secondary
    background = '#fdf6e3', -- base3
    border = '#93a1a1', -- rule
    error = '#dc322f', -- red
    warning = '#b58900', -- yellow
    success = '#859900', -- green
    info = '#268bd2', -- blue

    comment = '#93a1a1', -- secondary
    keyword = '#859900', -- green
    ['function'] = '#268bd2', -- blue
    variable = '#657b83', -- body
    string = '#2aa198', -- cyan
    number = '#d33682', -- magenta
    type = '#b58900', -- yellow
    operator = '#859900', -- green
    punctuation = '#657b83', -- body

    md_text = '#657b83', -- body
    md_heading = '#cb4b16', -- orange
    md_link = '#6c71c4', -- violet
    md_link_text = '#268bd2', -- blue
    md_code = '#2aa198', -- cyan
    md_block_quote = '#586e75', -- emphasis
    md_emphasis = '#b58900', -- yellow
    md_strong = '#d33682', -- magenta
    md_list_item = '#268bd2', -- blue

    diff_added = '#859900', -- green
    diff_removed = '#dc322f', -- red
    diff_context = '#268bd2', -- blue
  },
}
