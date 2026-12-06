-- Custom Keymaps




-- Keybind Behavioral Settings

-- h/l wrap to next line if at beginning/end end of the line
vim.opt.whichwrap:append("h,l")

-- Default nvim intellisense popup (pluins often have their own settings) ==> Insert mode: remap <Tab>. The function's return value is the key sequence Neovim runs (expr = true).
vim.keymap.set('i', '<Tab>', function()
  -- A built-in completion menu is open (blink.cmp's menu doesn't count here).
  if vim.fn.pumvisible() == 1 then
    -- Nothing is selected yet (e.g. 'completeopt' has "noselect"):
    -- <C-n> selects the first item, <C-y> accepts it.
    if vim.fn.complete_info({ 'selected' }).selected == -1 then
      return '<C-n><C-y>'
    end
    -- An item is already selected: accept it.
    -- For LSP completions, <C-y> also applies snippet expansion, text edits and commands.
    return '<C-y>'

  -- No menu, but a snippet is active with a next tabstop: jump to it.
  -- This keeps Neovim's default Insert-mode Tab behaviour, which this mapping overrides.
  elseif vim.snippet.active({ direction = 1 }) then
    return '<Cmd>lua vim.snippet.jump(1)<CR>'
  end

  -- Nothing else applies: insert a normal Tab.
  return '<Tab>'
end, { expr = true, silent = true }) -- expr: use the return value as keys; silent: no command echo




-- misc

-- allow ctrl in insert mode
vim.opt.allowrevins = true


