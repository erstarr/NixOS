-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- AI SLOP: This part is slopped. Notes for AI interactable update instructions present.
-- VERSION-WATCH[22] -- this block is version dependent. Any addition, removal or modification in the items
-- below must be re-checked before it is trusted again.
--   AIM:        pressing Ctrl-I must be shown as <C-I> by the key box (showcmd_v2.lua, built on vim.on_key), not as
--               <Tab>. Without a <C-I> mapping Neovim converts <C-I> to <Tab> BEFORE vim.on_key (key AND typed are
--               "\t"), whatever the terminal sends. When <C-I> and <Tab> are BOTH mapped they are distinct keys and
--               on_key's `typed` argument is <C-I> for Ctrl-I and <Tab> for Tab. Each key is mapped to ITSELF, so the
--               behavior stays the builtin one (jump forward in the jumplist).
--   DEPENDS ON: Neovim docs: motion.txt:1064-1072 (CTRL-I can be mapped separately from <Tab> in a terminal with
--               CSI u / modifyOtherKeys "on the condition that both keys are mapped, otherwise the mapping applies to
--               both"), tui.txt:137-148 and :163- (Nvim enables CSI u / modifyOtherKeys at startup),
--               vim_diff.txt:652-653.
--               Terminal: Neovim v0.12.6 sends `CSI ? u` and, if the terminal answers, pushes kitty keyboard flags 3
--               (`CSI > 3 u`, tui.c tui_set_key_encoding). kitty v0.51.1 then sends Ctrl+i as `CSI 105;5u` (release
--               `CSI 105;5:3u`) and Tab as a plain `\t` (kitty key_encoding.c encode_key; docs/keyboard-protocol.rst
--               "Disambiguate escape codes": Enter, Tab and Backspace keep their legacy bytes). A terminal (or a
--               tmux in between) that sends no extended encoding for Ctrl+i leaves both keys as <Tab>.
--               Tested on Neovim v0.12.6 in a pty that answers like kitty, sending the bytes above (not in a real kitty
--               window). on_key(key|typed) for Ctrl+i: no mappings -> <Tab>|<Tab>; only <C-I> mapped -> <C-I> runs that
--               mapping AND Tab runs it too; both mapped (this block) -> <Tab>|<C-I>, Tab -> <Tab>|<Tab>.
--   SIDE EFFECT: an earlier n/x/o mapping for <Tab> or <C-I> is replaced by these two (a later one replaces these).
--               With all plugins of lazy-lock.json loaded (`:Lazy load all`) these two are the only global n/x/o
--               mappings for <Tab> / <C-I>. Neovim's own default <Tab> mapping (vim.snippet.jump) is i/s mode only.
--               Modes: n, x, o only (tested identical to no mapping: jumplist forward, visual mode, `d<C-I>`).
--               Insert, command-line and select mode are NOT mapped: Ctrl-I there stays <Tab> (and blink.cmp's
--               insert-mode <Tab> is untouched).
--               BEHAVIOR CHANGE: in a buffer that maps <Tab> buffer-locally but not <C-I>, Ctrl-I runs THIS global
--               <C-I> (jump forward) instead of that buffer's <Tab>; Tab itself still runs the buffer's <Tab>.
--               Tested: snacks picker input window in normal mode -> Ctrl-I no longer does select_and_next.
--               Same mechanism, from source only (not tested in those windows): snacks picker list window (<Tab> n/x),
--               nui menu (<Tab> n, focus_next), grug-far (<Tab> n, nextInput). gitsigns' commit buffer maps <C-i>
--               buffer-locally, which wins there: unaffected.
--   CHECK:      after a Neovim, kitty or plugin update: press Ctrl-I and Tab in normal mode; the box must show
--               `<C-i>→<Tab>` for the first (showcmd_v2.lua norm() lower-cases the letter) and `<Tab>` for the second.
--               If both show <Tab>: the terminal sends no extended encoding, or another mapping replaced these.
--               Run `:Lazy load all`, then `:verbose nmap <Tab>`, `:verbose nmap <C-I>` (and xmap / omap): only these
--               two may be listed. To find new buffer-local <Tab> mappings affected by the BEHAVIOR CHANGE, grep the
--               plugin sources for "<Tab>" / "<C-I>" (case-insensitive) and check which ones are buffer-local.
vim.keymap.set({ "n", "x", "o" }, "<C-I>", "<C-I>", { desc = "Jump forward (own mapping: key box can tell it from <Tab>)" })
vim.keymap.set({ "n", "x", "o" }, "<Tab>", "<Tab>", { desc = "Jump forward (same as <C-I>)" })

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

