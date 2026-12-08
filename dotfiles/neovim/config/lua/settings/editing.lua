


-- following wrap to next line if at beginning/end end of the line
-- h,l
-- righrArrow and leftArrow (in Normal, Visual (<,>), and Insert and Replace ([,]) modes)
vim.opt.whichwrap:append("h,l,<,>,[,]")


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
-- Display the 'showbreak' value before applying the additional indent.
vim.opt.breakindentopt = "sbr"


-- when you start a new line (for example, pressing Enter).
-- The new line copies whatever characters the existing line used for its indent, and expandtab has no effect on them, so a Tab stays a Tab.
-- If the new indent is deeper, the remainder is filled the normal way.
vim.opt.copyindent = false

-- when you change the indent of a line that already exists.
-- It keeps as many of the existing indent characters as possible and only adds what's needed.
-- expandtab doesn't apply to the kept whitespace, so a Tab remains a Tab.
vim.opt.preserveindent = false


-- Use the appropriate number of spaces to insert a <Tab>.
-- To insert a real tab when 'expandtab' is on, use CTRL-V<Tab>.
vim.opt.expandtab = true

-- When enabled, the <Tab> key will indent by 'shiftwidth' if the cursor is in leading whitespace (start of line).
-- if at the beginning, tab + backspace removes the entire indentation
vim.opt.smarttab = true

-- the grid of columns a tab character snaps to.
vim.opt.tabstop = 4

-- the width of one indentation level.
vim.opt.shiftwidth = 4

-- an optional second grid that only affects typing Tab and Backspace -- 0 = disabled
vim.opt.softtabstop = 0



-- When this option is set, as the cursor in the current window moves other cursorbound windows (windows that also have this option set) move their cursors to the corresponding line and column.
-- This is window specific so let the window decide
-- vim.opt.cursorbind = false

-- Highlight the screen column of the cursor with CursorColumn hl-CursorColumn. -- HIGHLIGHTS THE COL NOT THE ROW!
vim.opt.cursorcolumn = false

-- Highlight the line the cursor is on
vim.opt.cursorline = true
-- Keep default
-- vim.opt.cursorlineopt = "both"


-- TODO: comment these
vim.opt.smartcase = true
vim.opt.ignorecase = true
vim.opt.infercase = true
