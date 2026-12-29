-- Colors for the view. Three sources:
--   'auto'         the theme named like the active Neovim colorscheme, else the default
--   a theme name   the dark and light palettes in lua/markdown-viewer/themes/<name>.lua,
--                  from this plugin or anywhere else on the 'runtimepath'
--   'colorscheme'  the active Neovim colorscheme's tree-sitter groups
local M = {}

local MODULE = 'markdown-viewer.themes.'
local DEFAULT = 'opencode' -- also what 'builtin' stands for

-- Colorscheme names that differ from the theme's.
local ALIASES = { tokyonight = 'tokyo-night', neosolarized = 'solarized' }

--- The names `theme` can have, sorted.
function M.names()
  local found = { auto = true, builtin = true, colorscheme = true }
  for _, path in ipairs(vim.api.nvim_get_runtime_file('lua/markdown-viewer/themes/*.lua', true)) do
    found[vim.fn.fnamemodify(path, ':t:r')] = true
  end
  local names = vim.tbl_keys(found)
  table.sort(names)
  return names
end

-- The theme for the active colorscheme. Variants count: 'tokyonight-storm' and
-- 'solarized8_high' match, but 'nordic' is not 'nord'. The longest name wins.
local function detect()
  local scheme = (vim.g.colors_name or ''):lower()
  local bases = vim.deepcopy(ALIASES)
  for _, name in ipairs(M.names()) do
    bases[name:lower()] = name
  end
  bases.auto, bases.builtin, bases.colorscheme = nil, nil, nil
  local best, length = DEFAULT, 0
  for base, name in pairs(bases) do
    if #base > length and vim.startswith(scheme, base) and not scheme:sub(#base + 1):match('^%a') then
      best, length = name, #base
    end
  end
  return best
end

-- The dark and light palettes of a theme, or nil and what is wrong.
local function load(name)
  if name == 'auto' then
    name = detect()
  elseif name == 'builtin' then
    name = DEFAULT
  end
  if type(name) ~= 'string' or not vim.tbl_contains(M.names(), name) then
    return nil, ('unknown theme %s, expected one of: %s'):format(vim.inspect(name), table.concat(M.names(), ', '))
  end
  local ok, palettes = pcall(require, MODULE .. name)
  if not ok or type(palettes) ~= 'table' then
    return nil, ('theme %s does not load: %s'):format(name, ok and 'it returns no table' or palettes)
  end
  return palettes
end

local function valid_color(value)
  return type(value) == 'string' and vim.api.nvim_get_color_by_name(value) >= 0
end

--- What is wrong with the theme settings of `config`, as a list of messages.
function M.problems(config)
  local out = {}
  local palettes = {}
  if config.theme ~= 'colorscheme' then
    local err
    palettes, err = load(config.theme)
    out[#out + 1] = err
  end
  local known = require(MODULE .. DEFAULT).dark
  for where, set in pairs({ theme = palettes or {}, colors = config.colors or {} }) do
    for _, mode in ipairs({ 'dark', 'light' }) do
      for name, value in pairs(set[mode] or {}) do
        if not known[name] then
          out[#out + 1] = ('%s.%s: unknown color %s'):format(where, mode, name)
        elseif not valid_color(value) then
          out[#out + 1] = ('%s.%s.%s: %s is not a color'):format(where, mode, name, vim.inspect(value))
        end
      end
    end
  end
  table.sort(out)
  return out
end

-- `color` at `share` over `base`.
local function blend(color, base, share)
  local a, b = vim.api.nvim_get_color_by_name(color), vim.api.nvim_get_color_by_name(base)
  local out = 0
  for _, unit in ipairs({ 0x10000, 0x100, 1 }) do
    local x, y = math.floor(a / unit) % 256, math.floor(b / unit) % 256
    out = out + math.floor(x * share + y * (1 - share) + 0.5) * unit
  end
  return ('#%06x'):format(out)
end

-- Every color of the configured theme in `mode`: the user's, else the theme's, else the
-- default theme's. Diff backgrounds a theme leaves out are tints of its page.
local function palette(config, mode)
  local own = (load(config.theme) or {})[mode]
  local out = {}
  for _, set in ipairs({ require(MODULE .. DEFAULT)[mode], own or {}, (config.colors or {})[mode] or {} }) do
    for name, value in pairs(set) do
      if valid_color(value) then
        out[name] = value
      end
    end
  end
  if own then
    local overrides = (config.colors or {})[mode] or {}
    for name, share in pairs({ diff_added = 0.15, diff_removed = 0.15, diff_context = 0.06 }) do
      local bg = name .. '_bg'
      if not valid_color(own[bg]) and not valid_color(overrides[bg]) then
        out[bg] = blend(out[name], out.background, share)
      end
    end
  end
  return out
end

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
  local pal = palette(config, mode)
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
