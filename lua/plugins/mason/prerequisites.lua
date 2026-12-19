local M = {}

local install_requirements = {
  gopls = { "go" },
  phpactor = { "php" },
  prettierd = { "node", "npm" },
  eslint_d = { "node", "npm" },
  markdownlint = { "node", "npm" },
  pyright = { "node", "npm" },
  sqlls = { "node", "npm" },
  ts_ls = { "node", "npm" },
}

local server_requirements = {
  gopls = "go",
  phpactor = "php",
  pyright = "node",
  sqlls = "node",
  ts_ls = "node",
}

function M.install_entry(tool)
  local requirements = install_requirements[tool]
  if not requirements then
    return tool
  end
  return { tool, condition = function()
    for _, command in ipairs(requirements) do
      if vim.fn.executable(command) ~= 1 then
        vim.notify_once(
          "Mason: missing " .. command .. "; dependent installs skipped. Install the runtime, then run :MasonToolsInstall.",
          vim.log.levels.INFO
        )
        return false
      end
    end
    return true
  end }
end

function M.excluded_servers()
  local excluded = {}
  for server, command in pairs(server_requirements) do
    if vim.fn.executable(command) ~= 1 then
      table.insert(excluded, server)
    end
  end
  -- Respect nvim-lspconfig's configurable PowerShell host.
  local powershell = vim.lsp.config.powershell_es or {}
  if vim.fn.executable(powershell.shell or "pwsh") ~= 1 then
    table.insert(excluded, "powershell_es")
  end
  table.sort(excluded)
  return excluded
end

function M.roslyn_available()
  local roslyn = vim.lsp.config.roslyn_ls or {}
  if type(roslyn.cmd) == "table" then
    return vim.fn.executable(roslyn.cmd[1]) == 1
  end
  -- A custom RPC factory owns its own startup checks.
  if type(roslyn.cmd) == "function" then
    return true
  end
  return vim.fn.executable "Microsoft.CodeAnalysis.LanguageServer" == 1 or vim.fn.executable "roslyn-language-server" == 1
end

return M
