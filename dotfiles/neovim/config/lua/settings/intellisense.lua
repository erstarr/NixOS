
-- autocomplete window as you type
vim.opt.autocomplete = true
-- show asap
vim.opt.autocompletedelay = 0
-- no timeout
vim.opt.autocompletetimeout = 0

-- autocomplete options -- Append to default options: "menu,popup"
-- TODO in 0.13.0: add `pathopt`
vim.opt.completeopt:append("menuone,noinsert,fuzzy,preview")
-- no timeout
vim.opt.completetimeout = 0