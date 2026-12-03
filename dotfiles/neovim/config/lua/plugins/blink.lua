return {

    -- Override the plugin: let tab also accept intellisense suggestions
    "saghen/blink.cmp",
    opts = {
    keymap = {
        preset = "super-tab", -- already a preset for this
        ["<CR>"] = { "accept", "fallback" }, -- add enter accept to the preset
    },
    },
}