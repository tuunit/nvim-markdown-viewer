if vim.g.loaded_markdown_viewer then
  return
end
vim.g.loaded_markdown_viewer = true

local actions = { 'toggle', 'on', 'off', 'split' }

vim.api.nvim_create_user_command('MarkdownView', function(cmd)
  local viewer = require('markdown-viewer')
  local action = cmd.args == '' and 'toggle' or cmd.args
  if action == 'on' then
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
  nargs = '?',
  bar = true,
  complete = function()
    return actions
  end,
  desc = 'Toggle the rendered Markdown view for the current window',
})
