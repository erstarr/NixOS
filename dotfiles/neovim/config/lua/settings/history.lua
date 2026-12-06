

-- Number of quickfix lists that should be remembered for the quickfix stack.
vim.opt.chistory = 10
-- Like 'chistory', but for the location list stack associated with a window.
vim.opt.lhistory = 10


-- vim.opt.history = 10000 -- KEEP THIS DEFAULT

-- forwards/backwards history saving option
-- You jump A → B → C → D, press CTRL-O twice to land on B, move the cursor with j, then jump to E:
-- 
-- default (clean included)   CTRL-O from E visits: B', D, C, B, A
--                            (the line you left is appended; nothing is lost)
-- 
-- stack                      C and D are dropped; CTRL-O from E
--                            no longer reaches them
-- vim.opt.jumpoptions = "clean" -- keep it default
