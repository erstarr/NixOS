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
--               vim_diff.txt:652-653. Tested in a pty on Neovim v0.12.6 with hand-injected sequences (handoff rev
--               9c/9d, harness t_ci.lua, run_ci2.py, run_ci3.py).
--   SIDE EFFECT: an earlier n/x/o mapping for <Tab> or <C-I> is replaced by these two (a later one replaces these).
--               LazyVim 0fa4a84 core + default extras have none in normal mode (grep of lua/); 
--               Check first: `:verbose nmap <Tab>` and `:verbose nmap <C-I>`.
--               Modes: n, x, o only (tested identical to no mapping: jumplist forward, visual mode, `d<C-I>`).
--               Insert, command-line and select mode are NOT mapped: Ctrl-I there stays <Tab> (and blink.cmp's
--               insert-mode <Tab> is untouched).
--   CHECK:      after a Neovim, kitty or LazyVim update: press Ctrl-I and Tab in normal mode; the box must show
--               <C-I> (or <C-I>→<Tab>) for the first and <Tab> for the second. If both show <Tab>: the terminal
--               sends no extended encoding, or another mapping replaced these (`:verbose nmap <C-I>`).
vim.keymap.set({ "n", "x", "o" }, "<C-I>", "<C-I>", { desc = "Jump forward (own mapping: key box can tell it from <Tab>)" })
vim.keymap.set({ "n", "x", "o" }, "<Tab>", "<Tab>", { desc = "Jump forward (same as <C-I>)" })

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

