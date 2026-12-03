return {
    "nvim-lualine/lualine.nvim",

    opts = function(_, opts)
        -- showcmd_* --> show last command box and realtime key stoke view addition to last keystoke action event
        local x = opts.sections.lualine_x
        local fn = type(x[2]) == "table" and x[2][1]
        local info = type(fn) == "function" and debug.getinfo(fn, "S") or {}
        if (info.source or ""):find("lazyvim/plugins/ui.lua", 1, true) and info.linedefined == 116 then
            table.remove(x, 2) -- LazyVim's noice "command" item
        else
            vim.notify("lualine_x[2] is not LazyVim's noice command item: left in place", vim.log.levels.WARN)
        end
        table.insert(x, 2, { function() return "%{v:lua.ExBoxStl()}" end })
        table.insert(x, 3, { function() return "%{v:lua.CmdBoxStl()}" end })
    end,
}