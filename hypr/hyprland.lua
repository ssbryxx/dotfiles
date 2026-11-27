require("modules.monitors")
require("modules.lid")
require("modules.binds")
require("modules.animations")
require("modules.decoration")
require("modules.autostart")
require("modules.env")
require("modules.layouts")
require("modules.rules")

pcall(function()
    local path = os.getenv("HOME") .. "/.config/themes/current/hypr/colors.lua"
    local f = io.open(path, "r")
    if f then f:close(); dofile(path) end
end)