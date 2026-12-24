vim.keymap.set("n", "<leader>w", ":w<CR>")
vim.keymap.set("n", "<leader>q", ":q<CR>")
vim.keymap.set("n", "<leader>e", ":Ex<CR>")

vim.keymap.set("n", "<leader>h", ":nohlsearch<CR>", { silent = true })
vim.opt.timeoutlen = 350
vim.keymap.set("i", "jk", "<Esc>")
vim.keymap.set("i", "jj", "<Esc>")

-- Search from the project root without changing the working directory.
vim.opt.wildignore:append({ "*/node_modules/*", "*/.git/*", "*/.venv/*" })
vim.keymap.set("n", "<leader>p", function()
  local root = vim.fs.root(0, { { ".git", "package.json" } }) or vim.fn.getcwd()
  if not package.loaded["telescope.builtin"] then
    pcall(vim.cmd.packadd, "plenary.nvim")
    pcall(vim.cmd.packadd, "telescope.nvim")
  end
  local ok, builtin = pcall(require, "telescope.builtin")
  if not ok then
    vim.api.nvim_feedkeys(":find " .. vim.fn.fnameescape(root) .. "/**/", "n", false)
    return
  end
  builtin.find_files({
    cwd = root,
    attach_mappings = function(_, map)
      map("i", "<Esc>", require("telescope.actions").close)
      return true
    end,
    layout_strategy = "flex",
    layout_config = {
      flip_columns = 110,
      horizontal = { preview_cutoff = 0 },
      vertical = { preview_cutoff = 0 },
    },
    file_ignore_patterns = { "node_modules/", "__pycache__/", "%.venv/" },
  })
end, { desc = "Find project file with preview" })
