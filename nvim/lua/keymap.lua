local map = vim.keymap.set
local function normal(key, action, desc)
  map("n", key, action, { desc = desc, silent = true })
end

normal("<leader>w", "<cmd>write<cr>", "Save")
normal("<leader>q", "<cmd>quit<cr>", "Quit")
normal("<leader>e", "<cmd>Explore<cr>", "File explorer")
normal("<leader>pv", "<cmd>Explore<cr>", "File explorer")
normal("<leader>h", "<cmd>nohlsearch<cr>", "Clear search highlighting")
vim.opt.timeoutlen = 350
map("i", "jk", "<Esc>")
map("i", "jj", "<Esc>")
map("i", "<C-c>", "<Esc>")

-- Editing and navigation inspired by ThePrimeagen.
map("x", "J", ":m '>+1<CR>gv=gv", { silent = true })
map("x", "K", ":m '<-2<CR>gv=gv", { silent = true })
normal("J", "mzJ`z", "Join lines without moving the cursor")
normal("<C-d>", "<C-d>zz", "Scroll down and center")
normal("<C-u>", "<C-u>zz", "Scroll up and center")
normal("n", "nzzzv", "Next search match and center")
normal("N", "Nzzzv", "Previous search match and center")
map("x", "<leader>p", [["_dP]], { desc = "Paste without replacing the yank register" })
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
normal("<leader>Y", '"+Y', "Yank line to system clipboard")
map({ "n", "x" }, "<leader>d", '"_d', { desc = "Delete without yanking" })
normal("<C-k>", "<cmd>cnext<cr>zz", "Next quickfix item")
normal("<C-j>", "<cmd>cprev<cr>zz", "Previous quickfix item")
normal("<leader>k", "<cmd>lnext<cr>zz", "Next location item")
normal("<leader>j", "<cmd>lprev<cr>zz", "Previous location item")
-- Command-line editing must remain interactive.
map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor" })
normal("<leader>u", "<cmd>undolist<cr>", "Undo history")
normal("<leader>W", "<cmd>setlocal wrap!<cr>", "Toggle line wrapping")

-- Fzf is loaded only when a picker is requested. No Nerd Font required.
vim.opt.wildignore:append({ "*/node_modules/*", "*/.git/*", "*/.venv/*" })
local function root()
  return vim.fs.root(0, { { ".git", "package.json" } }) or vim.fn.getcwd()
end
local fzf
local function picker(name, opts, fallback)
  if not fzf then
    if vim.fn.executable("fzf") == 1 and require("pack").load("fzf-lua") then
      local ok, module = pcall(require, "fzf-lua")
      if ok then
        local configured = pcall(module.setup, {
          file_icons = false,
          git_icons = false,
          files = { file_icons = false, git_icons = false },
          grep = { file_icons = false, git_icons = false },
          buffers = { file_icons = false, git_icons = false },
          winopts = { preview = { layout = "flex" } },
        })
        if configured then fzf = module end
      end
    end
  end
  if fzf then
    fzf[name](opts or {})
  elseif fallback then
    fallback()
  else
    vim.notify("Install fzf and run :DotfilesInstallPlugins, then restart.", vim.log.levels.WARN)
  end
end

normal("<leader>pf", function()
  picker("files", { cwd = root() }, function()
    vim.api.nvim_feedkeys(":find " .. vim.fn.fnameescape(root()) .. "/**/", "n", false)
  end)
end, "Find project files")
normal("<C-p>", function() picker("git_files", { cwd = root() }) end, "Find Git files")
normal("<leader>ps", function() picker("live_grep", { cwd = root() }) end, "Search project text")
normal("<leader>pws", function()
  picker("grep_cword", { cwd = root() })
end, "Search word in project")
normal("<leader>pWs", function()
  picker("grep_cWORD", { cwd = root() })
end, "Search WORD in project")
normal("<leader>vh", function() picker("helptags") end, "Search help")
normal("<leader>pb", function() picker("buffers") end, "Search open buffers")

normal("<leader>gs", function()
  if require("pack").load("vim-fugitive") and vim.fn.exists(":Git") == 2 then
    vim.cmd("Git")
  else
    vim.notify("Install Fugitive with :DotfilesInstallPlugins.", vim.log.levels.WARN)
  end
end, "Git status (Fugitive)")
