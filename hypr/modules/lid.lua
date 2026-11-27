local INTERNAL = "eDP-1"
local EXTERNAL = "HDMI-A-2"
local lid_flag = false

local function lid_closed()
    local ok, res = pcall(function()
        local p = io.popen("cat /proc/acpi/button/lid/*/state 2>/dev/null")
        local out = p:read("*a"); p:close(); return out
    end)
    if ok and res and #res > 0 then return res:find("closed") ~= nil end
    return lid_flag
end

local function present(name)
    for _, m in ipairs(hl.get_monitors()) do if m.name == name then return true end end
    return false
end

local function bind_workspaces(first, second)
    for i = 1, 5  do hl.workspace_rule({ workspace = tostring(i), monitor = first,  default = (i == 1) }) end
    for i = 6, 10 do hl.workspace_rule({ workspace = tostring(i), monitor = second, default = (i == 6) }) end
end

local function handle_lid(override)
    local closed = lid_closed()
    if override ~= nil then closed = override end
    local ext = present(EXTERNAL)
    local internal_on = not (closed and ext)

    if internal_on then
        hl.monitor({ output = INTERNAL, mode = "preferred", position = "auto", scale = "auto" })
    else
        hl.monitor({ output = INTERNAL, disabled = true })
    end

    if internal_on and ext then bind_workspaces(INTERNAL, EXTERNAL)       -- extension : 6-10 sur HDMI
    elseif ext then            bind_workspaces(EXTERNAL, EXTERNAL)        -- principal : 1-10 sur HDMI
    else                       bind_workspaces(INTERNAL, INTERNAL) end
end

hl.bind("switch:on:Lid Switch",  function() lid_flag = true;  handle_lid(true)  end, { locked = true })
hl.bind("switch:off:Lid Switch", function() lid_flag = false; handle_lid(false) end, { locked = true })
hl.on("monitor.added", function() handle_lid() end)

-- HDMI débranché capot fermé : plus aucun écran actif, un reload réactive l'interne
hl.on("monitor.removed", function()
    handle_lid()
    if lid_closed() and not present(EXTERNAL) then hl.exec_cmd("sleep 1; hyprctl reload") end
end)

handle_lid()