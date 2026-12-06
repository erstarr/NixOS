

-- change to the project root (found by vim.fs.root()) of each buffer
-- makes command like make automatically execute on project/workspace root
vim.api.nvim_create_autocmd('BufReadPost', {
  callback = function(ev)
    local root = vim.fs.root(ev.buf, { '.git', 'Makefile' })
    if root then
      vim.cmd.bcd(root)
    end
  end,
})



-- Don't throw away buffer and prefer to hide when practical
-- vim.opt.hide = true -- This is the default option, keep it like that


-- re-read file if it was updated outside neovim
vim.opt.autoread = true

vim.opt.autowrite = false
vim.opt.autowriteall = false

-- When on, the OS function fsync() will be called after saving a file. This flushes the file to disk, ensuring that it is safely written. (Slow on some systems: writing buffers, quitting Nvim, and other
-- operations may sometimes take a few seconds.)
vim.opt.fsync = true