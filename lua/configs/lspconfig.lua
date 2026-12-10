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

  pyright = {
    settings = {
      pyright = {
        -- Using Ruff's import organiser instead
        disableOrganizeImports = true,
      },
    },
  },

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
      -- Disable hover in favor of Pyright
      client.server_capabilities.hoverProvider = false
    end
  end,
  desc = "LSP: Disable hover capability from Ruff",
})

-- custom diagnostic format, not sure why this didnt work in init.lua but here we are.
local diagnostic_formatter = function(diagnostic)
  -- gsub is to remove a . if present at end of source
  return string.format("%s [%s]", diagnostic.message, diagnostic.source:gsub("%.$", ""))
end

vim.diagnostic.config {
  -- see :help vim.diagnostic.config()
  virtual_text = {
    format = diagnostic_formatter,
  },
  signs = true,
  -- update_in_insert = false,
  severity_sort = true,
}
-- End of custom format

-- Config must come before enable: once nvim has started, enable() immediately
-- attaches to open buffers, so the server would launch without these opts.
for name, opts in pairs(servers) do
  vim.lsp.config(name, opts) -- nvim v0.11.0 or above required
  vim.lsp.enable(name) -- nvim v0.11.0 or above required
end
