-- AI SLOP: This part is slopped. Notes for AI interactable update instructions present.

-- Last-command box v2: typed keys (vim.on_key `typed`), real time, explicit modifiers, `typed→executed`.
--   typed key  = on_key event with typed ~= ""        -> part of the command, shown by keytrans(typed)
--   other key  = on_key event with typed == ""        -> produced by Neovim/a mapping: shown after "→" (what the command became)
--   boundary   = SafeState (nothing pending)          -> the command in flight becomes `last`
--   Visual/Select mode = the box reads `size ⇒ keys` (size of the selection, see sel_size()); other modes: just the keys
--   which-key  = captures keys with getcharstr, then re-feeds them with nvim_feedkeys("mit"): on_key sees them twice -> replays are matched by text and swallowed

-- ============================================================================================================
-- VERSION-WATCH CONVENTION (applies to all files of this feature: the block in config/options.lua,
-- config/keymaps.lua, custom_pluginLike/showcmd_v2.lua, custom_pluginLike/showcmd_ex.lua, plugins/lualine.lua)
--   Blocks tagged `VERSION-WATCH[n]` mark code whose correctness depends on the exact upstream behavior of Neovim,
--   LazyVim, kitty or a plugin (noice, lualine, nui, which-key, lazy.nvim, snacks, grug-far). n is only the ID of the
--   block: it is unique across these files (gaps mean nothing) and other comments refer to a block by it. Upstream
--   additions, removals AND modifications can silently break such code.
--   After ANY update of Neovim, LazyVim, kitty or one of those plugins: re-check EVERY tagged block against the NEW
--   upstream source/docs. Never confirm or "fix" a block from memory. If a dependency no longer holds, change the code
--   AND the AIM / DEPENDS ON / CHECK text of that block.
--   Fields:  AIM = what the lines are for (so nobody has to guess) · DEPENDS ON = the upstream facts they assume ·
--            CHECK = how to re-verify.
--   Versions the facts below were checked against: Neovim v0.12.6, LazyVim 0fa4a84 (v16.0.2), noice 7bfd942,
--   lualine 221ce6b, nui 10fc361, which-key 3aab214, lazy.nvim 85c7ff3, snacks 882c996, grug-far 91b7e58, kitty v0.51.1.
-- ============================================================================================================

local M = {}

local ARROW = "→"            -- U+2192
local MAX_EXEC = 80          -- max chars of the "→..." part

-- VERSION-WATCH[1]  IGNORED (mouse / wheel key names)
--   AIM:        keep the box identical to native showcmd for mouse and wheel input: vim.on_key reports these keys, but
--               native showcmd never showed them, so they must not enter the box.
--   DEPENDS ON: the names in Neovim's `ignore[]` array in normal.c (checked against v0.12.6) and the key names that
--               vim.fn.keytrans() produces for them (the handler matches `<Name>` against this table).
--   CHECK:      diff `ignore[]` in normal.c of the new Neovim against this table (additions / removals / renames); then click,
--               drag and scroll inside a buffer and confirm the box does not change.
-- on_key reports these but add_to_showcmd() (normal.c ignore[]) never showed them: they do not change the box
local IGNORED = {
    Ignore = true, MouseMove = true,
    LeftMouse = true, LeftDrag = true, LeftRelease = true,
    MiddleMouse = true, MiddleDrag = true, MiddleRelease = true,
    RightMouse = true, RightDrag = true, RightRelease = true,
    X1Mouse = true, X1Drag = true, X1Release = true,
    X2Mouse = true, X2Drag = true, X2Release = true,
    ScrollWheelUp = true, ScrollWheelDown = true, ScrollWheelLeft = true, ScrollWheelRight = true,
}
-- VERSION-WATCH[4]  CMD_MODES (+ family() below, + the `mode == "R"` special case in the key handler)
--   AIM:        only typed keys pressed in normal / operator-pending, visual or select mode count as commands, so text typed in
--               insert / cmdline / terminal mode never changes the box. family() groups the modes into n / v / s so that a
--               change of family can end a command (see VERSION-WATCH[9]). The "R" case keeps the char of `r{char}` (e.g. `ra`).
--   DEPENDS ON: the first character that mode(1) returns for those modes (n, v, V, CTRL-V = "\22", s, S, CTRL-S = "\19") as
--               observed in v0.12.6; and Neovim reporting mode "R" while `r{char}` waits for its char (normal.c fakes
--               Replace state for :lmap).
--   CHECK:      cases `3r<CR>`, `ra`, `R text Esc`, `V` then `x`; re-read `:help mode()` for added or renamed mode strings.
-- modes whose typed keys count as commands (mode(1) first char): normal/op-pending, visual, select
local CMD_MODES = { n = true, v = true, V = true, ["\22"] = true, s = true, S = true, ["\19"] = true }
-- VERSION-WATCH[5]  EXEC_IGNORE
--   AIM:        hide which-key's own cancel sequence from the "→..." part; otherwise it shows as noise after the typed keys
--               (e.g. after `d<Esc>` while which-key is active). The string is compared AFTER norm() (lower-case <C-n>).
--   DEPENDS ON: which-key's `Util.exit` (util.lua:22-23 at 3aab214) sending exactly this sequence, and norm()
--               (VERSION-WATCH[2]).
--   CHECK:      re-read `Util.exit` in the new which-key util.lua; test `d<Esc>` with which-key active: the box must not end in
--               "→<C-\><C-n><Esc>".
-- an "→..." part that is only noise (which-key cancels op-pending with <C-\><C-N><Esc>; shown here after norm())
local EXEC_IGNORE = { ["<C-\\><C-n><Esc>"] = true }

local cur, exec = {}, {}   -- names of typed keys / keys it became, for the command in flight
local last = ""
local drawn = ""           -- what the statusline last asked for
local cand = false         -- a Lua-mapping key or a which-key capture key was seen in this command: later typed keys may be replays
local rep = nil            -- { from = byte offset in concat(cur), pos = bytes matched }
local cur_fam = "n"        -- mode family ("n" normal/op-pending, "v" visual, "s" select) of the last typed key of the command in flight

-- helpers

-- VERSION-WATCH[2]  norm()
--   AIM:        show a lone typed Ctrl-letter in lower case (`<C-w>`); every other key name stays exactly as Neovim names it, so
--               modifiers stay explicit (e.g. `<C-S-X>`).
--   DEPENDS ON: vim.fn.keytrans() printing a typed Ctrl-letter in upper case (`<C-W>`) in v0.12.6.
--   CHECK:      cases `<C-w>` and `<C-w>v`; if keytrans() output changed, adjust or remove the gsub.
local function norm(tr) -- keytrans prints a typed Ctrl-letter in upper case; show <C-w>. <C-S-X> etc. stay as Neovim names them
    return (tr:gsub("^<C%-(%u)>$", function(c) return "<C-" .. c:lower() .. ">" end))
end
local function ekey(kt) return kt == "<Space>" and " " or kt end -- a space inside the "→..." part is shown as a space
-- VERSION-WATCH[3]  internal()
--   AIM:        hide Neovim's internal key names (K_COMMAND = `<Cmd>` of <Cmd>/Lua-function mappings, and other KS_EXTRA keys
--               named `<t_...>`) so they never appear in the typed part or after the arrow. In the key handler an internal key
--               also marks the command as a possible which-key replay (`cand`).
--   DEPENDS ON: the names vim.on_key() / keytrans() report for those keys in v0.12.6 (`<Cmd>`, and the `<t_` prefix).
--   CHECK:      cases `<Space>ff` and `<Space>fg` (which-key / Lua mappings): the box must show typed keys only, never `<Cmd>`
--               or `<t_...>`.
local function internal(tr) return tr == "<Cmd>" or tr:find("^<t_") ~= nil end -- K_COMMAND / K_LUA and other KS_EXTRA keys
-- VERSION-WATCH[7]  wk_active()
--   AIM:        tell whether which-key is currently inside its key-capture loop (it captures keys with getcharstr and later
--               re-feeds them), so replayed keys can be recognised -- see replay() and VERSION-WATCH[8].
--   DEPENDS ON: the module name `which-key.state` in package.loaded, and its field `state` being non-nil exactly while the
--               capture loop runs (state.lua at 3aab214).
--   CHECK:      re-read which-key's state.lua after an update (module name, `state` field, its lifetime); run the which-key
--               cases listed at VERSION-WATCH[8] (completed `<Space>ff`, `100gg`, `3` `<Space>` `j`).
local function wk_active()
    local st = package.loaded["which-key.state"]
    return st ~= nil and st.state ~= nil
end


-- Formatting, redraw, mode family, reset
local function fmt()
    local s = table.concat(cur)
    local e = table.concat(exec)
    if e ~= "" and e ~= s and not EXEC_IGNORE[e] then
        if vim.fn.strchars(e) > MAX_EXEC then e = vim.fn.strcharpart(e, 0, MAX_EXEC) .. "…" end
        s = s .. ARROW .. e
    end
    return s
end

-- VERSION-WATCH[10]  redraw()
--   AIM:        redraw the statusline immediately from inside the key callback, so the box updates in real time while keys are
--               typed (needed because behind which-key triggers the native pending-key text never shows).
--   DEPENDS ON: `vim.api.nvim__redraw` -- the double underscore marks an unstable / internal API that may change or vanish in any
--               Neovim release. If the function is absent, vim.cmd.redrawstatus() is used. If it exists but its arguments change,
--               the pcall swallows the error and there is NO fallback: the box would silently stop updating in real time.
--   CHECK:      after a Neovim update confirm nvim__redraw still exists with the `{ statusline = true, flush = true }` form;
--               type `1`, `0`, `0` slowly: the box must grow `1`, `10`, `100`.
local function redraw()
    pcall(function()
        if vim.api.nvim__redraw then
            vim.api.nvim__redraw({ statusline = true, flush = true })
        else
            vim.cmd.redrawstatus()
        end
    end)
end

-- VERSION-WATCH[4]: family() -- see the block at CMD_MODES (mode(1) first characters as observed in v0.12.6)
local function family(mode)
    local c = mode:sub(1, 1)
    if c == "v" or c == "V" or c == "\22" then return "v" end
    if c == "s" or c == "S" or c == "\19" then return "s" end
    return "n"
end

local function reset()
    cur, exec, cand, rep = {}, {}, false, nil
end

-- VERSION-WATCH[20]  sel_size(), render() and the ModeChanged / CursorMoved autocmds: selection size in front of the keys
--   AIM:        in Visual / Select mode show the size of the selection, like native showcmd does, as `size ⇒ keys`.
--               Outside Visual / Select mode only the keys are shown. sel_size() re-implements
--               by hand how native showcmd computes that size; the autocmds redraw the statusline when the size changes
--               without a typed key (mouse drag, mode change, cursor move).
--   DEPENDS ON: normal.c clear_showcmd() in v0.12.6, which shows
--                 block (CTRL-V):       `{lines}x{virtual columns}` (getvcols(): leftmost start .. rightmost end of the 2 corners)
--                 linewise or > 1 line: `{lines}` (a closed fold counts as a whole)
--                 charwise, 1 line:     `{chars}`, or `{chars}-{bytes}` when they differ (a composing char belongs to its base
--                                       char; with 'selection' != exclusive the char under the cursor is included, and an end
--                                       position on the line end, e.g. after `$`, counts as one more char and byte)
--               'showbreak' is NOT blanked here (native blanks it for blocks): with 'showbreak' set and 'wrap' on, the box's
--               block width is too large by the width of 'showbreak' for every screen-line break between the block's
--               left and right edge. Tested on v0.12.6 against native: 300-char lines, sbr=">>> ", `<C-v>++$` -> native
--               3x301, box 3x309; with 'showbreak' empty all tested block cases match (also with 'linebreak' on).
--               No effect while 'showbreak' is empty (LazyVim 0fa4a84 does not set it).
--               Also on the semantics of vim.fn.mode(), getpos("v"), virtcol({lnum, col, off}, true),
--               charidx, byteidx, strchars(s, 1), foldclosed/foldclosedend, and on ModeChanged / CursorMoved / SafeState firing
--               after the size changed.
--   CHECK:      re-read clear_showcmd() in the new normal.c and diff it against sel_size(); then compare with native: run
--               `:set showcmdloc=last` (the native size appears at the right of the last screen line) and select in a buffer
--               with multibyte text, tabs, a closed fold and an empty line: `v`, `vl`, `v$`, `vj`, `V`, `Vj`, `<C-v>jl` must show
--               the same number as the box does with `showcmdloc=statusline`.
local VIS = { v = "v", V = "V", ["\22"] = "\22", s = "v", S = "V", ["\19"] = "\22" } -- mode() -> kind of Visual area
local SIZE_ARROW = " ⇒ "     -- U+21D2, between the size and the keys

local function pos_lt(a, b) -- getpos() lists: { buf, lnum, col, off }
    if a[2] ~= b[2] then return a[2] < b[2] end
    if a[3] ~= b[3] then return a[3] < b[3] end
    return a[4] < b[4]
end

-- size text of the current Visual / Select area, or nil when not in Visual / Select mode
local function sel_size()
    local kind = VIS[vim.fn.mode()]
    if not kind then return nil end
    local lo, hi = vim.fn.getpos("v"), vim.fn.getpos(".") -- lo = the corner that comes first in the buffer
    if pos_lt(hi, lo) then lo, hi = hi, lo end
    local top, bot = lo[2], hi[2]
    local ft, fe = vim.fn.foldclosed(top), vim.fn.foldclosedend(bot)
    if ft ~= -1 then top = ft end
    if fe ~= -1 then bot = fe end
    local lines = bot - top + 1
    if kind == "\22" then
        local c1 = vim.fn.virtcol({ lo[2], lo[3], lo[4] }, true) -- { first, last } screen column of the char
        local c2 = vim.fn.virtcol({ hi[2], hi[3], hi[4] }, true)
        local left = math.min(c1[1], c2[1])
        local right = c1[2]
        if c2[2] > c1[2] then
            right = (vim.o.selection == "exclusive" and c2[1] - 1 >= c1[2]) and c2[1] - 1 or c2[2]
        end
        return lines .. "x" .. (right - left + 1)
    elseif kind == "V" or lo[2] ~= hi[2] then
        return tostring(lines)
    end
    local line = vim.fn.getline(lo[2])
    local n = #line
    local sc, ec = lo[3] - 1, hi[3] - 1 -- 0-based byte indexes of the two ends
    local stop, eol -- bytes [sc, stop) are counted; eol = the line end counts as one more char and byte
    if vim.o.selection ~= "exclusive" then
        if ec >= n then stop, eol = n, true else stop = vim.fn.byteidx(line, vim.fn.charidx(line, ec) + 1) end
    else
        stop = math.min(ec, n)
    end
    local sub = line:sub(sc + 1, stop)
    local bytes, chars = #sub, vim.fn.strchars(sub, 1)
    if eol then bytes, chars = bytes + 1, chars + 1 end
    return bytes == chars and tostring(chars) or (chars .. "-" .. bytes)
end

-- what the box shows right now: `size ⇒ keys` in Visual / Select mode (just `size` when there are no keys yet), else the keys
local function render()
    local keys = #cur > 0 and fmt() or last
    local ok, sz = pcall(sel_size) -- never let an error here break every statusline draw
    if not ok or sz == nil then return keys end
    return keys ~= "" and (sz .. SIZE_ARROW .. keys) or sz
end

-- VERSION-WATCH[8]  replay()
--   AIM:        which-key captures keys, then re-feeds them with nvim_feedkeys(..., "mit"), so vim.on_key sees the same typed keys
--               twice. replay() recognises a typed key that repeats keys already in `cur` (matched by text) and swallows it, so
--               each key shows once. Without it the commands completed through which-key fail (their keys are recorded twice).
--   DEPENDS ON: which-key's state.lua re-feeding with nvim_feedkeys(feed, "mit") including count and register (state.lua:228-239
--               at 3aab214).
--   CHECK:      re-read that re-feed code in the new which-key; cases `100gg`, `3` `<Space>` `j`, completed `<Space>ff`.
--               Known, unverified risk: a key reader like flash.nvim's `s` (getcharstr) could have a typed
--               char swallowed when it equals an earlier key of the command.
-- Which-key replay swallower
-- try to swallow `tk` as part of a which-key replay; returns true when swallowed
local function replay(tk)
    local cat = table.concat(cur)
    if rep == nil then
        local from = 0
        for i = 1, #cur do
            if cat:sub(from + 1, from + #tk) == tk then
                rep = { from = from, pos = #tk }
                break
            end
            from = from + #cur[i]
        end
        if rep == nil then return false end
    else
        if cat:sub(rep.from + rep.pos + 1, rep.from + rep.pos + #tk) ~= tk then
            rep = nil
            return false
        end
        rep.pos = rep.pos + #tk
    end
    if rep.from + rep.pos >= #cat then rep, cand = nil, false end -- replay complete
    return true
end

-- The key handler
vim.on_key(function(key, typed)
    local kt = norm(vim.fn.keytrans(key))
    if typed == "" then
        if #cur > 0 and not internal(kt) then exec[#exec + 1] = ekey(kt) end
        return
    end
    local tk = norm(vim.fn.keytrans(typed))
    local mode = vim.fn.mode(1)
    -- VERSION-WATCH[4]: CMD_MODES check and the mode "R" + last key "r" exception (see the block at CMD_MODES)
    -- while "r{char}" waits for its char Neovim reports mode "R" (normal.c fakes Replace state for :lmap): accept that char
    if not CMD_MODES[mode:sub(1, 1)] and not (mode == "R" and cur[#cur] == "r") then return end
    local single = tk:match("^<([^<>]+)>$")
    if single and IGNORED[single] then return end
    -- VERSION-WATCH[9]  command boundary #2 (the other one is the SafeState autocmd at the bottom of this file)
    --   AIM:        a change of mode family between two typed keys (e.g. `V` then `x`) ends the command in flight.
    --   DEPENDS ON: with which-key, Visual / operator-pending start a deferred capture loop at once, so SafeState does not fire
    --               between `V` and the next key; also on when Neovim fires SafeState (state.c, normal.c, edit.c, ex_getln.c).
    --   CHECK:      cases `V` then `x`, `v` `l` `d`, `c` `w` `a` `b` `Esc`.
    -- second boundary: the mode family changed since the last typed key (e.g. "V" then "x"). Needed because with which-key
    -- Visual mode starts a deferred capture loop at once, so SafeState never fires between "V" and the next key
    local fam = family(mode)
    if #cur > 0 and fam ~= cur_fam then
        last = fmt()
        reset()
    end
    cur_fam = fam
    local active = wk_active()
    -- VERSION-WATCH[7], [8]: wk_active() and replay() -- both depend on which-key internals (see their blocks)
    if cand and not active and replay(tk) then
        if not internal(kt) and kt ~= tk then exec[#exec + 1] = ekey(kt) end
        return
    end
    cur[#cur + 1] = tk
    if active or internal(kt) then cand = true end
    if not internal(kt) and kt ~= tk then exec[#exec + 1] = ekey(kt) end
    redraw()
end, vim.api.nvim_create_namespace("showcmd_v2"))

-- VERSION-WATCH[9]  command boundary #1: SafeState
--   AIM:        when Neovim is idle with nothing pending, the command in flight becomes `last` and the statusline is redrawn.
--               (Boundary #2, the mode-family change, is in the key handler above.) It also redraws when only the selection
--               size changed (VERSION-WATCH[20]), even if no command was in flight.
--   DEPENDS ON: the SafeState event firing exactly when Neovim has nothing pending (state.c, normal.c, edit.c, ex_getln.c;
--               autocmd.txt:1032 in v0.12.6), and the which-key deferred loop in visual / operator-pending mode (see the handler).
--   CHECK:      cases `V` then `x`, `v` `l` `d`, `c` `w` `a` `b` `Esc`. Keys that arrive in one terminal read (paste, keys
--               typed while Neovim is busy) merge into one command, because SafeState does not fire while typeahead
--               exists. Tested on v0.12.6 with the full config: `jjkk` in one write -> box `jjkk→gjgjgkgk` (→gj/gk from
--               LazyVim's j/k mappings); `j` and `k` sent separately -> box `k→gk`.
-- Command boundary and the getter
local group = vim.api.nvim_create_augroup("showcmd_v2", { clear = true })

local function refresh() -- redraw only when what the box would show differs from what the statusline last showed
    if render() ~= drawn then redraw() end
end

vim.api.nvim_create_autocmd("SafeState", {
    group = group,
    callback = function()
        if #cur > 0 then
            last = fmt()
            reset()
        end
        refresh()
    end,
})
-- VERSION-WATCH[20]: size changes that no typed key announces (mouse drag, mode change, cursor move)
vim.api.nvim_create_autocmd({ "ModeChanged", "CursorMoved" }, { group = group, callback = refresh })

function M.get()
    drawn = render()
    return drawn
end

return M