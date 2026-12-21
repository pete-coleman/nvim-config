local config = {
  debuggers = {
    "netcoredbg",
  },
  formatters = {
    "prettierd",
    "stylua",
  },
  linters = {
    "eslint_d",
    "markdownlint",
  },
  lsp_servers = {
    "clangd",
    "gopls",
    "lua_ls",
    "pyright",
    "rust_analyzer",
    "phpactor",
    "powershell_es",
    "sqlls",
    "ts_ls",
  },
}

-- Keep every tool in the plan: conditions are rechecked by :MasonToolsInstall.
config.ensure_installed = vim.iter({ config.debuggers, config.formatters, config.linters, config.lsp_servers })
  :flatten()
  :map(require("plugins.mason.prerequisites").install_entry)
  :totable()

return config
