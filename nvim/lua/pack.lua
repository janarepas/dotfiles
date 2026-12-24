-- Only explicit installation contacts GitHub. Ordinary startup stays offline.
local theme = {
  src = "https://github.com/folke/tokyonight.nvim",
  version = "cdc07ac78467a233fd62c493de29a17e0cf2b2b6",
}

local signs = {
  src = "https://github.com/lewis6991/gitsigns.nvim",
  version = "dd3f588bacbeb041be6facf1742e42097f62165d",
}

local plenary = {
  src = "https://github.com/nvim-lua/plenary.nvim",
  version = "74b06c6c75e4eeb3108ec01852001636d85a932b",
}

local telescope = {
  src = "https://github.com/nvim-telescope/telescope.nvim",
  version = "7d324792b7943e4aa16ad007212e6acc6f9fe335",
}

local function load_signs()
  if not pcall(vim.cmd.packadd, "gitsigns.nvim") then return end
  local ok, err = pcall(function() require("gitsigns").setup() end)
  if not ok then vim.notify(tostring(err), vim.log.levels.WARN) end
end

local function load_theme()
  local loaded = pcall(vim.cmd.packadd, "tokyonight.nvim")
  if not loaded then
    return false
  end
  local ok, tokyonight = pcall(require, "tokyonight")
  if not ok then
    return false
  end
  local configured, err = pcall(function()
    tokyonight.setup({
      transparent = true,
      styles = { sidebars = "transparent", floats = "transparent" },
    })
    vim.cmd.colorscheme("tokyonight-night")
  end)
  if not configured then
    pcall(vim.cmd.colorscheme, "default")
    vim.notify("TokyoNight could not load: " .. tostring(err), vim.log.levels.WARN)
  end
  return configured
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
  local ok, err = pcall(vim.pack.add, { theme, signs, plenary, telescope }, { load = false })
  if not ok then
    vim.notify("Plugin installation failed: " .. tostring(err), vim.log.levels.ERROR)
    return
  end
  load_signs()
  if not load_theme() then
    vim.notify("Theme unavailable; restart Neovim after installation.", vim.log.levels.WARN)
  end
end, { desc = "Install the pinned plugins (requires network)" })

load_theme()
load_signs()
