local api, ts = vim.api, vim.treesitter
local theme = require('markdown-viewer.theme')
local queries = require('markdown-viewer.queries')
local links = require('markdown-viewer.links')

local M = {}
-- Two layers, each shown only in the windows it is scoped to: the rendered view and the
-- colored source.
M.ns = api.nvim_create_namespace('markdown-viewer')
M.raw_ns = api.nvim_create_namespace('markdown-viewer-raw')

local SKIP = { spell = true, nospell = true, none = true }
local BORDER, RULE = 'MdViewBorder', 'MdViewRule'

local cache = {}

-- The plugin's own query for Markdown, the runtime's `highlights` query for anything else.
local function query_for(lang)
  if cache[lang] == nil then
    local ok, query = false, nil
    if queries[lang] then
      ok, query = pcall(ts.query.parse, lang, queries[lang])
    end
    if not ok then
      ok, query = pcall(ts.query.get, lang, 'highlights')
    end
    cache[lang] = ok and query or false
  end
  return cache[lang] or nil
end

local function extra_query(lang, name)
  local key = '#' .. name
  if cache[key] == nil then
    local ok, query = pcall(ts.query.parse, lang, queries[name])
    cache[key] = ok and query or false
  end
  return cache[key] or nil
end

-- Reference definitions (`[label]: target`) by normalized label.
local function collect_definitions(buf, tree, defs)
  local query = extra_query('markdown', 'definitions')
  if not query then
    return
  end
  for _, match in query:iter_matches(tree:root(), buf, 0, -1) do
    local found = {}
    for id, nodes in pairs(match) do
      found[query.captures[id]] = ts.get_node_text(nodes[1], buf)
    end
    if found.ref and found.dest then
      defs[links.label(found.ref)] = found.dest
    end
  end
end

-- Every link's label range with its target, or the label to look the target up by.
local function collect_links(buf, tree, found)
  local query = extra_query('markdown_inline', 'links')
  if not query then
    return
  end
  for _, match in query:iter_matches(tree:root(), buf, 0, -1) do
    local nodes = {}
    for id, list in pairs(match) do
      nodes[query.captures[id]] = list[1]
    end
    if nodes.auto then
      local sr, sc, er, ec = nodes.auto:range()
      local text = ts.get_node_text(nodes.auto, buf)
      found[#found + 1] = { sr = sr, sc = sc, er = er, ec = ec, dest = text:gsub('^<', ''):gsub('>$', '') }
    elseif nodes.text then
      local sr, sc, er, ec = nodes.text:range()
      local link = { sr = sr, sc = sc, er = er, ec = ec }
      if nodes.dest then
        link.dest = ts.get_node_text(nodes.dest, buf)
        local _, _, ler, lec = nodes.link:range()
        link.hide = { er, ec, ler, lec }
      else
        link.ref = links.label(ts.get_node_text(nodes.ref or nodes.text, buf))
      end
      found[#found + 1] = link
    end
  end
end

-- One op per capture: a range with a highlight group and/or a conceal.
local function collect(buf, tree, lang, ops)
  local query = query_for(lang)
  if not query then
    return
  end
  local own = queries[lang] ~= nil
  for id, node, metadata in query:iter_captures(tree:root(), buf, 0, -1) do
    local name = query.captures[id]
    if not SKIP[name] and name:sub(1, 1) ~= '_' then
      local meta = metadata[id] or {}
      local sr, sc, _, er, ec = unpack(ts.get_range(node, buf, meta))
      local op = {
        sr = sr,
        sc = sc,
        er = er,
        ec = ec,
        hl = theme.resolve(name, lang),
        priority = tonumber(meta.priority or metadata.priority) or 100,
        seq = #ops,
      }
      if own then
        op.conceal = meta.conceal or metadata.conceal
        op.conceal_lines = (meta.conceal_lines or metadata.conceal_lines) ~= nil
      end
      if op.hl or op.conceal or op.conceal_lines then
        ops[#ops + 1] = op
      end
    end
  end
end

local function width(text)
  return vim.fn.strdisplaywidth(text)
end

-- The text of `line` between byte columns [cs, ce) as virtual-text chunks, with the
-- highlights and conceals of `ops` applied. Returns the chunks and their display width.
local function cell_chunks(line, cs, ce, ops)
  while cs < ce and line:sub(cs + 1, cs + 1):match('%s') do
    cs = cs + 1
  end
  while ce > cs and line:sub(ce, ce):match('%s') do
    ce = ce - 1
  end
  local groups, hidden, shown = {}, {}, {}
  for _, op in ipairs(ops or {}) do
    local s, e = math.max(op.sc, cs), math.min(op.ec, ce)
    if s < e then
      for b = s, e - 1 do
        if op.conceal then
          hidden[b] = true
        end
        if op.hl then
          groups[b] = groups[b] or {}
          table.insert(groups[b], op.hl)
        end
      end
      if op.conceal and op.conceal ~= '' then
        shown[s] = op.conceal
      end
    end
  end

  local chunks, total = {}, 0
  local text, key, hl = {}, nil, nil
  local function flush()
    if #text > 0 then
      local piece = table.concat(text)
      chunks[#chunks + 1] = { piece, hl }
      total = total + width(piece)
      text = {}
    end
  end
  for b = cs, ce - 1 do
    if hidden[b] then
      if shown[b] then
        flush()
        key = nil
        chunks[#chunks + 1] = { shown[b], 'MdViewConceal' }
        total = total + width(shown[b])
      end
    else
      local k = groups[b] and table.concat(groups[b], '\0') or ''
      if k ~= key then
        flush()
        key, hl = k, groups[b] or 'MdViewNormal'
      end
      text[#text + 1] = line:sub(b + 1, b + 1)
    end
  end
  flush()
  return chunks, total
end

-- The characters of virtual-text chunks: { text, highlight, width, is blank }.
local function chars(chunks)
  local out = {}
  for _, chunk in ipairs(chunks) do
    for _, ch in ipairs(vim.fn.split(chunk[1], '\\zs')) do
      local blank = ch:match('^%s$') ~= nil
      out[#out + 1] = { blank and ' ' or ch, chunk[2], blank and 1 or width(ch), blank }
    end
  end
  return out
end

local function longest_word(chunks)
  local longest, word = 0, 0
  for _, c in ipairs(chars(chunks)) do
    word = c[4] and 0 or word + c[3]
    longest = math.max(longest, word)
  end
  return longest
end

-- Breaks the chunks of a cell into rows of at most `limit` columns, between words where
-- possible. Returns a list of { chunks, width }.
local function wrap_cell(chunks, limit)
  local cs, rows, first = chars(chunks), {}, 1
  while first <= #cs do
    local col, i, brk = 0, first, nil
    while i <= #cs and col + cs[i][3] <= limit do
      col = col + cs[i][3]
      if cs[i][4] then
        brk = i
      end
      i = i + 1
    end
    local last = i - 1
    if i <= #cs and not cs[i][4] then
      -- A word wider than the cell is split.
      last = brk and brk > first and brk - 1 or math.max(last, first)
    end
    local row, used = {}, 0
    local stop = last
    while stop > first and cs[stop][4] do
      stop = stop - 1
    end
    for k = first, stop do
      local c, tail = cs[k], row[#row]
      if tail and tail[2] == c[2] then
        tail[1] = tail[1] .. c[1]
      else
        row[#row + 1] = { c[1], c[2] }
      end
      used = used + c[3]
    end
    rows[#rows + 1] = { row, used }
    first = last + 1
    while first <= #cs and cs[first][4] do
      first = first + 1
    end
  end
  return rows
end

local function sum(list)
  local total = 0
  for _, n in ipairs(list) do
    total = total + n
  end
  return total
end

-- Narrows columns until they take at most `total` together. The widest give way first, and
-- none gets narrower than its longest word unless there is no room for all the words; then
-- the longest words are split. No column goes below 2, which a wide character needs.
local function shrink(widths, words, total)
  local low, high = words, widths
  if sum(words) > total then
    low, high = {}, words
    for i, w in ipairs(words) do
      low[i] = math.min(w, 2)
    end
  end
  -- Raise a common limit for all columns as far as the room allows, then hand out what is
  -- left one by one.
  local out = vim.deepcopy(low)
  for limit = 1, math.max(total, 1) do
    local next_widths = {}
    for i = 1, #low do
      next_widths[i] = math.max(low[i], math.min(high[i], limit))
    end
    if sum(next_widths) > total then
      break
    end
    out = next_widths
  end
  local left = total - sum(out)
  for i = 1, #out do
    if left > 0 and out[i] < high[i] then
      out[i] = out[i] + 1
      left = left - 1
    end
  end
  return out
end

local function border(widths, left, mid, right, indent)
  local parts = {}
  for i, w in ipairs(widths) do
    parts[i] = string.rep('─', w + 2)
  end
  return { { indent, 'MdViewNormal' }, { left .. table.concat(parts, mid) .. right, BORDER } }
end

-- Draws a pipe table as a grid: every source row is concealed and replaced by inline
-- virtual text; the frame, the row separators and the further rows of wrapped cells are
-- virtual lines.
local function layout_table(ctx, node)
  local rows = {}
  for child in node:iter_children() do
    local kind = child:type()
    if kind == 'pipe_table_header' or kind == 'pipe_table_row' or kind == 'pipe_table_delimiter_row' then
      local row, col = child:range()
      local cells = {}
      for cell in child:iter_children() do
        if cell:named() then
          local _, cs, _, ce = cell:range()
          cells[#cells + 1] = { cs, ce }
        end
      end
      rows[#rows + 1] = { kind = kind, row = row, col = col, cells = cells }
    end
  end
  if #rows < 2 then
    return
  end

  local ncol, align, widths = 0, {}, {}
  for _, r in ipairs(rows) do
    ncol = math.max(ncol, #r.cells)
    r.line = api.nvim_buf_get_lines(ctx.buf, r.row, r.row + 1, false)[1] or ''
  end
  for _, r in ipairs(rows) do
    if r.kind == 'pipe_table_delimiter_row' then
      for i, c in ipairs(r.cells) do
        local text = vim.trim(r.line:sub(c[1] + 1, c[2]))
        local right = text:sub(-1) == ':'
        align[i] = right and (text:sub(1, 1) == ':' and 'center' or 'right') or 'left'
      end
    else
      r.chunks, r.widths = {}, {}
      for i, c in ipairs(r.cells) do
        r.chunks[i], r.widths[i] = cell_chunks(r.line, c[1], c[2], ctx.by_row[r.row])
        widths[i] = math.max(widths[i] or 0, r.widths[i])
      end
    end
  end
  for i = 1, ncol do
    widths[i] = widths[i] or 0
  end

  local first = rows[1]
  local indent = string.rep(' ', width(first.line:sub(1, first.col)))
  -- Each column takes a bar and two blanks besides its text, plus a last bar.
  local room = ctx.width - #indent - 3 * ncol - 1
  if ctx.wrap and sum(widths) > room then
    local words = {}
    for i = 1, ncol do
      words[i] = 0
      for _, r in ipairs(rows) do
        if r.chunks and r.chunks[i] then
          words[i] = math.max(words[i], longest_word(r.chunks[i]))
        end
      end
    end
    widths = shrink(widths, words, room)
  end
  if ctx.fill then
    local total = ncol + 1
    for _, w in ipairs(widths) do
      total = total + w + 2
    end
    local extra = ctx.width - #indent - total
    if extra > 0 then
      for i = 1, ncol do
        widths[i] = widths[i] + math.floor(extra / ncol) + (i <= extra % ncol and 1 or 0)
      end
    end
  end

  local marks = ctx.marks
  local function below(row, lines)
    if #lines > 0 then
      marks[#marks + 1] = { row, 0, { virt_lines = lines } }
    end
  end
  local top = border(widths, '┌', '┬', '┐', indent)
  if first.row > 0 then
    below(first.row - 1, { top })
  else
    marks[#marks + 1] = { 0, 0, { virt_lines = { top }, virt_lines_above = true } }
  end

  for n, r in ipairs(rows) do
    local chunks
    local under = {} -- virtual lines below the row
    if r.kind == 'pipe_table_delimiter_row' then
      chunks = { border(widths, '├', '┼', '┤', '')[2] }
    else
      local cells, height = {}, 1
      for i = 1, ncol do
        local used = r.widths[i] or 0
        cells[i] = used > widths[i] and wrap_cell(r.chunks[i], widths[i]) or { { r.chunks[i] or {}, used } }
        height = math.max(height, #cells[i])
      end
      for y = 1, height do
        local line = { { '│', BORDER } }
        for i = 1, ncol do
          local cell = cells[i][y] or { {}, 0 }
          local pad = math.max(widths[i] - cell[2], 0)
          local left = align[i] == 'right' and pad or align[i] == 'center' and math.floor(pad / 2) or 0
          line[#line + 1] = { string.rep(' ', left + 1), 'MdViewNormal' }
          vim.list_extend(line, cell[1])
          line[#line + 1] = { string.rep(' ', pad - left + 1), 'MdViewNormal' }
          line[#line + 1] = { '│', BORDER }
        end
        if y == 1 then
          chunks = line
        else
          table.insert(line, 1, { indent, 'MdViewNormal' })
          under[#under + 1] = line
        end
      end
    end
    ctx.drawn[r.row] = true
    marks[#marks + 1] = { r.row, r.col, { end_col = #r.line, conceal = '' } }
    marks[#marks + 1] = { r.row, r.col, { virt_text = chunks, virt_text_pos = 'inline' } }
    local next_row = rows[n + 1]
    if not next_row then
      under[#under + 1] = border(widths, '└', '┴', '┘', indent)
    elseif r.kind == 'pipe_table_row' and next_row.kind == 'pipe_table_row' then
      under[#under + 1] = border(widths, '├', '┼', '┤', indent)
    end
    below(r.row, under)
  end
end

local function layout_rule(ctx, node)
  local row, col = node:range()
  local line = api.nvim_buf_get_lines(ctx.buf, row, row + 1, false)[1] or ''
  local count = math.max(ctx.width - width(line:sub(1, col)), 3)
  ctx.drawn[row] = true
  ctx.marks[#ctx.marks + 1] = { row, col, { end_col = #line, conceal = '' } }
  ctx.marks[#ctx.marks + 1] =
    { row, col, { virt_text = { { string.rep('─', count), RULE } }, virt_text_pos = 'inline' } }
end

-- Neovim wraps at the window edge and indents continuation rows by the line's leading
-- whitespace at most. To wrap at `opts.width` and to hang list items under their text,
-- each line is laid out here the way the window will show it (hidden markup skipped). At
-- every point where it would cross the limit, blank inline virtual text fills the rest of
-- the screen row, plus the hanging indent on the next one, so the text continues there.
-- Breaks fall after whitespace where possible.
local function wrap_lines(ctx, ops, opts)
  local limit, full = opts.width, opts.win_width
  local conceals, hidden_rows = {}, {}
  for _, op in ipairs(ops) do
    if op.conceal_lines then
      hidden_rows[op.sr] = true
    elseif op.conceal and op.sr == op.er then
      conceals[op.sr] = conceals[op.sr] or {}
      table.insert(conceals[op.sr], op)
    end
  end

  for index, line in ipairs(api.nvim_buf_get_lines(ctx.buf, 0, -1, false)) do
    local row = index - 1
    local plain = #line <= limit and not line:find('\t', 1, true)
    if not plain and not ctx.drawn[row] and not hidden_rows[row] then
      local skip, shown = {}, {}
      for _, op in ipairs(conceals[row] or {}) do
        for b = op.sc, math.min(op.ec, #line) - 1 do
          skip[b] = true
        end
        if op.conceal ~= '' then
          shown[op.sc] = op.conceal
        end
      end
      -- Continuation rows start where 'breakindent' and 'showbreak' put them.
      local indent = opts.showbreak
      if opts.breakindent then
        indent = indent + width(line:match('^%s*'))
      end
      if indent > limit / 2 then
        indent = 0
      end
      -- The first line of a list item hangs under its text, past the marker and checkbox.
      local hang = 0
      if ctx.items[row] then
        local marker = line:match('^%s*[-*+]%s+') or line:match('^%s*%d+[.)]%s+')
        if marker then
          marker = marker .. (line:match('^%[[ xX]%]%s+', #marker + 1) or '')
          hang = width(marker) - (opts.breakindent and width(line:match('^%s*')) or 0)
          if hang < 0 or indent + hang > limit / 2 then
            hang = 0
          end
        end
      end
      indent = indent + hang

      local col, brk, brk_col = 0, nil, 0
      local function place(b, w)
        if col + w > limit and col > indent then
          local at, used = b, col
          if brk and brk_col > indent then
            at, used = brk, brk_col
          end
          ctx.marks[#ctx.marks + 1] = {
            row,
            at,
            { virt_text = { { string.rep(' ', full - used + hang) } }, virt_text_pos = 'inline' },
          }
          col, brk = indent + (col - used), nil
        end
        col = col + w
      end
      local b = 0
      while b < #line do
        local byte = line:byte(b + 1)
        local len = byte < 0x80 and 1 or byte < 0xE0 and 2 or byte < 0xF0 and 3 or 4
        if skip[b] then
          if shown[b] then
            place(b, width(shown[b]))
          end
        else
          local ch = line:sub(b + 1, b + len)
          local w = 1
          if byte == 9 or byte >= 0x80 then
            w = vim.fn.strdisplaywidth(ch, col)
          end
          place(b, w)
          if byte == 32 or byte == 9 then
            brk, brk_col = b + len, col
          end
        end
        b = b + len
      end
    end
  end
end

--- Renders `buf` into the view layer, or with `opts.conceal` false into the source layer,
--- which keeps the text visible and only colors it. In the view layer, text wraps at
--- `opts.width`, which is at most the window's `opts.win_width`; `opts.width` is the text width tables and rules fill.
--- Returns the links it found: label ranges with their targets.
function M.render(buf, opts)
  local ns = opts.conceal and M.ns or M.raw_ns
  api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  local ok, parser = pcall(ts.get_parser, buf, 'markdown')
  if not ok or not parser then
    return {}
  end
  parser:parse(true)

  local ops, tables, rules, items, found, defs = {}, {}, {}, {}, {}, {}
  parser:for_each_tree(function(tree, ltree)
    local lang = ltree:lang()
    collect(buf, tree, lang, ops)
    if lang == 'markdown_inline' then
      collect_links(buf, tree, found)
    elseif lang == 'markdown' then
      collect_definitions(buf, tree, defs)
    end
    local structure = lang == 'markdown' and opts.conceal and extra_query('markdown', 'structure')
    if structure then
      for id, node in structure:iter_captures(tree:root(), buf, 0, -1) do
        local kind = structure.captures[id]
        if kind == 'item' then
          items[node:range()] = true
        else
          table.insert(kind == 'table' and tables or rules, node)
        end
      end
    end
  end)
  local targets = {}
  for _, link in ipairs(found) do
    link.dest = link.dest or defs[link.ref]
    if link.dest then
      link.dest = link.dest:gsub('^<', ''):gsub('>$', '')
      targets[#targets + 1] = link
      -- `url` makes the terminal treat the label as a hyperlink (OSC 8).
      ops[#ops + 1] = {
        sr = link.sr,
        sc = link.sc,
        er = link.er,
        ec = link.ec,
        url = links.url(buf, link.dest),
        priority = 100,
        seq = #ops,
      }
      if link.hide then
        local h = link.hide
        ops[#ops + 1] = { sr = h[1], sc = h[2], er = h[3], ec = h[4], conceal = '', priority = 100, seq = #ops }
      end
    end
  end
  table.sort(ops, function(a, b)
    if a.priority ~= b.priority then
      return a.priority < b.priority
    end
    return a.seq < b.seq
  end)

  local ctx = {
    buf = buf,
    width = opts.width,
    fill = opts.fill,
    wrap = opts.wrap,
    marks = {},
    drawn = {},
    by_row = {},
    items = items,
  }
  if #tables > 0 then
    for _, op in ipairs(ops) do
      if op.sr == op.er then
        ctx.by_row[op.sr] = ctx.by_row[op.sr] or {}
        table.insert(ctx.by_row[op.sr], op)
      end
    end
  end
  for _, node in ipairs(tables) do
    layout_table(ctx, node)
  end
  for _, node in ipairs(rules) do
    layout_rule(ctx, node)
  end
  if opts.conceal and opts.wrap and opts.win_width then
    wrap_lines(ctx, ops, opts)
  end

  for _, op in ipairs(ops) do
    -- Rows drawn as virtual text have no visible source left to decorate.
    if not (ctx.drawn[op.sr] and op.sr == op.er) then
      local mark = {
        end_row = op.er,
        end_col = op.ec,
        hl_group = op.hl,
        url = op.url,
        priority = op.priority,
        strict = false,
      }
      if opts.conceal then
        mark.conceal = op.conceal
        mark.conceal_lines = op.conceal_lines and '' or nil
      end
      if mark.hl_group or mark.url or mark.conceal or mark.conceal_lines then
        api.nvim_buf_set_extmark(buf, ns, op.sr, op.sc, mark)
      end
    end
  end
  for _, mark in ipairs(ctx.marks) do
    mark[3].strict = false
    api.nvim_buf_set_extmark(buf, ns, mark[1], mark[2], mark[3])
  end
  return targets
end

return M
