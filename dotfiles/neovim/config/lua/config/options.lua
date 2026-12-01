-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- TODO TEMPORARY: workaround until Hyprland fix with keyboard permission -- let copy=paste go through kitty
-- copy works, paste with `p` works only for stuff copied within neovim, ctrl shift p to paste stuff from outside,
local osc52 = require("vim.ui.clipboard.osc52")

vim.g.clipboard = 'osc52'

-- local function paste()
--   return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
-- end
-- vim.g.clipboard = {
--   name = "OSC 52 copy-only",
--   copy  = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
--   paste = { ["+"] = paste, ["*"] = paste },
-- }