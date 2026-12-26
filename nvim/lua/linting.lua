-- Linters may execute project code. Automatic linting is opt-in per project,
-- for the current editor session only. :Lint explicitly runs a single check.
local trusted = {}
local by_ft = {
  sh = { "shellcheck" },
  python = { "ruff" },
  javascript = { "eslint" },
  javascriptreact = { "eslint" },
  typescript = { "eslint" },
  typescriptreact = { "eslint" },
  css = { "stylelint" },
  scss = { "stylelint" },
}
local function project_root()
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then return nil end
  local root = vim.fs.root(0, { { "package.json", "pyproject.toml", ".git" } })
  return vim.uv.fs_realpath(root or vim.fs.dirname(name))
end

local function run(automatic)
  if vim.bo.buftype ~= "" or vim.b.dotfiles_private_name then return end
  local root = project_root()
  if not root or (automatic and not trusted[root]) then return end
  local names = by_ft[vim.bo.filetype]
  if not names then
    if not automatic then vim.notify("No extra linter configured for this filetype.") end
    return
  end
  if not require("pack").load("nvim-lint") then
    if not automatic then vim.notify("Install nvim-lint with :DotfilesInstallPlugins.") end
    return
  end
  local lint = require("lint")
  local available = {}
  for _, name in ipairs(names) do
    local local_bin = root .. "/node_modules/.bin/" .. name
    if vim.fn.executable(local_bin) == 1 or vim.fn.executable(name) == 1 then
      table.insert(available, name)
    end
  end
  if #available > 0 then
    lint.try_lint(available, { cwd = root })
  elseif not automatic then
    vim.notify("Linter missing: " .. table.concat(names, ", "), vim.log.levels.WARN)
  end
end

vim.api.nvim_create_user_command("Lint", function() run(false) end, { desc = "Run configured linter once" })
vim.api.nvim_create_user_command("LintEnable", function()
  local root = project_root()
  if not root then return end
  trusted[root] = true
  vim.notify("Automatic linting enabled for this session: " .. root)
end, { desc = "Trust current project for lint on save" })
vim.api.nvim_create_user_command("LintDisable", function()
  local root = project_root()
  if root then trusted[root] = nil end
end, { desc = "Stop automatic linting for this project" })
vim.keymap.set("n", "<leader>vl", "<cmd>Lint<cr>", { desc = "Run linter" })
vim.api.nvim_create_autocmd("BufWritePost", {
  group = vim.api.nvim_create_augroup("DotfilesLint", { clear = true }),
  callback = function() run(true) end,
})
