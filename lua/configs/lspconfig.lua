require("nvchad.configs.lspconfig").defaults()

-- local old_servers = {
--   "astro",
--   "ts_ls",
--   "clangd",
--   "jdtls",
--   "hls",
--   "prismals",
--   "tailwindcss",
--   "sqlls",
-- }

-- Per-server settings live in after/lsp/<name>.lua
local servers = {
  "html",
  "cssls",
  "lua_ls",
  "bashls",
  "nil_ls", -- Nix (formatting is alejandra via conform)
  "ty",
  "ruff",
  "jdtls",
  "glsl_analyzer",
  "ruby_lsp",
  "herb_ls", -- ERB-aware HTML (npm i -g @herb-tools/language-server)
}

-- Diagnostic display --

local severity = vim.diagnostic.severity
local diagnostic_icons = {
  [severity.ERROR] = "󰅙",
  [severity.WARN] = "⚠",
  [severity.INFO] = "󰋼",
  [severity.HINT] = "󰌵",
}
local virtual_text_hl = {
  [severity.ERROR] = "DiagnosticVirtualTextError",
  [severity.WARN] = "DiagnosticVirtualTextWarn",
  [severity.INFO] = "DiagnosticVirtualTextInfo",
  [severity.HINT] = "DiagnosticVirtualTextHint",
}

-- <hl>Emphasis (bold) / <hl>Source (italic) variants; rebuilt when the theme changes
local function define_styled_hls()
  for _, base in pairs(virtual_text_hl) do
    local hl = vim.api.nvim_get_hl(0, { name = base, link = false })
    vim.api.nvim_set_hl(0, base .. "Emphasis", vim.tbl_extend("force", hl, { bold = true }))
    vim.api.nvim_set_hl(0, base .. "Source", vim.tbl_extend("force", hl, { italic = true }))
  end
end
define_styled_hls()

local hl_group = vim.api.nvim_create_augroup("user_styled_diagnostic_hls", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", { group = hl_group, callback = define_styled_hls })
-- base46 theme switches don't fire ColorScheme
vim.api.nvim_create_autocmd("User", { group = hl_group, pattern = "NvThemeReload", callback = define_styled_hls })

-- `quoted` names in bold, [source] in italics
local function message_chunks(diagnostic)
  local hl = virtual_text_hl[diagnostic.severity]
  local bold = hl .. "Emphasis"
  local text = diagnostic.message:match("[^\n]*"):gsub("%.%s*$", "")

  local chunks = {}
  local pos = 1
  for before, quoted, next_pos in text:gmatch "()`([^`]+)`()" do
    if before > pos then
      table.insert(chunks, { text:sub(pos, before - 1), hl })
    end
    table.insert(chunks, { quoted, bold })
    pos = next_pos
  end
  if pos <= #text then
    table.insert(chunks, { text:sub(pos), hl })
  end

  if diagnostic.source then
    local italic = hl .. "Source"
    table.insert(chunks, { " ", hl })
    table.insert(chunks, { "[" .. diagnostic.source:gsub("%.$", "") .. "]", italic })
  end
  return chunks
end

-- Built-in virtual_text can't highlight part of a message
vim.diagnostic.handlers.styled_virtual_text = {
  show = function(namespace, bufnr, diagnostics, _)
    if not vim.api.nvim_buf_is_loaded(bufnr) then
      return
    end
    local ns = vim.diagnostic.get_namespace(namespace)
    ns.user_data.styled_virtual_text_ns = ns.user_data.styled_virtual_text_ns
      or vim.api.nvim_create_namespace("styled_virtual_text_" .. ns.name)
    local extmark_ns = ns.user_data.styled_virtual_text_ns
    vim.api.nvim_buf_clear_namespace(bufnr, extmark_ns, 0, -1)

    local by_line = {}
    for _, d in ipairs(diagnostics) do
      by_line[d.lnum] = by_line[d.lnum] or {}
      table.insert(by_line[d.lnum], d)
    end

    local line_count = vim.api.nvim_buf_line_count(bufnr)
    for lnum, line_diagnostics in pairs(by_line) do
      table.sort(line_diagnostics, function(a, b)
        return a.severity < b.severity
      end)
      local chunks = { { "  " } }
      for _, d in ipairs(line_diagnostics) do
        local hl = virtual_text_hl[d.severity]
        table.insert(chunks, { "  " .. diagnostic_icons[d.severity] .. " ", hl })
        vim.list_extend(chunks, message_chunks(d))
      end
      vim.api.nvim_buf_set_extmark(bufnr, extmark_ns, math.min(lnum, line_count - 1), 0, {
        virt_text = chunks,
        hl_mode = "combine",
      })
    end
  end,
  hide = function(namespace, bufnr)
    local ns = vim.diagnostic.get_namespace(namespace)
    if ns.user_data.styled_virtual_text_ns and vim.api.nvim_buf_is_valid(bufnr) then
      vim.api.nvim_buf_clear_namespace(bufnr, ns.user_data.styled_virtual_text_ns, 0, -1)
    end
  end,
}

vim.diagnostic.config {
  -- see :help vim.diagnostic.config()
  virtual_text = false,
  styled_virtual_text = true,
  signs = { text = diagnostic_icons },
  float = {
    format = function(diagnostic)
      return (diagnostic.message:gsub("`", ""))
    end,
  },
  -- update_in_insert = false,
  severity_sort = true,
}
-- End of diagnostic display

vim.lsp.enable(servers)
