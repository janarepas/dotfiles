-- Use nvim-cmp when all sources are installed; keep native LSP as a fallback.
local M = { enabled = false }
local pack = require("pack")

for _, name in ipairs({ "nvim-cmp", "cmp-nvim-lsp", "cmp-buffer", "cmp-path" }) do
  if not pack.load(name) then return M end
end

local ok, cmp = pcall(require, "cmp")
if not ok then return M end
local configured, err = pcall(function()
  cmp.setup({
    enabled = function()
      return vim.bo.buftype == "" and not vim.b.dotfiles_private_name
    end,
    snippet = {
      expand = function(args) vim.snippet.expand(args.body) end,
    },
    preselect = cmp.PreselectMode.None,
    completion = { completeopt = "menu,menuone,noselect" },
    mapping = cmp.mapping.preset.insert({
      ["<C-n>"] = cmp.mapping.select_next_item(),
      ["<C-p>"] = cmp.mapping.select_prev_item(),
      ["<C-Space>"] = cmp.mapping.complete(),
      ["<C-y>"] = cmp.mapping.confirm({ select = false }),
      ["<C-e>"] = cmp.mapping.abort(),
    }),
    sources = cmp.config.sources({
      { name = "nvim_lsp" },
      { name = "path" },
    }, {
      { name = "buffer", option = { get_bufnrs = function()
        if vim.b.dotfiles_private_name then return {} end
        return { vim.api.nvim_get_current_buf() }
      end } },
    }),
  })
  M.capabilities = require("cmp_nvim_lsp").default_capabilities()
end)
M.enabled = configured
if not configured then
  vim.notify("Completion setup failed: " .. tostring(err), vim.log.levels.WARN)
end
return M
