require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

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
map("n", "<A-Up>", "ddkP", { desc = "Move line up" })
map("n", "<A-Down>", "ddp", { desc = "Move line down" })
-- <Esc> first so '< '> are set; <cmd> avoids CmdlineEnter (statusline flicker)
map("v", "<A-Up>", "<Esc><cmd>'<,'>m '<-2<CR>gv=gv", { desc = "Move line up" })
map("v", "<A-Down>", "<Esc><cmd>'<,'>m '>+1<CR>gv=gv", { desc = "Move line down" })

-- Strip trailing spaces, outer blank lines
local function dedent(lines)
  lines = vim.tbl_map(function(l)
    return (l:gsub("%s+$", ""))
  end, lines)
  while lines[1] == "" do
    table.remove(lines, 1)
  end
  while lines[#lines] == "" do
    table.remove(lines)
  end
  local min = math.huge
  for _, l in ipairs(lines) do
    if l ~= "" then -- blank lines don't count towards the common indent
      min = math.min(min, #l:match "^%s*")
    end
  end
  return vim.tbl_map(function(l)
    return l:sub(min + 1)
  end, lines)
end

-- Screenshot selection with freeze, then annotate in swappy
map("v", "<leader>sc", function()
  vim.cmd "normal! \27" -- leave visual so '< '> are set
  local lines = dedent(vim.api.nvim_buf_get_lines(0, vim.fn.line "'<" - 1, vim.fn.line "'>", false))
  if #lines == 0 then
    return vim.notify("Nothing to screenshot", vim.log.levels.WARN)
  end
  local ft = vim.bo.filetype
  local tmp = vim.fn.tempname() .. ".png"
  local cmd = { "freeze", "--theme", "tokyonight-moon", "--padding", "17,20,0,17", "--output", tmp }
  if ft ~= "" then
    vim.list_extend(cmd, { "--language", ({ typescriptreact = "typescript" })[ft] or ft })
  end
  vim.system(cmd, { stdin = lines }, function(res)
    local f = res.code == 0 and io.open(tmp, "rb")
    if not f then
      return vim.schedule(function()
        vim.notify("freeze failed: " .. vim.trim(res.stdout .. res.stderr), vim.log.levels.WARN)
      end)
    end
    local png = f:read "a"
    f:close()
    os.remove(tmp)
    vim.system({ "swappy", "-f", "-" }, { stdin = png, detach = true })
  end)
end, { desc = "Screenshot selection" })

-- Change windows
map("n", "<leader><leader>", "<C-W><C-W>", { desc = "Previous window" })

-- Close LSP popups (hover, diagnostics) and clear search highlights
map("n", "<Esc>", function()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.w[win].lsp_floating_bufnr then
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

-- :Q/:Qa -> :q/:qa, only when it's the whole ":" command (not in searches etc.)
for typo, cmd in pairs { Q = "q", Qa = "qa" } do
  map("ca", typo, function()
    return (vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == typo) and cmd or typo
  end, { expr = true })
end

-- Toggle wrap
map("n", "<leader>z", "<cmd>set wrap!<CR>", { desc = "Toggle wrap" })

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
