local autocmd = vim.api.nvim_create_autocmd
local group = vim.api.nvim_create_augroup("user_autocmds", { clear = true })

autocmd("BufReadPost", {
  group = group,
  callback = function()
    local line = vim.fn.line "'\""
    if
      line > 1
      and line <= vim.fn.line "$"
      and vim.bo.filetype ~= "commit"
      and vim.fn.index({ "xxd", "gitrebase" }, vim.bo.filetype) == -1
    then
      vim.cmd 'normal! g`"'
    end
  end,
})

-- JOGL course shaders are .txt files named vs_*/fs_* (vertex/fragment)
vim.filetype.add {
  pattern = {
    [".*/[vf]s_[^/]*%.txt"] = "glsl",
  },
}

-- Open Nvdash when the last real buffer is closed.
-- (Used to read vim.t.bufs, but that only exists while NvChad's tabufline is enabled.)
autocmd("BufDelete", {
  group = group,
  callback = function()
    -- BufDelete fires before the buffer is gone, so check once it's actually deleted
    vim.schedule(function()
      local bufs = vim.tbl_filter(function(b)
        return vim.bo[b].buflisted
      end, vim.api.nvim_list_bufs())
      if
        #bufs == 1
        and vim.api.nvim_buf_get_name(bufs[1]) == ""
        and not vim.bo[bufs[1]].modified
        and vim.bo.filetype ~= "nvdash"
      then
        vim.cmd "Nvdash"
      end
    end)
  end,
})

-- Keep statusline recording module current (search updates on cursor move already)
autocmd("RecordingEnter", { group = group, command = "redrawstatus" })
autocmd("RecordingLeave", {
  group = group,
  callback = function()
    vim.schedule(function()
      vim.cmd.redrawstatus()
    end)
  end,
})
