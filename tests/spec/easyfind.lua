-- EasyFind settings index: section paths and controls for discovery rows.

dofile("JustLevelEasyFind.lua")
dofile("JustLevelPath.lua")

JustLevelDB = {
    hideEscorts = false,
    hideRepeatable = true,
    hidePvp = false,
    hideElite = false,
    autoGrab = true,
    autoComplete = false,
    showQuestLevel = true,
    debug = false,
    pathing = "builtin",
    instancePickups = { gnomeregan = true },
    attunePickups = {},
}

local slashCalls = {}
JustLevel = {
    Slash = function(msg)
        slashCalls[#slashCalls + 1] = msg or ""
    end,
    Refresh = function() end,
    SetPathing = function(id)
        JustLevelDB.pathing = id
    end,
}
JustLevelUI = {
    OpenOptions = function()
        slashCalls[#slashCalls + 1] = "options-open"
    end,
    SyncOptions = function() end,
}

local rows = JustLevelEasyFind.SettingsRows()
check("settings rows are a list", type(rows) == "table" and #rows > 0)

local byPath = {}
local byKey = {}
for i = 1, #rows do
    local row = rows[i]
    local path = row.path or "?"
    byPath[path] = (byPath[path] or 0) + 1
    byKey[path .. "\0" .. tostring(row.name)] = row
    check("row " .. tostring(row.name) .. " has a path", type(row.path) == "string" and row.path ~= "")
    check("row " .. tostring(row.name) .. " opens", type(row.open) == "function")
end

local function rowAt(path, name)
    return byKey[path .. "\0" .. name]
end

check("command rows are indexed", (byPath.Command or 0) >= 10)
check("avoid toggles are indexed", (byPath.Avoid or 0) >= 4)
check("dungeon filters are indexed", (byPath["Dungeon filter"] or 0) >= 5)
check("guide rows are indexed", (byPath.Guide or 0) >= 5)
check("attunement filters are indexed", (byPath["Attunement filter"] or 0) >= 1)
check("pathing rows are indexed", (byPath.Pathing or 0) >= 1)
check("Gnomeregan is both a filter and a guide",
    rowAt("Dungeon filter", "Gnomeregan") ~= nil and rowAt("Guide", "Gnomeregan") ~= nil)

local pvp = rowAt("Avoid", "PvP Quests")
check("PvP Quests is an Avoid toggle", pvp and pvp.control and pvp.control.kind == "check")
check("PvP Quests reads the saved flag", pvp and pvp.control.get() == false)
pvp.control.set(true)
check("PvP Quests writes the saved flag", JustLevelDB.hidePvp == true)

local gnome = rowAt("Dungeon filter", "Gnomeregan")
check("Gnomeregan is a dungeon filter", gnome and gnome.control and gnome.control.kind == "check")
check("Gnomeregan starts selected", gnome and gnome.control.get() == true)
gnome.control.set(false)
check("Gnomeregan can be cleared", JustLevelFilter.InstanceSelected(JustLevelDB.instancePickups, "gnomeregan") == false)

local firstAid = rowAt("Guide", "First Aid")
check("First Aid is a guide row", firstAid and firstAid.control and firstAid.control.kind == "button")
slashCalls = {}
firstAid.control.press()
check("First Aid opens its guide id", slashCalls[1] == "prof-first-aid")

local jlOptions = rowAt("Command", "/jl options")
check("/jl options is a command row", jlOptions ~= nil)
slashCalls = {}
jlOptions.open()
check("/jl options runs the slash handler", slashCalls[1] == "options")

local route = rowAt("Pathing", "Route")
check("Route is a pathing choice", route and route.control and route.control.kind == "choice")
check("Route reads builtin", route and route.control.get() == "builtin")
route.control.set("easyfind")
check("Route writes pathing", JustLevelDB.pathing == "easyfind")

-- Without EasyFind.API the register is a quiet no-op.
EasyFind = nil
JustLevelEasyFind.registered = nil
check("register without EasyFind is false", JustLevelEasyFind.Register() == false)

local registered
EasyFind = {
    API = {
        VERSION = 1,
        RegisterSettingsIndex = function(addon, rowsFn)
            registered = { addon = addon, rows = rowsFn }
            return true
        end,
        RefreshSettingsIndex = function() end,
    },
}
JustLevelEasyFind.registered = nil
check("register with EasyFind succeeds", JustLevelEasyFind.Register() == true)
check("register uses the JustLevel title", registered and registered.addon == "JustLevel")
check("register hands SettingsRows", registered and registered.rows == JustLevelEasyFind.SettingsRows)
check("a second register refreshes only", JustLevelEasyFind.Register() == true)
