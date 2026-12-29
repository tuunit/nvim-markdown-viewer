if vim.g.loaded_markdown_viewer then
  return
end
vim.g.loaded_markdown_viewer = true

local actions = { 'toggle', 'on', 'off', 'split', 'theme' }

vim.api.nvim_create_user_command('MarkdownView', function(cmd)
  local viewer = require('markdown-viewer')
  local action = cmd.fargs[1] or 'toggle'
  if action == 'theme' and #cmd.fargs == 2 then
    viewer.set_theme(cmd.fargs[2])
  elseif action == 'theme' then
    vim.notify('MarkdownView theme: expected one of ' .. table.concat(viewer.themes(), ', '), vim.log.levels.ERROR)
  elseif #cmd.fargs > 1 then
    vim.notify('MarkdownView: too many arguments', vim.log.levels.ERROR)
  elseif action == 'on' then
    viewer.enable_win(0)
  elseif action == 'off' then
    viewer.disable_win(0)
  elseif action == 'toggle' then
    viewer.toggle(0)
  elseif action == 'split' then
    viewer.split()
  else
    vim.notify('MarkdownView: expected ' .. table.concat(actions, ', '), vim.log.levels.ERROR)
  end
end, {
  nargs = '*',
  bar = true,
  complete = function(lead, line)
    local names = line:match('MarkdownView!?%s+theme%s') and require('markdown-viewer').themes()
      or line:match('MarkdownView!?%s+%S*$') and actions
      or {}
    return vim.tbl_filter(function(name)
      return vim.startswith(name, lead)
    end, names)
  end,
  desc = 'Toggle the rendered Markdown view for the current window, or switch its theme',
})
