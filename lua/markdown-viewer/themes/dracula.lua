-- Dracula for nvim-markdown-viewer. https://draculatheme.com/spec
-- dark is Dracula, light is Alucard.
--
-- Source:  Dracula
--          https://github.com/dracula/dracula-theme
-- License: MIT
--          https://github.com/dracula/dracula-theme/blob/HEAD/LICENSE
--
-- The MIT License (MIT)
--
-- Copyright (c) 2023 Dracula Theme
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
    text = '#f8f8f2', -- fg
    muted = '#6272a4', -- comment
    background = '#282a36', -- background
    border = '#44475a', -- selection
    error = '#ff5555', -- red
    warning = '#ffb86c', -- orange
    success = '#50fa7b', -- green
    info = '#8be9fd', -- cyan

    comment = '#6272a4', -- comment
    keyword = '#ff79c6', -- pink
    ['function'] = '#50fa7b', -- green
    variable = '#ffb86c', -- orange
    string = '#f1fa8c', -- yellow
    number = '#bd93f9', -- purple
    type = '#8be9fd', -- cyan
    operator = '#ff79c6', -- pink
    punctuation = '#f8f8f2', -- fg

    md_text = '#f8f8f2', -- fg
    md_heading = '#bd93f9', -- purple
    md_link = '#8be9fd', -- cyan
    md_link_text = '#ff79c6', -- pink
    md_code = '#50fa7b', -- green
    md_block_quote = '#f1fa8c', -- yellow
    md_emphasis = '#f1fa8c', -- yellow
    md_strong = '#ffb86c', -- orange
    md_list_item = '#8be9fd', -- cyan

    diff_added = '#50fa7b', -- green
    diff_removed = '#ff5555', -- red
    diff_context = '#6272a4', -- comment
  },
  light = {
    text = '#1f1f1f', -- fg
    muted = '#6c664b', -- comment
    background = '#fffbeb', -- background
    border = '#cfcfde', -- selection
    error = '#cb3a2a', -- red
    warning = '#a34d14', -- orange
    success = '#14710a', -- green
    info = '#036a96', -- cyan

    comment = '#6c664b', -- comment
    keyword = '#a3144d', -- pink
    ['function'] = '#14710a', -- green
    variable = '#a34d14', -- orange
    string = '#846e15', -- yellow
    number = '#644ac9', -- purple
    type = '#036a96', -- cyan
    operator = '#a3144d', -- pink
    punctuation = '#1f1f1f', -- fg

    md_text = '#1f1f1f', -- fg
    md_heading = '#644ac9', -- purple
    md_link = '#036a96', -- cyan
    md_link_text = '#a3144d', -- pink
    md_code = '#14710a', -- green
    md_block_quote = '#846e15', -- yellow
    md_emphasis = '#846e15', -- yellow
    md_strong = '#a34d14', -- orange
    md_list_item = '#036a96', -- cyan

    diff_added = '#14710a', -- green
    diff_removed = '#cb3a2a', -- red
    diff_context = '#6c664b', -- comment
  },
}
