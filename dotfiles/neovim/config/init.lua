
-- nvim settings
local settingsDir = "settings"

-- auto includes all .lua files in settingsDir - descends to subdirs too
for name, kind in vim.fs.dir(vim.fn.stdpath("config") .. "/lua/" .. settingsDir, { depth = math.huge }) do
  if kind ~= "directory" and name:match("%.lua$") then
    require(settingsDir .. "/" .. (name:gsub("%.lua$", "")))
  end
end

-- plugins and their settings
local pluginsDir = "plugins"
local pluginSpecsDir = pluginsDir .. "/specs"

-- lazy.nvim already auto-includes all plugin spec files

require (pluginsDir .. "/pluginManager")
