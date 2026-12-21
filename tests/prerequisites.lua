-- Run with -u NONE; never loads plugins or installs tools.
local root = assert(vim.env.NVIM_CONFIG_UNDER_TEST)
package.path = root .. "/lua/?.lua;" .. root .. "/lua/?/init.lua;" .. package.path

local available = {}
local notices = {}
vim.fn.executable = function(command)
  return available[command] and 1 or 0
end
vim.notify_once = function(message)
  notices[message] = true
end
vim.lsp.config = {}
local prerequisites = require "plugins.mason.prerequisites"
local config = require "plugins.mason.config"
local entries = {}
for _, entry in ipairs(config.ensure_installed) do
  entries[type(entry) == "table" and entry[1] or entry] = entry
end
assert(#config.ensure_installed == 14, "No tools should disappear from the install plan")

for _, tool in ipairs { "clangd", "lua_ls", "rust_analyzer", "stylua", "netcoredbg", "powershell_es" } do
  assert(entries[tool] == tool, tool .. " should remain independently installable")
end

for _, tool in ipairs { "gopls", "phpactor", "prettierd", "eslint_d", "markdownlint", "pyright", "sqlls", "ts_ls" } do
  assert(not entries[tool].condition(), tool .. " should wait for its runtime")
end
assert(next(notices), "Skipped installs should explain how to retry")

available = { node = true }
assert(not entries.ts_ls.condition(), "npm is also required to install Node-based tools")
available.npm = true
assert(entries.ts_ls.condition(), "Conditions must be rechecked without reloading the config")
for _, tool in ipairs { "prettierd", "eslint_d", "markdownlint", "pyright", "sqlls" } do
  assert(entries[tool].condition())
end
available.go = true
available.php = true
assert(entries.gopls.condition())
assert(entries.phpactor.condition())

available = {}
assert(vim.deep_equal(prerequisites.excluded_servers(), { "gopls", "phpactor", "powershell_es", "pyright", "sqlls", "ts_ls" }))
available = { node = true, go = true, php = true, pwsh = true }
assert(#prerequisites.excluded_servers() == 0, "npm is not needed to start installed servers")
available.pwsh = nil
available["powershell.exe"] = true
vim.lsp.config.powershell_es = { shell = "powershell.exe" }
assert(#prerequisites.excluded_servers() == 0, "Respect a configured PowerShell host")

local mason = require "plugins.mason"
local options = mason[1].dependencies[2].opts()
assert(vim.deep_equal(options.automatic_enable, { exclude = {} }), "Keep Mason automatic activation")
available.node = nil
assert(vim.tbl_contains(mason[1].dependencies[2].opts().automatic_enable.exclude, "ts_ls"))

available = {}
assert(not prerequisites.roslyn_available())
for _, command in ipairs { "roslyn-language-server", "Microsoft.CodeAnalysis.LanguageServer" } do
  available = { [command] = true }
  assert(prerequisites.roslyn_available(), "Accept either upstream Roslyn executable")
end
vim.lsp.config.roslyn_ls = { cmd = { "dotnet", "/custom/server.dll" } }
assert(not prerequisites.roslyn_available())
available.dotnet = true
assert(prerequisites.roslyn_available(), "Respect custom Roslyn commands")
vim.lsp.config.roslyn_ls = { cmd = function() end }
assert(prerequisites.roslyn_available(), "Do not override a custom RPC factory")

-- Exercise the actual LSP setup without loading plugins or scheduling callbacks.
vim.schedule_wrap = function(callback)
  return callback
end
vim.diagnostic.config = function() end
vim.api.nvim_create_autocmd = function() end
local enabled = {}
vim.lsp.enable = function(server)
  table.insert(enabled, server)
end
local lsp = require("plugins.lsp")[1]
local opts = { inlay_hints = {}, folds = {}, codelens = {}, diagnostics = {} }
vim.lsp.config.roslyn_ls = nil
available = {}
lsp.config(nil, opts)
assert(#enabled == 0, "Do not enable missing Roslyn")
available["roslyn-language-server"] = true
lsp.config(nil, opts)
assert(vim.deep_equal(enabled, { "roslyn_ls" }))

print "Neovim prerequisite checks passed"
