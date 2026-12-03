-- AI SLOP: This part is slopped. Notes for AI interactable update instructions present.

-- Ex box: the last TYPED, SUCCESSFUL ":" command line.
--   aborted (<Esc>/<C-c>)            -> ignored   (CmdlineLeave, v:event.abort)
--   not typed (mapping, macro, API)  -> ignored   (vim.on_key `typed` is empty for those)
--   failed (error message)           -> ignored   (v:errmsg is set by every error, also under :silent!)
--
-- VERSION-WATCH convention: see the header of showcmd_v2.lua (same folder). Blocks tagged `VERSION-WATCH[n]` depend on exact
-- upstream behavior of Neovim; n = row number in GUIDE.md "## 8. Hand-copied / version-dependent items". After ANY Neovim /
-- LazyVim / plugin update re-check every tagged block against the NEW upstream source/docs (additions, removals and
-- modifications), never from memory; if a dependency no longer holds, change the code AND the GUIDE.md row.
-- Rows 6, 18, 19 have no version dependency (design choices): untagged. Checked against Neovim v0.12.6.
local M = {}

local last_ex = ""
local in_cmdline = false -- between CmdlineEnter and CmdlineLeave of a ":" cmdline
local typed_seen = false -- a key that was not produced by a mapping arrived inside that cmdline
local pending = nil      -- { text, errmsg } from CmdlineLeave until the command has finished

local group = vim.api.nvim_create_augroup("showcmd_ex", { clear = true })


-- VERSION-WATCH[15]  finalize(): success = v:errmsg still empty (+ the clearing in the CmdlineLeave callback below)
--   AIM:        decide whether the typed command succeeded. v:errmsg is cleared at CmdlineLeave, so any non-empty v:errmsg
--               afterwards was raised by this command (or something right after it) = failure, box stays. On success the user's
--               previous v:errmsg is restored, so this module does not destroy it.
--   DEPENDS ON: v:errmsg being set by every error message, also under `:silent!`, and NOT by errors caught with try/catch
--               (message.c:803-818 in v0.12.6); v:errmsg being writable from Lua (`vim.v.errmsg = ...`).
--   CHECK:      `:foo<CR>` (E492) -> box unchanged; `:silent! foo<CR>` -> box unchanged; `:echo 'a'<CR>` -> box `:echo 'a'`;
--               afterwards `:echo v:errmsg` must still show what it showed before these commands.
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

-- VERSION-WATCH[14]  was the cmdline typed by the user? (on_key `typed`)
--   AIM:        count a ":" cmdline only if at least one key inside it was typed by the user. Mappings, macros, `@:` and API
--               calls produce keys with typed == "" and must not update the box.
--   DEPENDS ON: vim.on_key() passing a non-empty 2nd argument `typed` only for keys the user typed (lua.txt:1372-1405 and
--               getchar.c gotchars() in v0.12.6), and these events arriving between CmdlineEnter and CmdlineLeave.
--   CHECK:      type `:echo 'a'<CR>` -> box updates; run `:nnoremap <F5> :echo 'b'<CR>` then press <F5> -> box unchanged;
--               a macro (`@q`) containing a `:` command -> box unchanged.
-- was it typed? - query
vim.on_key(function(_, typed)
    if in_cmdline and typed ~= "" then
        typed_seen = true
    end
end, vim.api.nvim_create_namespace("showcmd_ex"))

-- VERSION-WATCH[17]  CmdlineEnter / CmdlineLeave with pattern ":" and v:event.abort  (+ the CmdlineLeave callback below)
--   AIM:        track only Ex command lines (":"), not search (`/` `?`) or other cmdline types; ignore aborted ones.
--   DEPENDS ON: the `pattern` of CmdlineEnter/CmdlineLeave matching the cmdline-type character ":", `v:event.abort` being set
--               at CmdlineLeave, and vim.fn.getcmdline() still returning the line inside CmdlineLeave (autocmd.txt:426-448 in
--               v0.12.6).
--   CHECK:      `/foo<CR>` -> box unchanged; `:echo 'a'<Esc>` -> box unchanged; `:echo 'a'<CR>` -> box updated.
-- VERSION-WATCH[16]: the finalize() call below is finalize point #2 (see the SafeState block at the end of this file)
vim.api.nvim_create_autocmd("CmdlineEnter", {
    group = group,
    pattern = ":",
    callback = function()
        finalize() -- SafeState does not fire while there is typeahead: close the previous command here too
        in_cmdline = true
        typed_seen = false
    end,
})

-- VERSION-WATCH[17] / [15]: pattern ":", v:event.abort, getcmdline() and the v:errmsg clearing -- see the blocks above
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

-- VERSION-WATCH[16]  two finalize points: SafeState (here) + CmdlineEnter (above)
--   AIM:        close the command in flight (decide success/failure, publish to the box) as early as it is safe: normally at
--               SafeState; additionally at the next CmdlineEnter, because SafeState does not fire while typeahead exists
--               (fast `:a<CR>:b<CR>` bursts).
--   DEPENDS ON: when SafeState fires (autocmd.txt:1032-1040 and state.c in v0.12.6) and CmdlineEnter of the next cmdline
--               coming before it.
--   CHECK:      feed `:echo 'a'<CR>:echo 'b'<CR>` as one burst -> box ends as `:echo 'b'`; with a failing second command in the
--               burst the box stays `:echo 'a'`.
-- Second finalize point and getter
vim.api.nvim_create_autocmd("SafeState", { group = group, callback = finalize })

function M.get()
    return last_ex
end

return M