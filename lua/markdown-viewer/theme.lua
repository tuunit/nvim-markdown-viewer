-- Colors for the view. Two sources:
--   'builtin'      the plugin's own dark and light palettes below
--   'colorscheme'  the active Neovim colorscheme's tree-sitter groups
local M = {}

M.palettes = {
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

-- { scopes, foreground token, attributes }. `bg` names a palette token.
local rules = {
  { 'default', 'text' },
  { 'comment comment.documentation', 'comment', { italic = true } },
  { 'string symbol character.special character', 'string' },
  { 'number boolean constant float', 'number' },
  { 'keyword.return keyword.conditional keyword.repeat keyword.coroutine', 'keyword', { italic = true } },
  { 'keyword.type', 'type', { bold = true, italic = true } },
  { 'keyword.function function.method', 'function' },
  { 'keyword', 'keyword', { italic = true } },
  { 'keyword.import string.escape string.regexp tag.attribute keyword.export', 'keyword' },
  { 'operator keyword.operator punctuation.delimiter keyword.conditional.ternary', 'operator' },
  { 'variable variable.parameter function.method.call function.call property parameter field', 'variable' },
  { 'variable.member function constructor', 'function' },
  { 'type module class namespace', 'type' },
  { 'type.definition', 'type', { bold = true } },
  { 'punctuation punctuation.bracket', 'punctuation' },
  { 'variable.builtin type.builtin function.builtin module.builtin constant.builtin variable.super', 'error' },
  { 'keyword.directive keyword.modifier keyword.exception', 'keyword', { italic = true } },
  { 'punctuation.special tag.delimiter', 'operator' },
  { 'markup.heading', 'md_heading', { bold = true } },
  { 'markup.heading.1', 'md_heading', { bold = true, underline = true } },
  { 'markup.bold markup.strong', 'md_strong', { bold = true } },
  { 'markup.italic', 'md_emphasis', { italic = true } },
  { 'markup.list', 'md_list_item' },
  { 'markup.quote', 'md_block_quote', { italic = true } },
  { 'markup.raw markup.raw.block', 'md_code' },
  { 'markup.raw.inline', 'md_code', { bg = 'background' } },
  { 'markup.link markup.link.url string.special string.special.url', 'md_link', { underline = true } },
  { 'markup.link.label', 'md_link_text', { underline = true } },
  { 'label', 'md_link_text' },
  { 'markup.underline', 'text', { underline = true } },
  { 'comment.error', 'error', { italic = true, bold = true } },
  { 'comment.warning', 'warning', { italic = true, bold = true } },
  { 'comment.todo comment.note', 'info', { italic = true, bold = true } },
  { 'attribute annotation', 'warning' },
  { 'tag', 'error' },
  { 'markup.strikethrough markup.list.unchecked debug', 'muted' },
  { 'markup.list.checked', 'success' },
  { 'diff.plus', 'diff_added', { bg = 'diff_added_bg' } },
  { 'diff.minus', 'diff_removed', { bg = 'diff_removed_bg' } },
  { 'diff.delta', 'diff_context', { bg = 'diff_context_bg' } },
  { 'error', 'error', { bold = true } },
  { 'warning', 'warning', { bold = true } },
  { 'info', 'info' },
}

local PREFIX = '@mdview.'
local defined, resolved = {}, {}
local follow = false

--- (Re)defines every highlight group for the configured theme and the current 'background'.
function M.apply(config)
  resolved = {}
  follow = config.theme == 'colorscheme'
  if follow then
    -- Text and code use the colorscheme's own groups (see resolve); only the drawn parts
    -- need a home. WinSeparator is often too close to the background to read as a frame.
    vim.api.nvim_set_hl(0, 'MdViewNormal', { link = 'Normal' })
    vim.api.nvim_set_hl(0, 'MdViewConceal', { link = 'Normal' })
    vim.api.nvim_set_hl(0, 'MdViewBorder', { link = 'Comment' })
    vim.api.nvim_set_hl(0, 'MdViewRule', { link = 'Comment' })
    return
  end
  local mode = vim.o.background == 'light' and 'light' or 'dark'
  local pal = vim.tbl_extend('force', M.palettes[mode], (config.colors or {})[mode] or {})
  local page = config.background and pal.background or nil
  for _, rule in ipairs(rules) do
    local attrs = vim.deepcopy(rule[3] or {})
    attrs.fg = pal[rule[2]]
    if attrs.bg then
      attrs.bg = config.background and pal[attrs.bg] or nil
    end
    for scope in rule[1]:gmatch('%S+') do
      defined[scope] = true
      vim.api.nvim_set_hl(0, PREFIX .. scope, attrs)
    end
  end
  vim.api.nvim_set_hl(0, 'MdViewNormal', { fg = pal.md_text, bg = page })
  vim.api.nvim_set_hl(0, 'MdViewConceal', { fg = pal.md_text })
  vim.api.nvim_set_hl(0, 'MdViewBorder', { fg = pal.border })
  vim.api.nvim_set_hl(0, 'MdViewRule', { fg = pal.md_text })
end

--- The group for a tree-sitter capture of `lang`. With the colorscheme theme that is
--- Neovim's own `@capture.lang`, which falls back to shorter scopes by itself. Otherwise
--- the longest scope prefix that has a rule (`keyword.return` -> `keyword`), or nil.
function M.resolve(capture, lang)
  if follow then
    return '@' .. capture .. '.' .. lang
  end
  local hit = resolved[capture]
  if hit ~= nil then
    return hit or nil
  end
  local scope = capture
  while scope and not defined[scope] do
    scope = scope:match('^(.*)%.[^.]*$')
  end
  resolved[capture] = scope and (PREFIX .. scope) or false
  return resolved[capture] or nil
end

return M
