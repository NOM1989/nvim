-- dropbar starts disabled; toggled on/off with <Leader>\ (see dropbar.nvim spec below)
local dropbar_enabled = false

return {
  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },

  -- These are some examples, uncomment them if you want to see them work!
  {
    "neovim/nvim-lspconfig",
    -- Must use `config` here over `require`.
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- blink.cmp (also disables nvim-cmp)
  { import = "nvchad.blink.lazyspec" },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "vim",
        "lua",
        "vimdoc",
        "html",
        "css",
        "python",
        "markdown",
        "markdown_inline",
        "java",
        "glsl",
        "nix",
        "ruby",
        "embedded_template",
        "yaml",
        "javascript",
        "scss",
        "sql",
        "bash",
      },
    },
  },

  -- Don't need as:
  -- normal H toggles dotfiles
  -- normal I toggles gitignore
  -- {
  --   "nvim-treesitter/nvim-treesitter",
  --   opts = { filters = { dotfiles = false } },
  -- },

  -- pretty diagnostics panel
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
  },

  -- Persistence for nvim sessions (per workspace)
  {
    "folke/persistence.nvim",
    event = "BufReadPre", -- this will only start session saving when an actual file was opened
    opts = {},
  },

  -- { "nvzone/menu", lazy = true },

  -- Rails navigation: :A/:R alternates, gf on partials, :Emodel, :Rails
  -- Not lazy-loaded by ft, or it misses Rails app detection on the first buffer
  { "tpope/vim-rails", lazy = false },

  -- Auto-insert `end` after def/do/if/class
  {
    "RRethy/nvim-treesitter-endwise",
    event = { "BufReadPost", "BufNewFile" },
  },

  -- Overrides NvChad's config to also enable friendly-snippets' Rails/RSpec sets
  {
    "L3MON4D3/LuaSnip",
    config = function(_, opts)
      require("luasnip").config.set_config(opts)
      require "nvchad.configs.luasnip"
      require("luasnip").filetype_extend("ruby", { "rails", "rspec" })
    end,
  },

  -- {
  --   "supermaven-inc/supermaven-nvim",
  --   lazy = true,
  --   event = "InsertEnter",
  --   config = function()
  --     require("supermaven-nvim").setup {
  --       keymaps = {
  --         accept_suggestion = "<C-Tab>",
  --         clear_suggestion = "<C-]>",
  --         accept_word = "<C-j>",
  --       },
  --     }
  --   end,
  -- },

  {
    "saghen/blink.cmp",
    opts = {
      cmdline = {
        completion = {
          menu = { auto_show = true },
          list = { selection = { preselect = false, auto_insert = true } },
        },
        sources = function()
          local type = vim.fn.getcmdtype()
          if type == "/" or type == "?" then
            return { "buffer" }
          end
          if type == ":" then
            -- skip completion for :Man and :! (slow / noisy)
            local line = vim.fn.getcmdline()
            if line:match "^%s*Man%s" or line:match "^%s*!" then
              return {}
            end
            return { "cmdline", "path" }
          end
          return {}
        end,
      },
    },
  },

  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    -- dependencies = { "nvim-treesitter/nvim-treesitter", "echasnovski/mini.nvim" }, -- if you use the mini.nvim suite
    -- dependencies = { 'nvim-treesitter/nvim-treesitter', 'echasnovski/mini.icons' }, -- if you use standalone mini plugins
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" }, -- if you prefer nvim-web-devicons
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {
      completions = { blink = { enabled = true } },
    },
  },

  -- {
  --   "folke/flash.nvim",
  --   event = "VeryLazy",
  --   ---@type Flash.Config
  --   opts = {},
  --   -- stylua: ignore
  --   keys = {
  --     { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
  --     { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
  --     { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
  --     -- { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
  --     -- { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
  --   },
  -- },

  -- Disable an NvChad default
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    ---@module "ibl"
    ---@type ibl.config
    opts = {},
    enabled = false,
  },

  -- lazy.nvim
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      indent = {
        enabled = true,
        -- chunk = { enabled = true, char = {
        --   corner_top = "╭",
        --   corner_bottom = "╰",
        -- } },
      },
      -- scroll = { enabled = true },
      -- bigfile = { enabled = true },
      lazygit = { enabled = true },
    },
    keys = {
      {
        "<space>l",
        function()
          require("snacks").lazygit.open()
        end,
        desc = "Open Lazygit",
      },
    },
  },

  {
    "kylechui/nvim-surround",
    version = "^3.0.0", -- Use for stability; omit to use `main` branch for the latest features
    event = "VeryLazy",
    config = function()
      require("nvim-surround").setup {
        -- Configuration here, or leave empty to use defaults
      }
    end,
  },

  -- {
  --   "eandrju/cellular-automaton.nvim",
  --   event = "VeryLazy",
  -- },

  {
    "sphamba/smear-cursor.nvim",
    event = "InsertEnter",
    opts = {
      -- Smear cursor when switching buffers or windows.
      smear_between_buffers = false,

      -- Smear cursor when moving within line or to neighbor lines.
      -- Use `min_horizontal_distance_smear` and `min_vertical_distance_smear` for finer control
      smear_between_neighbor_lines = true,

      -- Draw the smear in buffer space instead of screen space when scrolling
      scroll_buffer_space = true,

      -- Set to `true` if your font supports legacy computing symbols (block unicode symbols).
      -- Smears and particles will look a lot less blocky.
      legacy_computing_symbols_support = false,

      -- Smear cursor in insert mode.
      -- See also `vertical_bar_cursor_insert_mode` and `distance_stop_animating_vertical_bar`.
      smear_insert_mode = false,
      smear_to_cmd = false,

      -- frame rate
      time_interval = 8, -- milliseconds

      filetypes_disabled = { "NvimTree" },

      delay_disable = 150, -- milliseconds

      particles_enabled = true,
      stiffness = 1,
      trailing_stiffness = 1,
      damping = 1,
      gradient_exponent = 0,
      gamma = 2.2,

      max_length = 1,
      max_length_insert_mode = 1,

      never_draw_over_target = true, -- if you want to actually see under the cursor
      hide_target_hack = true, -- same

      particle_spread = 1,
      particles_per_second = 500,
      particles_per_length = 50,
      particle_max_lifetime = 800,
      particle_max_initial_velocity = 20,
      particle_velocity_from_cursor = 0.5,
      particle_damping = 0.15,
      particle_gravity = -50,
      min_distance_emit_particles = 12,
    },
  },

  {
    "ggml-org/llama.vim",
    event = "VeryLazy",
    init = function()
      vim.g.llama_config = {
        endpoint_fim = "http://192.168.0.146:8012/infill",

        auto_fim = true,
        show_info = 0, -- 1 = statusline, 2 = inline, 0 = off
        -- Note: 1 stomps NvChad's statusline: llama.vim does `set statusline=` to clear its own text, which resets to Neovim's builtin default instead of restoring the previous value

        -- context tuning
        n_prefix = 256,
        n_suffix = 64,
        n_predict = 128,
        ring_n_chunks = 16, -- cross-file chunks; raise on a fast model
        ring_chunk_size = 64,
        ring_scope = 1024,
        ring_update_ms = 1000,

        keymap_fim_trigger = "<C-f>",
        keymap_fim_accept_full = "<C-l>",
        keymap_fim_accept_line = "<C-Tab>",
        keymap_fim_accept_word = "<C-k>",
        keymap_inst_cancel = "", -- called from <Esc> mapping instead
      }
    end,
    config = function()
      -- Replay the startup file's BufEnter (fired before load) so its context is collected
      if vim.bo.buftype == "" then
        vim.cmd "doautocmd <nomodeline> llama BufEnter"
      end
    end,
  },

  {
    "Bekaboo/dropbar.nvim",
    -- no event/cmd/ft trigger: only loads when one of the keys below is pressed
    -- optional, but required for fuzzy finder support
    dependencies = {
      "nvim-telescope/telescope-fzf-native.nvim",
      build = "make",
    },
    keys = {
      {
        "<Leader>\\",
        function()
          dropbar_enabled = not dropbar_enabled
          local dropbar_utils = require "dropbar.utils"
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(win)
            if dropbar_enabled then
              dropbar_utils.bar.attach(buf, win)
            else
              vim.wo[win][0].winbar = ""
            end
          end
        end,
        desc = "Toggle dropbar",
      },
      {
        "<Leader>;",
        function()
          require("dropbar.api").pick()
        end,
        desc = "Pick symbols in winbar",
      },
      {
        "[;",
        function()
          require("dropbar.api").goto_context_start()
        end,
        desc = "Go to start of current context",
      },
      {
        "];",
        function()
          require("dropbar.api").select_next_context()
        end,
        desc = "Select next context",
      },
    },
    opts = {
      bar = {
        sources = function(buf, _)
          local sources = require "dropbar.sources"
          local utils = require "dropbar.utils"
          if vim.bo[buf].ft == "markdown" then
            return {
              sources.markdown,
            }
          end
          if vim.bo[buf].buftype == "terminal" then
            return {
              sources.terminal,
            }
          end
          return {
            utils.source.fallback {
              sources.lsp,
              sources.treesitter,
            },
          }
        end,
      },
    },
    config = function(_, opts)
      -- wrap the default `enable` check with the toggleable flag, so staying
      -- disabled also stops dropbar re-attaching itself on future buffer/window events
      local default_enable = require("dropbar.configs").opts.bar.enable
      opts.bar.enable = function(buf, win, info)
        return dropbar_enabled and default_enable(buf, win, info)
      end
      require("dropbar").setup(opts)
    end,
  },

  {
    "stevearc/oil.nvim",
    ---@module 'oil'
    ---@type oil.SetupOpts
    opts = {},
    -- Optional dependencies
    -- dependencies = { { "nvim-mini/mini.icons", opts = {} } },
    dependencies = { "nvim-tree/nvim-web-devicons" }, -- use if you prefer nvim-web-devicons
    -- Lazy loading is not recommended because it is very tricky to make it work correctly in all situations.
    lazy = false,
    -- Only enable when nvim is started with a directory argument (e.g. `nvim .`)
    cond = function()
      return vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1
    end,
  },

  {
    "serhez/bento.nvim",
    event = "BufEnter",
    config = function()
      require("bento").setup {
        -- your config options here
      }

      local api = require "bento.api"

      -- Register menu keymaps
      api.register_expand_key ";" -- Open/expand menu
      api.register_last_buffer_key ";" -- Label for last-accessed buffer
      api.register_collapse_key "<Esc>" -- Collapse/close menu
      api.register_prev_page_key "[" -- Previous page (pagination)
      api.register_next_page_key "]" -- Next page (pagination)

      -- Register built-in actions (using built-in action functions)
      -- with example keymaps and highlights
      api.register_action("open", {
        key = "<CR>",
        action = api.actions.open,
        hl = "DiagnosticVirtualTextHint",
      })
      api.register_action("delete", {
        key = "<BS>",
        action = api.actions.delete,
        hl = "DiagnosticVirtualTextError",
      })
      api.register_action("vsplit", {
        key = "|",
        action = api.actions.vsplit,
        hl = "DiagnosticVirtualTextInfo",
      })
      api.register_action("split", {
        key = "_",
        action = api.actions.split,
        hl = "DiagnosticVirtualTextInfo",
      })
      api.register_action("lock", {
        key = "*",
        action = api.actions.lock,
        hl = "DiagnosticVirtualTextWarn",
      })

      -- Set default action
      api.set_default_action "open"
    end,
  },
}
