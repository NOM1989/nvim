require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

-- map("n", ";", ":", { desc = "CMD enter command mode" })
-- map("i", "jk", "<ESC>")

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

-- mouse users + nvimtree users!
map({ "n", "v" }, "<RightMouse>", function()
  require("menu.utils").delete_old_menus()

  vim.cmd.exec '"normal! \\<RightMouse>"'

  -- clicked buf
  local buf = vim.api.nvim_win_get_buf(vim.fn.getmousepos().winid)
  local options = vim.bo[buf].ft == "NvimTree" and "nvimtree" or "default"

  require("menu").open(options, { mouse = true })
end, {})

-- load the session for the current directory
map("n", "<leader>qs", function()
  require("persistence").load()
end, { desc = "Restore Session" })

-- Floating diagnostic
map("n", "ff", function()
  vim.diagnostic.open_float { border = "rounded", close_events = { "CursorMoved" } }
end, { desc = "Floating diagnostic" })

-- Move line(s)
map("n", "<A-Up>", "ddkP", {desc = "Move line up"} )
map("n", "<A-Down>", "ddp", {desc = "Move line down"} )
map("v", "<A-Up>", ":m-2<CR>gv=gv", { desc = "Move line up" })
map("v", "<A-Down>", ":m'>+<CR>gv=gv", { desc = "Move line down" })

-- map("i", "<C-BS>", "<C-w>", { desc = "Delete word" })

-- Change windows
map("n", "<leader><leader>", "<C-W><C-W>", { desc = "Previous window" })

-- Close LSP popups (hover, diagnostics) and clear search highlights
map("n", "<Esc>", function()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.w[win].lsp_floating_bufnr and vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end
  -- exists() is 0 until llama's autoload is sourced, so this is safe before it loads
  if vim.fn.exists "*llama#inst_cancel" == 1 then
    vim.fn["llama#inst_cancel"]()
  end
  vim.cmd "nohlsearch"
  vim.cmd.redrawstatus()
end, { desc = "Close popups, cancel llama instruct, clear highlights" })

-- Make :Q and :Qa behave like :q and :qa
vim.cmd('cnoreabbrev Q q')
vim.cmd('cnoreabbrev Qa qa')

-- Toggle wrap
map("n", "<leader>z", ":set wrap!<CR>", { desc = "Toggle wrap" })

-- Ease navigation in long wrapped lines
map("n", "<Up>", "gk", { desc = "Navigate display line up" })
map("n", "<Down>", "gj", { desc = "Navigate display line down" })

-- Handle multiple cursors
map({ "n", "v" }, "<C-LeftMouse>", function()
  local pos = vim.fn.getmousepos()
  if pos.winid == 0 then
    return
  end
  -- Leave Visual mode first so moving the cursor doesn't extend the selection.
  if vim.fn.mode():match "[vV\22]" then
    vim.cmd "normal! \27"
  end
  vim.api.nvim_set_current_win(pos.winid)
  vim.api.nvim_win_set_cursor(pos.winid, { pos.line, math.max(pos.column - 1, 0) })
  vim.lsp.buf.definition()
end, { desc = "LSP go to definition (Ctrl-click)" })

-- remap = false (noremap) sends the raw key through *without* re-running
-- user mappings, so this falls through to the builtin multicursor toggle
-- instead of recursing into the override above.
-- map("n", "<C-S-LeftMouse>", "<C-LeftMouse>", { desc = "Toggle multicursor (Ctrl-Shift-click)", remap = false })

map("n", "<leader>mc", function()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace "nvim.multicursor", 0, -1)
end, { desc = "Clear multicursors" })

-- Java / JOGL: jc and j are scripts in ~/.local/bin (jogamp-fat.jar classpath + --add-exports)
local function java_runner(cmd)
  local dir = vim.fn.shellescape(vim.fn.expand "%:p:h")
  require("nvchad.term").runner { id = "javarun", pos = "sp", cmd = "cd " .. dir .. " && " .. cmd }
end

map("n", "<leader>jc", function()
  java_runner("jc " .. vim.fn.expand "%:t")
end, { desc = "Java compile current file" })

-- The server has no display: run under Xvfb (software GL) to catch startup errors, killed after 10s
map("n", "<leader>jt", function()
  java_runner("jc " .. vim.fn.expand "%:t" .. " && xvfb-run -a timeout 10 j " .. vim.fn.expand "%:t:r")
end, { desc = "Java headless test run (Xvfb)" })
