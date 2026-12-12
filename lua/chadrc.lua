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
    St_file = { fg = "black", bg = "nord_blue", bold = true },
    St_file_sep = { fg = "nord_blue", bg = "lightbg" },
  },

  hl_add = {
    St_lightbg_sep = { fg = "lightbg", bg = "statusline_bg" },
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
    order = {
      "file",
      "cwd",
      "git",
      "recording",
      "%=",
      "lsp_msg",
      "%=",
      "showcmd",
      "search",
      "diagnostics",
      "lsp",
      "file_pct",
    },
    modules = {
      recording = function()
        local register = vim.fn.reg_recording()
        if register ~= "" then
          return "@" .. register
        end
        return ""
      end,

      search = function()
        if vim.v.hlsearch == 0 then
          return ""
        end -- only while search highlight is active

        local ok, r = pcall(vim.fn.searchcount)
        if not ok or vim.tbl_isempty(r) then
          return ""
        end

        -- strip regex noise from */# searches; %% so statusline doesn't parse it
        local pat = vim.fn.getreg("/"):gsub("\\[<>vVcC]", "")
        if vim.fn.strchars(pat) > 20 then
          pat = vim.fn.strcharpart(pat, 0, 19) .. "…"
        end
        pat = pat:gsub("%%", "%%%%")
        if r.incomplete == 1 then -- timed out
          return string.format("%%#St_gitIcons#%s [?/??]", pat)
        elseif r.incomplete == 2 then -- max count exceeded
          if r.total > r.maxcount and r.current > r.maxcount then
            return string.format("%%#St_gitIcons#%s [>%d/>%d]", pat, r.current, r.total)
          elseif r.total > r.maxcount then
            return string.format("%%#St_gitIcons#%s [%d/>%d]", pat, r.current, r.total)
          end
        end
        return string.format("%%#St_gitIcons#%s [%d/%d]", pat, r.current, r.total)
      end,

      cwd = function()
        if vim.o.columns <= 85 then
          return ""
        end
        local name = vim.uv.cwd()
        name = name:match "([^/\\]+)[/\\]*$" or name
        return "%#St_cwd_text# 󰉋 " .. name .. " %#St_lightbg_sep#"
      end,

      -- Language servers, then linters (servers without go-to-definition, e.g. ruff)
      lsp = function()
        local bufnr = require("nvchad.stl.utils").stbufnr()
        local servers, linters = {}, {}
        for _, client in ipairs(vim.lsp.get_clients { bufnr = bufnr }) do
          local group = client:supports_method("textDocument/definition", bufnr) and servers or linters
          table.insert(group, client.name)
        end

        local wide = vim.o.columns > 100
        local parts = {}
        local function add(icon, gap, names)
          if #names > 0 then
            table.insert(parts, icon .. (wide and gap .. table.concat(names, ", ") or ""))
          end
        end
        add("\u{f085}", "  ", servers)
        add("·", " ", linters)
        local out = #parts > 0 and " " .. table.concat(parts, " ") .. " " or ""
        return out ~= "" and "%#St_Lsp#" .. out or ""
      end,

      showcmd = "%#St_gitIcons#%S ",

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
      file_pct = "%#St_lightbg_sep#%#St_pos_text# %p%% ",
    },
  },
}

return M
