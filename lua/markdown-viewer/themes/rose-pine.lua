-- Rosé Pine for nvim-markdown-viewer. https://rosepinetheme.com/palette
-- dark is Rosé Pine, light is Dawn.
--
-- Source:  Rosé Pine
--          https://github.com/rose-pine/rose-pine-theme
-- License: MIT
--          https://github.com/rose-pine/rose-pine-theme/blob/HEAD/LICENSE
--
-- MIT License
--
-- Copyright (c) 2023 Rosé Pine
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
    text = '#e0def4', -- text
    muted = '#6e6a86', -- muted
    background = '#191724', -- base
    border = '#524f67', -- highlight_high
    error = '#eb6f92', -- love
    warning = '#f6c177', -- gold
    success = '#9ccfd8', -- foam
    info = '#31748f', -- pine

    comment = '#6e6a86', -- muted
    keyword = '#31748f', -- pine
    ['function'] = '#ebbcba', -- rose
    variable = '#e0def4', -- text
    string = '#f6c177', -- gold
    number = '#ebbcba', -- rose
    type = '#9ccfd8', -- foam
    operator = '#908caa', -- subtle
    punctuation = '#908caa', -- subtle

    md_text = '#e0def4', -- text
    md_heading = '#c4a7e7', -- iris
    md_link = '#c4a7e7', -- iris
    md_link_text = '#9ccfd8', -- foam
    md_code = '#f6c177', -- gold
    md_block_quote = '#908caa', -- subtle
    md_emphasis = '#ebbcba', -- rose
    md_strong = '#eb6f92', -- love
    md_list_item = '#31748f', -- pine

    diff_added = '#9ccfd8', -- foam
    diff_removed = '#eb6f92', -- love
    diff_context = '#31748f', -- pine
  },
  light = {
    text = '#464261', -- text
    muted = '#9893a5', -- muted
    background = '#faf4ed', -- base
    border = '#cecacd', -- highlight_high
    error = '#b4637a', -- love
    warning = '#ea9d34', -- gold
    success = '#56949f', -- foam
    info = '#286983', -- pine

    comment = '#9893a5', -- muted
    keyword = '#286983', -- pine
    ['function'] = '#d7827e', -- rose
    variable = '#464261', -- text
    string = '#ea9d34', -- gold
    number = '#d7827e', -- rose
    type = '#56949f', -- foam
    operator = '#797593', -- subtle
    punctuation = '#797593', -- subtle

    md_text = '#464261', -- text
    md_heading = '#907aa9', -- iris
    md_link = '#907aa9', -- iris
    md_link_text = '#56949f', -- foam
    md_code = '#ea9d34', -- gold
    md_block_quote = '#797593', -- subtle
    md_emphasis = '#d7827e', -- rose
    md_strong = '#b4637a', -- love
    md_list_item = '#286983', -- pine

    diff_added = '#56949f', -- foam
    diff_removed = '#b4637a', -- love
    diff_context = '#286983', -- pine
  },
}
