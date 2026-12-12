return {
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
}
