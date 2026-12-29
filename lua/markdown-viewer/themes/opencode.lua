-- The opencode palette for nvim-markdown-viewer. https://github.com/anomalyco/opencode
-- These are the default colors, and a starting point
-- for a theme of your own.
--
-- Source:  opencode
--          https://github.com/anomalyco/opencode
-- License: MIT
--          https://github.com/anomalyco/opencode/blob/HEAD/LICENSE
--
-- MIT License
--
-- Copyright (c) 2025 opencode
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
    text = '#ffffff',
    muted = '#808080',
    background = '#080808',
    border = '#484848',
    error = '#ef6c6c',
    warning = '#f5a742',
    success = '#9ee77a',
    info = '#7699fe',

    comment = '#808080',
    keyword = '#9d7cd8',
    ['function'] = '#fab283',
    variable = '#e06c75',
    string = '#7fd88f',
    number = '#f5a742',
    type = '#e5c07b',
    operator = '#56b6c2',
    punctuation = '#eeeeee',

    md_text = '#eeeeee',
    md_heading = '#9d7cd8',
    md_link = '#fab283',
    md_link_text = '#56b6c2',
    md_code = '#7fd88f',
    md_block_quote = '#e5c07b',
    md_emphasis = '#e5c07b',
    md_strong = '#f5a742',
    md_list_item = '#fab283',

    diff_added = '#4fd6be',
    diff_added_bg = '#20303b',
    diff_removed = '#c53b53',
    diff_removed_bg = '#37222c',
    diff_context = '#828bb8',
    diff_context_bg = '#141414',
  },
  light = {
    text = '#101010',
    muted = '#808080',
    background = '#ffffff',
    border = '#b8b8b8',
    error = '#ec6262',
    warning = '#d68c27',
    success = '#62ec62',
    info = '#6c8ffe',

    comment = '#8a8a8a',
    keyword = '#d68c27',
    ['function'] = '#3b7dd8',
    variable = '#d1383d',
    string = '#3d9a57',
    number = '#d68c27',
    type = '#b0851f',
    operator = '#318795',
    punctuation = '#1a1a1a',

    md_text = '#1a1a1a',
    md_heading = '#d68c27',
    md_link = '#3b7dd8',
    md_link_text = '#318795',
    md_code = '#3d9a57',
    md_block_quote = '#b0851f',
    md_emphasis = '#b0851f',
    md_strong = '#d68c27',
    md_list_item = '#3b7dd8',

    diff_added = '#1e725c',
    diff_added_bg = '#d5e5d5',
    diff_removed = '#c53b53',
    diff_removed_bg = '#f7d8db',
    diff_context = '#7086b5',
    diff_context_bg = '#f2f2f2',
  },
}
