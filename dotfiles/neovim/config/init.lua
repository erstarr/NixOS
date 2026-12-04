
-- nvim settings
local settingsDir = "settings"

require (settingsDir .. "/keymaps")
require (settingsDir .. "/clipboard")



-- plugins and their settings
local pluginsDir = "plugins"
local pluginSpecsDir = pluginsDir .. "/specs"

require (pluginsDir .. "/pluginManager")
-- require (pluginsDir .. "/")
