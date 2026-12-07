
-- autocomplete window as you type
vim.opt.autocomplete = true
-- show asap
vim.opt.autocompletedelay = 0
-- no timeout
vim.opt.autocompletetimeout = 0

-- autocomplete options -- Append to default options: "menu,popup"
-- as of 0.12.6: preinsert doesn't work because fuzzy is on and preinsert is needed to cancel the implicitly inserted noselect as a result of autocomplete being on, which prevents the first result from being highlighted.
-- Tab keybind should be made to select the first option if no other option is highlighted anyway
-- TODO in 0.13.0: add `pathopt`
vim.opt.completeopt:append("menuone,noinsert,preinsert,fuzzy,preview")
-- no timeout
vim.opt.completetimeout = 0