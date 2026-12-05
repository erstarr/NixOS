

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