-- Nord for nvim-markdown-viewer. https://www.nordtheme.com
-- dark is Nord. light is unofficial, since Nord has no light palette: Polar
-- Night shades as text, with the Frost and Aurora colors darkened to stay
-- readable on a Snow Storm background.
--
-- Source:  Nord
--          https://github.com/nordtheme/nord
-- License: MIT
--          https://github.com/nordtheme/nord/blob/HEAD/license
--
-- MIT License (MIT)
--
-- Copyright (c) 2016-present Sven Greb <development@svengreb.de> (https://www.svengreb.de)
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
    text = '#e5e9f0', -- nord5
    muted = '#616e88', -- nord3_bright
    background = '#2e3440', -- nord0
    border = '#4c566a', -- nord3
    error = '#bf616a', -- nord11
    warning = '#ebcb8b', -- nord13
    success = '#a3be8c', -- nord14
    info = '#81a1c1', -- nord9

    comment = '#616e88', -- nord3_bright
    keyword = '#81a1c1', -- nord9
    ['function'] = '#88c0d0', -- nord8
    variable = '#d8dee9', -- nord4
    string = '#a3be8c', -- nord14
    number = '#b48ead', -- nord15
    type = '#8fbcbb', -- nord7
    operator = '#81a1c1', -- nord9
    punctuation = '#d8dee9', -- nord4

    md_text = '#d8dee9', -- nord4
    md_heading = '#88c0d0', -- nord8
    md_link = '#81a1c1', -- nord9
    md_link_text = '#8fbcbb', -- nord7
    md_code = '#a3be8c', -- nord14
    md_block_quote = '#81a1c1', -- nord9
    md_emphasis = '#ebcb8b', -- nord13
    md_strong = '#d08770', -- nord12
    md_list_item = '#88c0d0', -- nord8

    diff_added = '#a3be8c', -- nord14
    diff_removed = '#bf616a', -- nord11
    diff_context = '#5e81ac', -- nord10
  },
  light = {
    text = '#2e3440',
    muted = '#7b88a1',
    background = '#eceff4',
    border = '#b4bccb',
    error = '#bf616a',
    warning = '#b98634',
    success = '#6b8f4c',
    info = '#5e81ac',

    comment = '#7b88a1',
    keyword = '#5e81ac',
    ['function'] = '#3b8ea5',
    variable = '#434c5e',
    string = '#6b8f4c',
    number = '#9a6a8f',
    type = '#4f9190',
    operator = '#5e81ac',
    punctuation = '#4c566a',

    md_text = '#3b4252',
    md_heading = '#3b8ea5',
    md_link = '#5e81ac',
    md_link_text = '#4f9190',
    md_code = '#6b8f4c',
    md_block_quote = '#5e81ac',
    md_emphasis = '#b98634',
    md_strong = '#c0683f',
    md_list_item = '#3b8ea5',

    diff_added = '#6b8f4c',
    diff_removed = '#bf616a',
    diff_context = '#5e81ac',
  },
}
