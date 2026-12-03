-- AI SLOP: This part is slopped. Notes for AI interactable update instructions present.

-- VERSION-WATCH convention: see the header of custom_pluginLike/showcmd_v2.lua. Blocks tagged `VERSION-WATCH[n]` depend on
-- exact upstream behavior of LazyVim / lualine; n is the block ID (see that header).
-- After ANY LazyVim / lualine / noice / lazy.nvim update re-check every tagged block against the NEW upstream source
-- (additions, removals and modifications), never from memory; if a dependency no longer holds, change the code AND the
-- AIM / DEPENDS ON / CHECK text of that block.
-- Checked against LazyVim 0fa4a84 (v16.0.2), lualine 221ce6b, lazy.nvim 85c7ff3.
return {
    "nvim-lualine/lualine.nvim",

    opts = function(_, opts)
        -- showcmd_* --> show last command box and realtime key stoke view addition to last keystoke action event
        local x = opts.sections.lualine_x
        -- VERSION-WATCH[13]  removal of LazyVim's noice "command" item from lualine_x (+ the two table.insert positions below)
        --   AIM:        remove the noice "command" item (it shows the native pending-key text) so our two boxes take its place,
        --               and do it ONLY if x[2] really is that item; otherwise warn and leave the list unchanged, so a LazyVim
        --               update can never make this silently delete a different item.
        --   DEPENDS ON: LazyVim lua/lazyvim/plugins/ui.lua at 0fa4a84: lualine_x = { profiler, noice command, noice mode, dap,
        --               lazy updates, diff } (ui.lua:112-155); x[2][1] is the function defined at ui.lua line 116
        --               (debug.getinfo(fn, "S").linedefined == 116, `source` containing "lazyvim/plugins/ui.lua"). Under lazy.nvim
        --               85c7ff3 (vim.loader enabled) `source` is "@" .. the absolute path, e.g.
        --               `@<stdpath("data")>/lazy/LazyVim/lua/lazyvim/plugins/ui.lua`. Tested on Neovim v0.12.6 with the full
        --               config: linedefined 116, the item is removed, no WARN. If the loader changes the chunk name, the WARN
        --               below fires and two boxes show.
        --   CHECK:      after a LazyVim update read the lualine spec in lua/lazyvim/plugins/ui.lua: the position of the noice
        --               "command" item in lualine_x and the line where its function is defined; update the index (2), the line
        --               number (116) and the insert positions (2, 3) here. The WARN notification at startup means this check
        --               failed.
        local fn = type(x[2]) == "table" and x[2][1]
        local info = type(fn) == "function" and debug.getinfo(fn, "S") or {}
        if (info.source or ""):find("lazyvim/plugins/ui.lua", 1, true) and info.linedefined == 116 then
            table.remove(x, 2) -- LazyVim's noice "command" item
        else
            vim.notify("lualine_x[2] is not LazyVim's noice command item: left in place", vim.log.levels.WARN)
        end
        -- VERSION-WATCH[12]  raw `%{v:lua....}` statusline strings returned from lualine function components
        --   AIM:        let Neovim itself evaluate the Lua globals _G.ExBoxStl / _G.CmdBoxStl (defined in config/options.lua) at
        --               every statusline draw, so the boxes update without lualine re-running anything.
        --   DEPENDS ON: lualine (221ce6b) using a function component's returned string as-is, i.e. NOT escaping `%`; `%{...}`
        --               and `v:lua.<global>()` being evaluated in the statusline; the global names matching options.lua.
        --   CHECK:      after a lualine update look at the real statusline: it must show the box content, not the literal text
        --               `%{v:lua.ExBoxStl()}`; re-read how lualine builds function components.
        table.insert(x, 2, { function() return "%{v:lua.ExBoxStl()}" end })
        table.insert(x, 3, { function() return "%{v:lua.CmdBoxStl()}" end })
    
    
    end,
}