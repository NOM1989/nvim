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

local servers = {
  html = {},
  cssls = {},
  lua_ls = {},
  bashls = {},
  -- Nix (formatting is alejandra via conform)
  nil_ls = {},

  -- pyright = {
  --   settings = {
  --     pyright = {
  --       -- Using Ruff's import organiser instead
  --       disableOrganizeImports = true,
  --       disableTaggedHints = false,
  --     },
  --   },
  -- },
  ty = {},
  ruff = {}, -- see after/lsp/ruff.lua

  jdtls = {
    -- Course code has no build file, so root on nvim's cwd (open nvim inside the
    -- program folder, e.g. ch6_light) so sibling packages like gmaths resolve.
    -- The default would fall back to .git and root at the top of the repo.
    root_dir = function(bufnr, on_dir)
      local build_markers = { "pom.xml", "build.gradle", "build.gradle.kts", "gradlew", "mvnw" }
      on_dir(vim.fs.root(bufnr, build_markers) or vim.fn.getcwd())
    end,
    -- jdtls >= 1.63 needs Java 25 to run itself (exits with code 13 on 21).
    -- Only the server process uses this; the launcher falls back to `java` if it's missing.
    cmd_env = { JAVA_HOME = "/usr/lib/jvm/java-25-openjdk-amd64" },
    settings = {
      java = {
        configuration = {
          -- Still compile/check course code against the system JDK 21
          runtimes = {
            { name = "JavaSE-21", path = "/usr/lib/jvm/java-21-openjdk-amd64", default = true },
          },
        },
        project = {
          -- Jars for build-file-less projects (VSCode's "Configure Classpath")
          referencedLibraries = { vim.fn.expand "~/jogl26/jogamp-fat.jar" },
          -- Without this jdtls guesses gmaths/ is its own source root, which
          -- breaks `import gmaths.*`. The root itself holds the default package.
          sourcePaths = { "." },
        },
      },
    },
  },

  glsl_analyzer = {},

  ruby_lsp = {
    init_options = {
      -- Use the RuboCop/Standard pinned in the project's Gemfile
      formatter = "auto",
      -- "rubocop" hands linting to RuboCop's own add-on, which reports
      -- diagnostics against stale text after edits (bogus offenses / cop
      -- crashes until restart). ruby-lsp's built-in integration stays in sync.
      linters = { "rubocop_internal" },
      addonSettings = {
        ["Ruby LSP Rails"] = { enablePendingMigrationsPrompt = false },
      },
    },
  },

  -- ERB-aware HTML (npm i -g @herb-tools/language-server)
  herb_ls = {},
}

-- Custom config --

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_attach_disable_ruff_hover", { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client == nil then
      return
    end
    if client.name == "ruff" then
      -- Disable hover in favor of ty
      client.server_capabilities.hoverProvider = false
    end
  end,
  desc = "LSP: Disable hover capability from Ruff",
})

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

local function styled_hl(base, suffix, attrs)
  local name = base .. suffix
  local hl = vim.api.nvim_get_hl(0, { name = base, link = false })
  vim.api.nvim_set_hl(0, name, vim.tbl_extend("force", hl, attrs))
  return name
end

-- `quoted` names in bold, [source] in italics
local function message_chunks(diagnostic)
  local hl = virtual_text_hl[diagnostic.severity]
  local bold = styled_hl(hl, "Emphasis", { bold = true })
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
    local italic = styled_hl(hl, "Source", { italic = true })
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

-- Config must come before enable: once nvim has started, enable() immediately
-- attaches to open buffers, so the server would launch without these opts.
for name, opts in pairs(servers) do
  vim.lsp.config(name, opts)
  vim.lsp.enable(name)
end
