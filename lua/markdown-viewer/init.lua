local api = vim.api
local theme = require('markdown-viewer.theme')
local render = require('markdown-viewer.render')
local links = require('markdown-viewer.links')

local M = {}

local config = {
  -- Enable the view for every Markdown buffer.
  auto = false,
  -- Where colors come from:
  --   'auto':        the theme that matches your Neovim colorscheme, else 'opencode'
  --   a theme name:  'catppuccin', 'dracula', 'gruvbox', 'nord', 'opencode', 'rose-pine',
  --                  'solarized', 'tokyo-night', or one of your own
  --   'colorscheme': your Neovim colorscheme's tree-sitter groups
  theme = 'auto',
  -- Paint the theme's page background. false keeps your own background.
  background = true,
  -- Show the source (colored, markers visible) in the window you are inserting in.
  raw_in_insert = true,
  -- The widest the content may get: text wraps here, tables and rules stop here. It never
  -- exceeds the window either way.
  --   'colorcolumn': stop before the window's 'colorcolumn', if one is set
  --   a number:      that many columns
  --   false:         the full window
  max_width = 'colorcolumn',
  -- Stretch tables to the available width.
  table = { fill = true },
  -- Clicks that open the link under the mouse. Cmd+click only reaches Neovim in GUIs; in a
  -- terminal the terminal itself opens the link (labels are OSC 8 hyperlinks).
  open_link_keys = { '<C-LeftMouse>', '<D-LeftMouse>' },
  -- Window options while the view is on; the previous values come back when it goes off.
  win_options = {
    conceallevel = 2,
    concealcursor = 'nvc',
    wrap = true,
    linebreak = true,
    breakindent = true,
    -- The view wraps text itself; a 'showbreak' marker on every wrapped row would only
    -- get in the way. 'NONE' switches it off for the window.
    showbreak = 'NONE',
  },
  -- Palette overrides per 'background', e.g. { dark = { md_heading = '#ff0000' } }.
  -- See lua/markdown-viewer/themes/opencode.lua for the token names.
  colors = {},
}

local WINHL = 'Normal:MdViewNormal,NormalNC:MdViewNormal,Conceal:MdViewConceal'
local group = api.nvim_create_augroup('markdown-viewer', { clear = true })
-- Per managed buffer. `default` is whether its windows show the view; `wins` holds the
-- windows that were switched individually.
local state = {}
local ready = false
local last_win = api.nvim_get_current_win()
-- Scoping a namespace to windows is what lets one buffer be rendered in one window and
-- shown as source in another. Without it every window of the buffer shows the view.
local scoped = api.nvim__ns_set ~= nil

local function get(win, name)
  return api.nvim_get_option_value(name, { win = win, scope = 'local' })
end

local function set(win, name, value)
  api.nvim_set_option_value(name, value, { win = win, scope = 'local' })
end

local function resolve(buf)
  return (buf == nil or buf == 0) and api.nvim_get_current_buf() or buf
end

--- Whether `win` shows the rendered view (ignoring insert mode).
local function is_view(win)
  local s = state[api.nvim_win_get_buf(win)]
  if not s then
    return false
  end
  if not scoped or s.wins[win] == nil then
    return s.default
  end
  return s.wins[win]
end

-- Whether `win` shows the rendered layer right now.
local function shows_view(win)
  local s = state[api.nvim_win_get_buf(win)]
  return is_view(win) and s.insert_win ~= win
end

-- The first column 'colorcolumn' marks in `win`, or nil. Entries are absolute ("120") or
-- relative to 'textwidth' ("+1").
local function colorcolumn(win, buf)
  local first
  for item in vim.wo[win].colorcolumn:gmatch('[^,]+') do
    local col = tonumber(item)
    if col and item:match('^[+-]') then
      local tw = vim.bo[buf].textwidth
      col = tw > 0 and tw + col or nil
    end
    if col and col > 0 and (not first or col < first) then
      first = col
    end
  end
  return first
end

-- The width tables, rules and wrapped text get in `win`, and the window's own text width.
local function text_width(win, buf)
  local width = api.nvim_win_get_width(win) - vim.fn.getwininfo(win)[1].textoff
  local limit = config.max_width
  if limit == 'colorcolumn' then
    local col = colorcolumn(win, buf)
    -- Stay left of the marked column rather than drawing over it.
    limit = col and col - 1
  end
  return type(limit) == 'number' and limit > 0 and math.min(width, limit) or width, width
end

local epoch = 0 -- bumped when the theme or settings change, to force a redraw

local function draw(buf)
  local s = state[buf]
  if not s or not api.nvim_buf_is_loaded(buf) then
    return
  end
  local view, raw
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    if shows_view(win) then
      view = view or win
    else
      raw = true
    end
  end
  local width, win_width = 0, 0
  local wrap = { wrap = false }
  if view then
    width, win_width = text_width(view, buf)
    wrap = {
      wrap = vim.wo[view].wrap,
      breakindent = vim.wo[view].breakindent,
      showbreak = vim.wo[view].showbreak == 'NONE' and 0 or vim.fn.strdisplaywidth(vim.wo[view].showbreak),
    }
  end
  -- The view wraps text itself, so Neovim must not also look for word breaks: it would
  -- push the filler that ends a row onto the next one.
  local manual = wrap.wrap
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    if is_view(win) and vim.w[win].mdview_saved then
      local linebreak = config.win_options.linebreak
      if linebreak == nil then
        linebreak = vim.w[win].mdview_saved.linebreak
      end
      set(win, 'linebreak', not (manual and shows_view(win)) and linebreak)
    end
  end
  local key = table.concat({
    api.nvim_buf_get_changedtick(buf),
    width,
    win_width,
    tostring(wrap.wrap),
    tostring(wrap.breakindent),
    tostring(wrap.showbreak),
    tostring(view ~= nil),
    tostring(raw),
    epoch,
  }, ':')
  if key == s.drawn then
    return
  end
  s.drawn = key
  if view then
    s.links = render.render(buf, {
      conceal = true,
      width = width,
      win_width = win_width,
      wrap = wrap.wrap,
      breakindent = wrap.breakindent,
      showbreak = wrap.showbreak,
      fill = config.table.fill,
    })
  else
    api.nvim_buf_clear_namespace(buf, render.ns, 0, -1)
  end
  if raw then
    s.links = render.render(buf, { conceal = false })
  else
    api.nvim_buf_clear_namespace(buf, render.raw_ns, 0, -1)
  end
end

local function schedule(buf)
  local s = state[buf]
  if not s then
    return
  end
  s.timer:stop()
  s.timer:start(30, 0, vim.schedule_wrap(function()
    draw(buf)
  end))
end

-- The view does its own highlighting: Neovim's Markdown queries conceal differently
-- (link URLs, for one) and would fight it.
local function stop_native(buf)
  local s = state[buf]
  if vim.treesitter.highlighter.active[buf] then
    s.treesitter = true
    vim.treesitter.stop(buf)
  end
  if vim.bo[buf].syntax ~= '' then
    s.syntax = s.syntax or vim.bo[buf].syntax
    vim.bo[buf].syntax = ''
  end
end

local function style(win)
  if vim.w[win].mdview_saved then
    return
  end
  local saved = { linebreak = get(win, 'linebreak') } -- draw() switches it while wrapping
  for name, value in pairs(config.win_options) do
    saved[name] = get(win, name)
    set(win, name, value)
  end
  -- A theme brings its own text color and page; a colorscheme keeps the window's.
  if config.theme ~= 'colorscheme' then
    local winhl = get(win, 'winhighlight')
    saved.winhighlight = winhl
    set(win, 'winhighlight', winhl == '' and WINHL or (winhl .. ',' .. WINHL))
  end
  vim.w[win].mdview_saved = saved
end

local function unstyle(win)
  local saved = vim.w[win].mdview_saved
  if not saved then
    return
  end
  for name, value in pairs(saved) do
    pcall(set, win, name, value)
  end
  vim.w[win].mdview_saved = nil
end

-- Brings every window in line with what it should show: options, which layer it sees,
-- and a redraw of the buffers involved.
local function update()
  local view, raw = {}, {}
  for _, win in ipairs(api.nvim_list_wins()) do
    if is_view(win) then
      style(win)
    else
      unstyle(win)
    end
    if state[api.nvim_win_get_buf(win)] then
      table.insert(shows_view(win) and view or raw, win)
    end
  end
  if scoped then
    -- An empty list would mean "every window"; the layer is empty then anyway.
    api.nvim__ns_set(render.ns, { wins = view })
    api.nvim__ns_set(render.raw_ns, { wins = raw })
  end
  for buf in pairs(state) do
    draw(buf)
  end
end

local function init()
  if ready then
    return
  end
  ready = true
  theme.apply(config)
  local function restyle()
    theme.apply(config)
  end
  api.nvim_create_autocmd('ColorScheme', { group = group, callback = restyle })
  api.nvim_create_autocmd('OptionSet', { group = group, pattern = 'background', callback = restyle })
  api.nvim_create_autocmd('WinNew', {
    group = group,
    callback = function()
      -- A new window copies the options of the one it came from, but not what they
      -- replaced. Hand that over so it can be restored there too.
      local win = api.nvim_get_current_win()
      if api.nvim_win_is_valid(last_win) and vim.w[last_win].mdview_saved and not vim.w[win].mdview_saved then
        vim.w[win].mdview_saved = vim.w[last_win].mdview_saved
      end
    end,
  })
  api.nvim_create_autocmd({ 'BufWinEnter', 'WinEnter' }, {
    group = group,
    callback = function()
      last_win = api.nvim_get_current_win()
      update()
    end,
  })
  api.nvim_create_autocmd('WinClosed', {
    group = group,
    callback = vim.schedule_wrap(function()
      -- A buffer that was only previewed in the window that just closed is released.
      for buf, s in pairs(state) do
        local wins = vim.fn.win_findbuf(buf)
        if not s.default and #wins > 0 and not vim.iter(wins):any(is_view) then
          M.disable(buf)
        end
      end
      update()
    end),
  })
  local function redraw_all()
    for buf in pairs(state) do
      schedule(buf)
    end
  end
  api.nvim_create_autocmd({ 'WinResized', 'VimResized' }, { group = group, callback = redraw_all })
  api.nvim_create_autocmd('OptionSet', {
    group = group,
    pattern = { 'colorcolumn', 'textwidth', 'wrap', 'breakindent', 'showbreak' },
    callback = redraw_all,
  })
end

-- Takes over highlighting of `buf`. `default` is what its windows show unless switched.
local function manage(buf, default)
  if vim.fn.has('nvim-0.11') == 0 then
    vim.notify('markdown-viewer needs Neovim 0.11 or newer', vim.log.levels.ERROR)
    return
  end
  if not pcall(vim.treesitter.language.add, 'markdown') or not vim.treesitter.language.add('markdown') then
    vim.notify('markdown-viewer: no tree-sitter parser for markdown', vim.log.levels.ERROR)
    return
  end
  init()
  local s = { timer = assert(vim.uv.new_timer()), default = default, wins = {} }
  state[buf] = s
  stop_native(buf)

  local function on(events, callback)
    api.nvim_create_autocmd(events, { group = group, buffer = buf, callback = callback })
  end
  on({ 'TextChanged', 'TextChangedI', 'TextChangedP' }, function()
    schedule(buf)
  end)
  on({ 'InsertEnter', 'InsertLeave' }, function(ev)
    local entering = config.raw_in_insert and ev.event == 'InsertEnter'
    s.insert_win = entering and api.nvim_get_current_win() or nil
    update()
  end)
  -- Reloading the file or setting its filetype starts Neovim's own highlighting again.
  on({ 'BufReadPost', 'FileType' }, function()
    vim.schedule(function()
      if state[buf] and api.nvim_buf_is_valid(buf) then
        stop_native(buf)
        s.drawn = nil
        draw(buf)
      end
    end)
  end)
  on({ 'BufUnload', 'BufWipeout' }, function()
    M.disable(buf)
  end)

  for _, key in ipairs(config.open_link_keys) do
    vim.keymap.set('n', key, function()
      local mouse = vim.fn.getmousepos()
      local link = mouse.winid ~= 0
        and api.nvim_win_get_buf(mouse.winid) == buf
        and links.at(s.links, mouse.line - 1, mouse.column - 1)
      if link then
        links.open(buf, link.dest)
      else
        api.nvim_feedkeys(vim.keycode(key), 'n', false)
      end
    end, { buffer = buf, desc = 'Open the Markdown link under the mouse' })
  end
  return s
end

--- Whether the plugin handles `buf` (in at least one window).
function M.is_enabled(buf)
  return state[resolve(buf)] ~= nil
end

--- Whether `win` shows the rendered view.
function M.is_view(win)
  return is_view((win == nil or win == 0) and api.nvim_get_current_win() or win)
end

--- Shows the view in every window of `buf`.
function M.enable(buf)
  buf = resolve(buf)
  local s = state[buf] or manage(buf, true)
  if s then
    s.default, s.wins = true, {}
    update()
  end
end

--- Turns the view off for `buf` in every window and gives it back to Neovim's highlighting.
function M.disable(buf)
  buf = resolve(buf)
  local s = state[buf]
  if not s then
    return
  end
  state[buf] = nil
  s.timer:stop()
  s.timer:close()
  api.nvim_clear_autocmds({ group = group, buffer = buf })
  if api.nvim_buf_is_loaded(buf) then
    api.nvim_buf_clear_namespace(buf, render.ns, 0, -1)
    api.nvim_buf_clear_namespace(buf, render.raw_ns, 0, -1)
    for _, key in ipairs(config.open_link_keys) do
      pcall(vim.keymap.del, 'n', key, { buffer = buf })
    end
    if s.treesitter then
      pcall(vim.treesitter.start, buf)
    elseif s.syntax then
      vim.bo[buf].syntax = s.syntax
    end
  end
  update()
end

--- Shows the view in `win` only; other windows of the buffer keep what they show.
function M.enable_win(win)
  win = (win == nil or win == 0) and api.nvim_get_current_win() or win
  local buf = api.nvim_win_get_buf(win)
  local s = state[buf] or manage(buf, false)
  if s then
    s.wins[win] = true
    update()
  end
end

--- Shows the source in `win`. When no window of the buffer shows the view any more, the
--- buffer goes back to Neovim's highlighting.
function M.disable_win(win)
  win = (win == nil or win == 0) and api.nvim_get_current_win() or win
  local buf = api.nvim_win_get_buf(win)
  local s = state[buf]
  if not s then
    return
  end
  s.wins[win] = false
  for _, other in ipairs(vim.fn.win_findbuf(buf)) do
    if is_view(other) then
      update()
      return
    end
  end
  M.disable(buf)
end

--- Switches `win` between the view and the source.
function M.toggle(win)
  if M.is_view(win) then
    M.disable_win(win)
  else
    M.enable_win(win)
  end
end

--- Edit on the left, preview on the right: the current window shows the source and a new
--- vertical split shows the view. Focus stays in the current window.
function M.split()
  if not scoped then
    vim.notify('markdown-viewer: this Neovim cannot render per window', vim.log.levels.ERROR)
    return
  end
  local editor = api.nvim_get_current_win()
  local buf = api.nvim_win_get_buf(editor)
  local s = state[buf] or manage(buf, false)
  if not s then
    return
  end
  vim.cmd('rightbelow vsplit')
  s.wins[editor] = false
  s.wins[api.nvim_get_current_win()] = true
  api.nvim_set_current_win(editor)
  update()
end

-- Brings everything on screen in line with changed settings.
local function restart()
  if not ready then
    return
  end
  theme.apply(config)
  epoch = epoch + 1
  -- Window styling depends on the theme: take it off and let update put it back on.
  for _, win in ipairs(api.nvim_list_wins()) do
    unstyle(win)
  end
  update()
end

--- The names of all themes.
M.themes = theme.names

--- Switches the theme for this session. Returns whether there is one of that name.
function M.set_theme(name)
  local problems = theme.problems({ theme = name })
  if #problems > 0 then
    vim.notify('markdown-viewer: ' .. table.concat(problems, '\n'), vim.log.levels.ERROR)
    return false
  end
  config.theme = name
  restart()
  return true
end

function M.setup(opts)
  config = vim.tbl_deep_extend('force', config, opts or {})
  local problems = theme.problems(config)
  if #problems > 0 then
    vim.notify('markdown-viewer: ' .. table.concat(problems, '\n'), vim.log.levels.ERROR)
  end
  restart()
  api.nvim_clear_autocmds({ group = group, event = 'FileType', pattern = 'markdown' })
  if config.auto then
    api.nvim_create_autocmd('FileType', {
      group = group,
      pattern = 'markdown',
      callback = function(ev)
        vim.schedule(function()
          if api.nvim_buf_is_valid(ev.buf) and not state[ev.buf] then
            M.enable(ev.buf)
          end
        end)
      end,
    })
    for _, buf in ipairs(api.nvim_list_bufs()) do
      if api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == 'markdown' and not state[buf] then
        M.enable(buf)
      end
    end
  end
end

return M
