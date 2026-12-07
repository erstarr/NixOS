
vim.opt.background = "dark"

-- Always have a status line in all windows
-- TODO: in 0.13.0 turn this on
-- vim.opt.laststatus = true

-- Always redraw the screen
vim.opt.lazyredraw = false  

-- show whitespaces, tab, eol, etc... 
vim.opt.list = true
vim.opt.listchars = { space = '·',tab = '→' .. ' ' --[[, eol = '⤶'--]] }

-- When on, the mouse pointer is hidden when characters are typed.
vim.opt.mousehide = true

vim.opt.number = true
vim.opt.relativenumber = true


-- Enables pseudo-transparency for the popup-menu.
vim.opt.pumblend = 0

-- Maximum number of items to show in the popup menu
-- Zero means "use available screen space".
vim.opt.pumheight = 0

-- Maximum width for the popup menu.  When zero, there is no maximum width limit
vim.opt.pummaxwidth = 0

vim.opt.ruler = true