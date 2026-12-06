
vim.opt.background = "dark"

-- Always have a status line in all windows
-- TODO: in 0.13.0 turn this on
-- vim.opt.laststatus = true

-- Always redraw the screen
vim.opt.lazyredraw = false  

-- show whitespaces, tab, eol, etc... 
vim.opt.list = true
vim.opt.listchars = { space = '·',tab = '→' .. ' ' --[[, eol = '⤶'--]] }
