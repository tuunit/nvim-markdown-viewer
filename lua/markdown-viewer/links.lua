local M = {}

local function has_scheme(dest)
  return dest:match('^%a[%w+.-]*:') ~= nil
end

-- A link destination as a file path and an anchor, relative paths resolved against the buffer's file.
local function split(buf, dest)
  local path, anchor = dest:match('^([^#]*)#?(.*)$')
  if path == '' then
    return nil, anchor
  end
  path = vim.uri_decode(path)
  if not path:match('^[/~]') then
    local name = vim.api.nvim_buf_get_name(buf)
    local dir = name ~= '' and vim.fs.dirname(name) or vim.fn.getcwd()
    path = vim.fs.joinpath(dir, path)
  end
  return vim.fs.normalize(path), anchor
end

--- A reference label in the form definitions and uses are matched by.
function M.label(text)
  return vim.trim(text:gsub('^%[', ''):gsub('%]$', '')):lower():gsub('%s+', ' ')
end

--- The address a terminal can open for `dest`, or nil for an anchor in the same document.
function M.url(buf, dest)
  if has_scheme(dest) then
    return dest
  end
  local path = split(buf, dest)
  return path and vim.uri_from_fname(path) or nil
end

--- The link whose label covers the 0-based position, if any.
function M.at(list, row, col)
  for _, link in ipairs(list or {}) do
    local after = row > link.sr or (row == link.sr and col >= link.sc)
    local before = row < link.er or (row == link.er and col < link.ec)
    if after and before then
      return link
    end
  end
end

-- Moves the cursor to the heading whose GitHub-style slug is `anchor`.
local function jump(anchor)
  anchor = vim.uri_decode(anchor):lower()
  for row, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    local title = line:match('^#+%s+(.-)%s*#*%s*$')
    if title then
      local slug = title:lower():gsub('[^%w%s_-]', ''):gsub('%s', '-')
      if slug == anchor then
        vim.cmd("normal! m'")
        vim.api.nvim_win_set_cursor(0, { row, 0 })
        return
      end
    end
  end
  vim.notify('markdown-viewer: no heading for #' .. anchor, vim.log.levels.WARN)
end

--- Opens a link destination: web addresses and other files with the system opener,
--- Markdown files in Neovim, anchors by jumping to the heading.
function M.open(buf, dest)
  if has_scheme(dest) then
    vim.ui.open(dest)
    return
  end
  local path, anchor = split(buf, dest)
  if path then
    if not path:lower():match('%.mdx?$') and not path:lower():match('%.markdown$') then
      vim.ui.open(path)
      return
    end
    vim.cmd.edit(vim.fn.fnameescape(path))
  end
  if anchor ~= '' then
    jump(anchor)
  end
end

return M
