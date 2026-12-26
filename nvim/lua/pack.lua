-- Pinned optional plugins. Only the explicit install command uses the network.
local specs = {
  { src = "https://github.com/lewis6991/gitsigns.nvim", version = "dd3f588bacbeb041be6facf1742e42097f62165d" },
  { src = "https://github.com/ibhagwan/fzf-lua", version = "eabc3960f3b6748f4d799ab7d5774538b5150f4c" },
  { src = "https://github.com/tpope/vim-fugitive", version = "3b753cf8c6a4dcde6edee8827d464ba9b8c4a6f0" },
  { src = "https://github.com/hrsh7th/nvim-cmp", version = "fe29aba4117227a6df637bc41e4b4fb4e98864a0" },
  { src = "https://github.com/hrsh7th/cmp-nvim-lsp", version = "cd4ee08a988deb47ac3726f418fb27fe1a95729d" },
  { src = "https://github.com/hrsh7th/cmp-buffer", version = "b74fab3656eea9de20a9b8116afa3cfc4ec09657" },
  { src = "https://github.com/hrsh7th/cmp-path", version = "c642487086dbd9a93160e1679a1327be111cbc25" },
  { src = "https://github.com/mfussenegger/nvim-lint", version = "232133d6aac0863e839abd81260c37da4c03f051" },
}

local M = {}
function M.load(name)
  return pcall(vim.cmd.packadd, name)
end

local function load_signs()
  if not M.load("gitsigns.nvim") then return end
  local ok, err = pcall(function() require("gitsigns").setup() end)
  if not ok then vim.notify(tostring(err), vim.log.levels.WARN) end
end

vim.api.nvim_create_user_command("DotfilesInstallPlugins", function()
  if not (vim.pack and vim.pack.add) then
    vim.notify("Plugin installation requires Neovim 0.12+.", vim.log.levels.ERROR)
    return
  end
  if vim.fn.executable("git") ~= 1 then
    vim.notify("Install Git before installing plugins.", vim.log.levels.ERROR)
    return
  end
  local ok, err = pcall(vim.pack.add, specs, { load = false })
  if not ok then
    vim.notify("Plugin installation failed: " .. tostring(err), vim.log.levels.ERROR)
    return
  end
  vim.notify("Pinned plugins installed. Restart Neovim to activate all features.")
end, { desc = "Install the pinned plugins (requires network)" })

load_signs()
return M
