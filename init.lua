vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"
vim.g.mapleader = " "

-- compat: nvim 0.13 removed vim.lsp.util._get_line_byte_from_position (replaced by vim.pos.lsp),
-- but NvChad's ui renamer still calls it. Remove once NvChad/ui is updated.
if not vim.lsp.util._get_line_byte_from_position and vim.pos and vim.pos.lsp then
  vim.lsp.util._get_line_byte_from_position = function(bufnr, position, position_encoding)
    return vim.pos.lsp(bufnr, position, position_encoding).col
  end
end

-- fix: NvChad's renamer doesn't return after a nil prepareRename result, then indexes nil.
-- Load the upstream file with the missing `return` added. Remove once NvChad/ui fixes it.
package.preload["nvchad.lsp.renamer"] = function()
  local file = vim.api.nvim_get_runtime_file("lua/nvchad/lsp/renamer.lua", false)[1]
  local src = table.concat(vim.fn.readfile(file), "\n")
  src = src:gsub("if err or not result then\n(%s*)cb%(cword%)\n", "if err or not result then\n%1cb(cword)\n%1return\n", 1)
  return assert(loadstring(src, "@" .. file))()
end

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath }
end

vim.opt.rtp:prepend(lazypath)

local lazy_config = require "configs.lazy"

-- load plugins
require("lazy").setup({
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  { import = "plugins" },
}, lazy_config)

-- load theme
dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")

require "options"
require "autocmds"
require "nvchad.autocmds"

vim.schedule(function()
  require "mappings"
end)
