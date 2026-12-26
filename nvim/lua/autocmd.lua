-- Small native conveniences, without extra plugins.
local group = vim.api.nvim_create_augroup("DotfilesEditing", { clear = true })
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    if not vim.b.dotfiles_private_name then
      vim.hl.on_yank({ timeout = 150 })
    end
  end,
})
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "markdown",
  callback = function() vim.opt_local.wrap = true end,
})
vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" or vim.b[event.buf].dotfiles_private_name then return end
    local pos = vim.api.nvim_buf_get_mark(event.buf, '"')
    if pos[1] > 0 and pos[1] <= vim.api.nvim_buf_line_count(event.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, pos)
    end
  end,
})
