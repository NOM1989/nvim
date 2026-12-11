-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

---@type ChadrcConfig
local M = {}

M.base46 = {
  theme = "bearded-arc",

  -- hl_override = {
  -- 	Comment = { italic = true },
  -- 	["@comment"] = { italic = true },
  -- },

  -- Give the winbar (dropbar breadcrumbs) the statusline's background so it
  -- stands apart from the buffer; dimmer text in non-focused windows
  hl_override = {
    WinBar = { bg = "statusline_bg" },
    WinBarNC = { bg = "statusline_bg", fg = "grey_fg" },
  },

  hl_add = {
    llama_hl_fim_hint = { fg = "grey_fg", italic = true },
    llama_hl_fim_info = { fg = "light_grey" },
  },
}

M.nvdash = {
  -- Don't load nvdash for scratch buffers
  load_on_startup = not vim.env.NVIM_SCRATCH,
  header = {
    "███╗   ██╗ ██████╗ ███╗   ███╗",
    "████╗  ██║██╔═══██╗████╗ ████║",
    "██╔██╗ ██║██║   ██║██╔████╔██║",
    "██║╚██╗██║██║   ██║██║╚██╔╝██║",
    "██║ ╚████║╚██████╔╝██║ ╚═╝ ██║",
    "╚═╝  ╚═══╝ ╚═════╝ ╚═╝     ╚═╝",
    "                              ",
    "         Welcome back         ",
    "                              ",
    -- "     Powered By  eovim    ",
    -- "         Nick  Michau         ",
    -- "                              ",
  },

  buttons = {
    { txt = "  Restore Session", keys = "qs", cmd = ":lua require('persistence').load()" },
    { txt = "  Find File", keys = "ff", cmd = "Telescope find_files" },
    -- { txt = "  Recent Files", keys = "fo", cmd = "Telescope oldfiles" },
    { txt = "󰈭  Find Word", keys = "fw", cmd = "Telescope live_grep" },
    { txt = "󱥚  Themes", keys = "th", cmd = ":lua require('nvchad.themes').open()" },
    { txt = "  Mappings", keys = "ch", cmd = "NvCheatsheet" },

    { txt = "─", hl = "NvDashFooter", no_gap = true, rep = true },

    {
      txt = function()
        local stats = require("lazy").stats()
        local ms = math.floor(stats.startuptime) .. " ms"
        return " Loaded " .. stats.loaded .. "/" .. stats.count .. " plugins in " .. ms
      end,
      hl = "NvDashFooter",
      no_gap = true,
    },

    { txt = "─", hl = "NvDashFooter", no_gap = true, rep = true },
  },
}
M.ui = {
  tabufline = {
    enabled = false,
    lazyload = false,
    order = { "treeOffset", "buffers", "tabs" },
  },
  cmp = {
    lspkind_text = true,
    style = "atom", -- default/flat_light/flat_dark/atom/atom_colored
    format_colors = {
      tailwind = false,
    },
  },
  statusline = {
    order = { "file", "git", "%=", "lsp_msg", "%=", "diagnostics", "lsp", "cwd", "file_pct" },
    modules = {
      -- File path relative to the project (cwd), showing at most the two
      -- parent directories, e.g. source/source/file; just the name at the root
      file = function()
        local utils = require "nvchad.stl.utils"
        local sep_r = utils.separators[require("nvconfig").ui.statusline.separator_style or "default"].right
        local icon, name = unpack(utils.file())
        local path = vim.api.nvim_buf_get_name(utils.stbufnr())

        if path ~= "" then
          local rel = vim.fs.relpath(vim.uv.cwd(), path) or path
          local parts = vim.split(rel, "/", { trimempty = true })
          name = table.concat(parts, "/", math.max(1, #parts - 2))
        end

        return "%#St_file# " .. icon .. " " .. name .. " %#St_file_sep#" .. sep_r
      end,
      file_pct = "%#St_pos_sep#%#St_pos_icon# %#St_pos_text# %p%% ",
    },
  },
}

return M
