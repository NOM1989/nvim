local options = {
  formatters_by_ft = {
    lua = { "stylua", lsp_format = "fallback" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    css = { "prettier" },
    html = { "prettier" },
    json = { "prettier" },
    astro = { "prettier" },
    python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
    bib = { "bibtex-tidy" },
    zsh = { "beautysh" },

    java = { "google-java-format" },
    glsl = { "clang-format" },
    nix = { "alejandra" },
    -- ruby-lsp runs RuboCop from the project's bundle
    ruby = { lsp_format = "prefer" },
    eruby = { "erb_format" },
  },

  formatters = {
    -- --aosp: 4-space indents instead of Google's 2
    ["google-java-format"] = { prepend_args = { "--aosp" } },
    ["beautysh"] = { prepend_args = { "--indent-size", "2" } },
  },

  -- Old ones:
  -- -- haml = { "haml_lint" },
  -- ["*"] = { "codespell" },

  -- format_on_save = {
  --   -- These options will be passed to conform.format()
  --   timeout_ms = 500,
  --   lsp_fallback = true,
  -- },
}

return options
