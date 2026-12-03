-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here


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

-- h/l wrap to next line if at beginning/end end of the line
vim.opt.whichwrap:append("h,l")

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- show pending keys (showcmd) natively in the statusline
-- show last run command (:myCommand)
-- AI SLOP: This part is slopped. Notes for AI interactable update instructions present.
-- VERSION-WATCH convention: see the header of custom_pluginLike/showcmd_v2.lua. After ANY Neovim / LazyVim / plugin update
-- re-check every tagged block against the NEW upstream docs/source (additions, removals, modifications), never from memory.
-- VERSION-WATCH[11]  vim.o.showcmdloc = "statusline"
--   AIM:        stop Neovim from drawing the pending-command text (showcmd) in the last screen line; the two boxes
--               (custom_pluginLike/showcmd_v2.lua, showcmd_ex.lua) show it in the lualine statusline instead.
--   DEPENDS ON: the option 'showcmdloc' and its value "statusline" (options.txt:5827-5839 in v0.12.6). Untested with
--               "last" together with this tracker.
--   CHECK:      `:set showcmdloc?` must print `showcmdloc=statusline`; after a Neovim update re-read `:help 'showcmdloc'`.
-- LOAD ORDER (in-repo coupling, not upstream): this file is loaded before lazy.nvim starts the plugins (see line 1), so on_key
-- and the autocmds exist before the first key and before lualine's first draw. The two _G names are called from
-- plugins/lualine.lua as `v:lua.CmdBoxStl()` / `v:lua.ExBoxStl()`: rename them in BOTH files.
vim.o.showcmdloc = "statusline"
require("custom_pluginLike/showcmd_v2")
require("custom_pluginLike/showcmd_ex")
_G.CmdBoxStl = function() return require("custom_pluginLike/showcmd_v2").get() end
_G.ExBoxStl = function() return require("custom_pluginLike/showcmd_ex").get() end







 