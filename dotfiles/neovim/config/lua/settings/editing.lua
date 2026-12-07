

-- Copy indent from current line when starting a new line
vim.opt.autoindent = true
-- smart indent - works in some languages
vim.opt.smartindent = true
-- c language indenting
vim.opt.cindent = true

-- Lisp mode: When <Enter> is typed in insert mode set the indent for the next line to Lisp standards (well, sort of).
vim.opt.lisp = true

-- Every wrapped line will continue visually indented (same amount of space as the beginning of that line), thus preserving horizontal blocks of text.
vim.opt.breakindent = true

-- wrap lines
vim.opt.wrap = true

-- Add showbreak char(s) on the leftmost of the wrapped line
vim.opt.showbreak = "↪ "
vim.opt.breakindentopt = "sbr"


-- Copy the structure of the existing lines indent when autoindenting a new line
-- All indents are to be whitespace, so keep false
vim.opt.copyindent = false
-- Use the appropriate number of spaces to insert a <Tab>.
-- To insert a real tab when 'expandtab' is on, use CTRL-V<Tab>.
vim.opt.expandtab = true

-- All indentation is to use whitespace
vim.opt.preserveindent = false


-- When this option is set, as the cursor in the current window moves other cursorbound windows (windows that also have this option set) move their cursors to the corresponding line and column.
-- This is window specific so let the window decide
-- vim.opt.cursorbind = false

-- Highlight the screen column of the cursor with CursorColumn hl-CursorColumn. -- HIGHLIGHTS THE COL NOT THE ROW!
vim.opt.cursorcolumn = false

-- Highlight the line the cursor is on
vim.opt.cursorline = true
-- Keep default
-- vim.opt.cursorlineopt = "both"


vim.opt.ignorecase = true
vim.opt.infercase = true
vim.opt.smartcase = true


