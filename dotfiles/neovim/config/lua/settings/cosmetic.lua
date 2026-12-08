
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




-- Add showbreak char(s) on the leftmost of the wrapped line (statuscolumn handles this!)
vim.opt.showbreak = ""
-- Display the 'showbreak' value before applying the additional indent.
vim.opt.breakindentopt = "sbr"

-- narrow column at the left of the window that shows where folds are
vim.opt.foldcolumn = "auto"
vim.opt.fillchars:append({
  foldopen  = "\u{eab4}", -- nf-cod-chevron_down
  foldclose = "\u{eab6}", -- nf-cod-chevron_right
  foldsep   = " ",
  foldinner = " ",
})

-- statuscolumn: the area left of the text, drawn once per screen row (wrapped rows too).
-- Uses 'statusline' syntax. Left to right:
--   %s             sign column (diagnostics, git, breakpoints)
--   %l             line number; follows 'number'/'relativenumber'
--                  (hybrid: current line's number left-aligned, others relative and right-aligned)
--   %=             right-aligns everything after it
--   %{...}         wrap marker: v:virtnum is > 0 only on the wrapped part of a line,
--                  so ↪ shows on wrapped rows and nothing on the real line
--   %C             fold column, 'foldcolumn' cells wide, empty when there is no fold;
--                  icons come from 'fillchars' (foldopen/foldclose/foldsep/foldinner)
--   trailing space gap between the column and the text
-- Keep 'showbreak' empty, otherwise the wrap marker is also drawn inside the text.
vim.opt.statuscolumn = "%s%l%=%{v:virtnum > 0 ? '↪' : ''}%C "