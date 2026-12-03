-- Last-command box v2: typed keys (vim.on_key `typed`), real time, explicit modifiers, `typed→executed`.
--   typed key  = on_key event with typed ~= ""        -> part of the command, shown by keytrans(typed)
--   other key  = on_key event with typed == ""        -> produced by Neovim/a mapping: shown after "→" (what the command became)
--   boundary   = SafeState (nothing pending)          -> the command in flight becomes `last`
--   which-key  = captures keys with getcharstr, then re-feeds them with nvim_feedkeys("mit"): on_key sees them twice -> replays are matched by text and swallowed
local M = {}

local ARROW = "→"            -- U+2192
local MAX_EXEC = 40          -- max chars of the "→..." part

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
-- modes whose typed keys count as commands (mode(1) first char): normal/op-pending, visual, select
local CMD_MODES = { n = true, v = true, V = true, ["\22"] = true, s = true, S = true, ["\19"] = true }
-- an "→..." part that is only noise (which-key cancels op-pending with <C-\><C-N><Esc>; shown here after norm())
local EXEC_IGNORE = { ["<C-\\><C-n><Esc>"] = true }

local cur, exec = {}, {}   -- names of typed keys / keys it became, for the command in flight
local last = ""
local drawn = ""           -- what the statusline last asked for
local cand = false         -- a Lua-mapping key or a which-key capture key was seen in this command: later typed keys may be replays
local rep = nil            -- { from = byte offset in concat(cur), pos = bytes matched }
local cur_fam = "n"        -- mode family ("n" normal/op-pending, "v" visual, "s" select) of the last typed key of the command in flight

-- helpers

local function norm(tr) -- keytrans prints a typed Ctrl-letter in upper case; show <C-w>. <C-S-X> etc. stay as Neovim names them
    return (tr:gsub("^<C%-(%u)>$", function(c) return "<C-" .. c:lower() .. ">" end))
end
local function ekey(kt) return kt == "<Space>" and " " or kt end -- a space inside the "→..." part is shown as a space
local function internal(tr) return tr == "<Cmd>" or tr:find("^<t_") ~= nil end -- K_COMMAND / K_LUA and other KS_EXTRA keys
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

local function redraw()
    pcall(function()
        if vim.api.nvim__redraw then
            vim.api.nvim__redraw({ statusline = true, flush = true })
        else
            vim.cmd.redrawstatus()
        end
    end)
end

local function family(mode)
    local c = mode:sub(1, 1)
    if c == "v" or c == "V" or c == "\22" then return "v" end
    if c == "s" or c == "S" or c == "\19" then return "s" end
    return "n"
end

local function reset()
    cur, exec, cand, rep = {}, {}, false, nil
end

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
    -- while "r{char}" waits for its char Neovim reports mode "R" (normal.c fakes Replace state for :lmap): accept that char
    if not CMD_MODES[mode:sub(1, 1)] and not (mode == "R" and cur[#cur] == "r") then return end
    local single = tk:match("^<([^<>]+)>$")
    if single and IGNORED[single] then return end
    -- second boundary: the mode family changed since the last typed key (e.g. "V" then "x"). Needed because with which-key
    -- Visual mode starts a deferred capture loop at once, so SafeState never fires between "V" and the next key
    local fam = family(mode)
    if #cur > 0 and fam ~= cur_fam then
        last = fmt()
        reset()
    end
    cur_fam = fam
    local active = wk_active()
    if cand and not active and replay(tk) then
        if not internal(kt) and kt ~= tk then exec[#exec + 1] = ekey(kt) end
        return
    end
    cur[#cur + 1] = tk
    if active or internal(kt) then cand = true end
    if not internal(kt) and kt ~= tk then exec[#exec + 1] = ekey(kt) end
    redraw()
end, vim.api.nvim_create_namespace("showcmd_v2"))

-- Command boundary and the getter
vim.api.nvim_create_autocmd("SafeState", {
    group = vim.api.nvim_create_augroup("showcmd_v2", { clear = true }),
    callback = function()
        if #cur == 0 then return end
        last = fmt()
        reset()
        if last ~= drawn then redraw() end
    end,
})

function M.get()
    drawn = #cur > 0 and fmt() or last
    return drawn
end

return M