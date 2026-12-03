-- Ex box: the last TYPED, SUCCESSFUL ":" command line.
--   aborted (<Esc>/<C-c>)            -> ignored   (CmdlineLeave, v:event.abort)
--   not typed (mapping, macro, API)  -> ignored   (vim.on_key `typed` is empty for those)
--   failed (error message)           -> ignored   (v:errmsg is set by every error, also under :silent!)
local M = {}

local last_ex = ""
local in_cmdline = false -- between CmdlineEnter and CmdlineLeave of a ":" cmdline
local typed_seen = false -- a key that was not produced by a mapping arrived inside that cmdline
local pending = nil      -- { text, errmsg } from CmdlineLeave until the command has finished

local group = vim.api.nvim_create_augroup("showcmd_ex", { clear = true })


-- Runs once the command of `pending` has finished. See the two callers below.
-- success or failure? - query
local function finalize()
    if not pending then
        return
    end
    local p = pending
    pending = nil
    if vim.v.errmsg ~= "" then
        -- the command (or something running right after it) raised an error: keep the old box.
        -- v:errmsg keeps the new error text, as without this module.
        return
    end
    vim.v.errmsg = p.errmsg -- no error: give v:errmsg back to what it was before the command
    if last_ex ~= p.text then
        last_ex = p.text
        vim.cmd.redrawstatus()
    end
end

-- was it typed? - query
vim.on_key(function(_, typed)
    if in_cmdline and typed ~= "" then
        typed_seen = true
    end
end, vim.api.nvim_create_namespace("showcmd_ex"))

vim.api.nvim_create_autocmd("CmdlineEnter", {
    group = group,
    pattern = ":",
    callback = function()
        finalize() -- SafeState does not fire while there is typeahead: close the previous command here too
        in_cmdline = true
        typed_seen = false
    end,
})

vim.api.nvim_create_autocmd("CmdlineLeave", {
    group = group,
    pattern = ":",
    callback = function()
        local was_typed = typed_seen
        in_cmdline = false
        typed_seen = false
        if vim.v.event.abort or not was_typed then
            return
        end
        local line = vim.fn.getcmdline()
        if line:match("^%s*$") then
            return -- ":<CR>" executes nothing
        end
        pending = { text = ":" .. line, errmsg = vim.v.errmsg }
        vim.v.errmsg = "" -- from here on any non-empty v:errmsg was raised by this command
    end,
})

-- Second finalize point and getter
vim.api.nvim_create_autocmd("SafeState", { group = group, callback = finalize })

function M.get()
    return last_ex
end

return M