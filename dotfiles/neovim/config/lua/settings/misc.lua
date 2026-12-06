
-- You can still use a ! to unconditionally abandon a buffer.
vim.opt.confirm = true


-- Enables project-local configuration. Nvim will execute any .nvim.lua, .nvimrc, or .exrc file found in the current-directory and all parent directories (ordered upwards), if the files are in the trust list.
-- Use :trust to manage trusted files.
-- Set this to false on the level of config you want nvim to stop searching the parent dir for
vim.opt.exrc = true