
-- use the clipboard, not the registers with paste/yank
-- append so that yank and delete operations (but not put) will additionally copy the text into register "*"
vim.opt.clipboard:append("unnamedplus")



-- TODO TEMPORARY: workaround until Hyprland fix with keyboard permission -- let copy=paste go through kitty
-- copy works, paste with `p` works only for stuff copied within neovim, ctrl shift p to paste stuff from outside,
local osc52 = require("vim.ui.clipboard.osc52")
vim.g.clipboard = 'osc52'


-- only copy version
-- local function paste()
--   return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
-- end
-- vim.g.clipboard = {
--   name = "OSC 52 copy-only",
--   copy  = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
--   paste = { ["+"] = paste, ["*"] = paste },
-- }

