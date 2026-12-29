-- Tokyo Night for nvim-markdown-viewer. https://github.com/folke/tokyonight.nvim
-- dark is Night, light is Day.
--
-- Source:  tokyonight.nvim by folke
--          https://github.com/folke/tokyonight.nvim
-- License: Apache-2.0
--          https://github.com/folke/tokyonight.nvim/blob/HEAD/LICENSE
--
-- Copyright Folke Lemaitre (folke)
--
-- Licensed under the Apache License, Version 2.0 (the "License");
-- you may not use this file except in compliance with the License.
-- You may obtain a copy of the License at
--
--     http://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.
return {
  dark = {
    text = '#c0caf5', -- fg
    muted = '#565f89', -- comment
    background = '#1a1b26', -- bg
    border = '#3b4261', -- fg_gutter
    error = '#db4b4b', -- red1
    warning = '#e0af68', -- yellow
    success = '#9ece6a', -- green
    info = '#7aa2f7', -- blue

    comment = '#565f89', -- comment
    keyword = '#bb9af7', -- magenta
    ['function'] = '#7aa2f7', -- blue
    variable = '#f7768e', -- red
    string = '#9ece6a', -- green
    number = '#ff9e64', -- orange
    type = '#2ac3de', -- blue1
    operator = '#89ddff', -- blue5
    punctuation = '#a9b1d6', -- fg_dark

    md_text = '#c0caf5', -- fg
    md_heading = '#7aa2f7', -- blue
    md_link = '#73daca', -- green1
    md_link_text = '#7dcfff', -- cyan
    md_code = '#9ece6a', -- green
    md_block_quote = '#a9b1d6', -- fg_dark
    md_emphasis = '#e0af68', -- yellow
    md_strong = '#ff9e64', -- orange
    md_list_item = '#89ddff', -- blue5

    diff_added = '#1abc9c', -- teal
    diff_removed = '#db4b4b', -- red1
    diff_context = '#7aa2f7', -- blue
  },
  light = {
    text = '#3760bf', -- fg
    muted = '#848cb5', -- comment
    background = '#e1e2e7', -- bg
    border = '#a8aecb', -- fg_gutter
    error = '#c64343', -- red1
    warning = '#8c6c3e', -- yellow
    success = '#587539', -- green
    info = '#2e7de9', -- blue

    comment = '#848cb5', -- comment
    keyword = '#9854f1', -- magenta
    ['function'] = '#2e7de9', -- blue
    variable = '#f52a65', -- red
    string = '#587539', -- green
    number = '#b15c00', -- orange
    type = '#188092', -- blue1
    operator = '#006a83', -- blue5
    punctuation = '#6172b0', -- fg_dark

    md_text = '#3760bf', -- fg
    md_heading = '#2e7de9', -- blue
    md_link = '#387068', -- green1
    md_link_text = '#007197', -- cyan
    md_code = '#587539', -- green
    md_block_quote = '#6172b0', -- fg_dark
    md_emphasis = '#8c6c3e', -- yellow
    md_strong = '#b15c00', -- orange
    md_list_item = '#006a83', -- blue5

    diff_added = '#118c74', -- teal
    diff_removed = '#c64343', -- red1
    diff_context = '#2e7de9', -- blue
  },
}
