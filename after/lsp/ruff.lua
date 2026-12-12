-- Unused code as hints (like Pyright), drop "help:" text, shorten unused import paths
local UNNECESSARY_TAG = vim.lsp.protocol.DiagnosticTag.Unnecessary
local HINT = vim.lsp.protocol.DiagnosticSeverity.Hint

local function clean_diagnostics(diagnostics)
  for _, d in ipairs(diagnostics or {}) do
    if d.code == "F401" or d.code == "F841" or vim.list_contains(d.tags or {}, UNNECESSARY_TAG) then
      d.severity = HINT
    end
    d.message = d.message:gsub("%s*\n+help:.*$", "")
    if d.code == "F401" then
      d.message = d.message:gsub("`[%w_.]+%.([%w_]+)`", "`%1`")
    end
  end
end

return {
  init_options = {
    settings = {
      -- Editor only; conform still organises imports
      lint = { ignore = { "I001" } },
      -- ty already reports these; avoid duplicates
      showSyntaxErrors = false,
    },
  },
  -- Hover comes from ty
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
  handlers = {
    ["textDocument/publishDiagnostics"] = function(err, result, ctx)
      if result then
        clean_diagnostics(result.diagnostics)
      end
      return vim.lsp.handlers["textDocument/publishDiagnostics"](err, result, ctx)
    end,
    ["textDocument/diagnostic"] = function(err, result, ctx)
      if result then
        clean_diagnostics(result.items)
      end
      return vim.lsp.handlers["textDocument/diagnostic"](err, result, ctx)
    end,
  },
}
