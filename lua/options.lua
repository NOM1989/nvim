require "nvchad.options"

local o = vim.o

o.relativenumber = true
o.scrolloff = 7

o.winborder = "rounded"

o.confirm = true

local g = vim.g
if g.neovide then
  -- Put anything you want to happen only in Neovide here
  o.guifont = "JetBrains Mono:h16"
end

local autocmd = vim.api.nvim_create_autocmd
local group = vim.api.nvim_create_augroup("user_options", { clear = true })

-- Restore cursor to Beam (blinking) on leave.
autocmd({ 'VimLeave', 'VimSuspend' }, {
  group = group,
  callback = function()
    o.guicursor = "a:ver100,a:blinkon1"
  end
})

o.sessionoptions = "buffers,curdir,folds,help,tabpages,winsize,terminal"

-- Hide the command line until it's used, and have it take the statusline's row while active
o.cmdheight = 0
o.showcmdloc = "statusline"
autocmd("CmdlineEnter", {
  group = group,
  callback = function()
    o.laststatus = 0
  end,
})
autocmd("CmdlineLeave", {
  group = group,
  callback = function()
    o.laststatus = 3
  end,
})

-- Experimental redesigned message/cmdline UI (Neovim 0.12+): no more "Press ENTER" prompts.
-- Messages go to a small floating window in the bottom-right, since the cmdline is hidden.
require("vim._core.ui2").enable {
  msg = { targets = "msg" },
}
