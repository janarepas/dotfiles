
-- Web development: HTML, CSS, JavaScript, JSON
-- Neovim 0.12+ built-in LSP, no additional plugins.

local servers = {
  html = {
    cmd = { "vscode-html-language-server", "--stdio" },
    filetypes = { "html" },
  },
  css = {
    cmd = { "vscode-css-language-server", "--stdio" },
    filetypes = { "css", "scss", "less" },
  },
  json = {
    cmd = { "vscode-json-language-server", "--stdio" },
    filetypes = { "json", "jsonc" },
  },
  ts_ls = {
    cmd = { "typescript-language-server", "--stdio" },
    filetypes = {
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
    },
  },
}

local completion = require("completion")
for name, config in pairs(servers) do
  if completion.enabled then config.capabilities = completion.capabilities end
  config.root_markers = { { "package.json", ".git" } }
  vim.lsp.config(name, config)
  if vim.fn.executable(config.cmd[1]) == 1 then vim.lsp.enable(name) end
end

-- Useful LSP shortcuts.
-- Neovim provides [d and ]d by default. Keep native gd and K outside LSP buffers.
-- Manual Prettier formatting, never automatic on save.
vim.api.nvim_create_user_command("Prettier", function()
  local filename = vim.api.nvim_buf_get_name(0)

  if filename == "" then
    vim.notify("Save the file first.", vim.log.levels.WARN)
    return
  end

  if vim.fn.executable("prettier") ~= 1 then
    vim.notify("Prettier is not installed.", vim.log.levels.ERROR)
    return
  end

  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local input = table.concat(lines, "\n") .. "\n"

  local result = vim.system({
    "prettier",
    "--stdin-filepath",
    filename,
  }, {
    stdin = input,
    text = true,
  }):wait()

  if result.code ~= 0 then
    vim.notify(result.stderr or "Prettier failed.",
      vim.log.levels.ERROR)
    return
  end

  local output = vim.split(result.stdout, "\n", { plain = true })

  if output[#output] == "" then
    table.remove(output)
  end

  if vim.deep_equal(lines, output) then return end
  local view = vim.fn.winsaveview()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, output)
  vim.fn.winrestview(view)
  vim.notify("Formatted with Prettier.")
end, { desc = "Format current file with Prettier" })

vim.keymap.set("n", "<leader>f", "<cmd>Prettier<cr>",
  { desc = "Format with Prettier" })

-- Automatic LSP completion
vim.opt.completeopt = { "menuone", "noselect", "popup" }

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("WebDevCompletion", {
    clear = true,
  }),
  callback = function(event)
    local function map(key, action, desc)
      vim.keymap.set("n", key, action, { buffer = event.buf, desc = desc })
    end
    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("K", vim.lsp.buf.hover, "Show documentation")
    map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>ca", vim.lsp.buf.code_action, "Code actions")
    map("<leader>vca", vim.lsp.buf.code_action, "Code actions")
    map("<leader>vrn", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>vrr", vim.lsp.buf.references, "References")
    map("<leader>vws", vim.lsp.buf.workspace_symbol, "Workspace symbols")
    map("<leader>vd", vim.diagnostic.open_float, "Show diagnostics")
    vim.keymap.set("i", "<C-h>", vim.lsp.buf.signature_help, { buffer = event.buf, desc = "Signature help" })
    local client = vim.lsp.get_client_by_id(event.data.client_id)

    if not completion.enabled and not vim.b[event.buf].dotfiles_private_name
      and client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, event.buf, {
        autotrigger = true,
      })
    end
  end,
})
