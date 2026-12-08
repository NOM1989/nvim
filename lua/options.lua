require "nvchad.options"

local o = vim.o

o.number = true
o.relativenumber = true

o.scrolloff = 7

local g = vim.g
if g.neovide then
  -- Put anything you want to happen only in Neovide here
  o.guifont = "JetBrains Mono:h16"
end

local autocmd = vim.api.nvim_create_autocmd

-- Restore cursor to Beam (blinking) on leave.
autocmd({ 'VimLeave', 'VimSuspend' }, {
  pattern = { '*' },
  callback = function()
    o.guicursor = "a:ver100,a:blinkon1"
  end
})

o.sessionoptions = "buffers,curdir,folds,help,tabpages,winsize,terminal"

o.winborder = "rounded"

-- Polyfill: nvim 0.13 removed vim.lsp.util._get_line_byte_from_position,
-- which NvChad's renamer (nvchad.lsp.renamer) still calls.
if not vim.lsp.util._get_line_byte_from_position then
  vim.lsp.util._get_line_byte_from_position = function(bufnr, position, position_encoding)
    local col = position.character
    if col == 0 then
      return 0
    end
    local line = vim.api.nvim_buf_get_lines(bufnr, position.line, position.line + 1, false)[1] or ""
    return vim.str_byteindex(line, position_encoding or "utf-16", col, false)
  end
end
