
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


-- Enables pseudo-transparency for the popup-menu. (0 -> disabled)
vim.opt.pumblend = 0

-- Maximum number of items to show in the popup menu
-- Zero means "use available screen space".
vim.opt.pumheight = 0

-- Maximum width for the popup menu.  When zero, there is no maximum width limit
vim.opt.pummaxwidth = 0

vim.opt.ruler = true


-- Show (partial) command in the last line of the screen.
vim.opt.showcmd = true
-- This option can be used to display the (partially) entered command in another location
vim.opt.showcmdloc = "statusline"

-- If in Insert, Replace or Visual mode put a message on the last line.
vim.opt.showmode = true

-- When a bracket is inserted, briefly jump to the matching one. The jump is only done if the match can be seen on the screen.
vim.opt.showmatch = false

-- Specifies when the tabpage labels will be displayed: 1: only if there are at least two tabpages
vim.opt.showtabline = 1

vim.opt.smoothscroll = true


-- put the new window on the bottom. if false, will go on top when :split
vim.opt.splitbelow = true
-- put the new window on the right. If false, will go on left when :vsplit
vim.opt.splitright = true



-- statuscolumn
-- vim.opt.statuscolumn = ""


