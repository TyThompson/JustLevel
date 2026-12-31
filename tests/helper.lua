-- Shared setup for the specs: loads the addon files and defines check().
-- Run from the repo root through tests/filter_spec.lua.

dofile("JustLevelFilter.lua")
dofile("JustLevelGuides.lua")
dofile("JustLevelAttune.lua")
dofile("JustLevelKeys.lua")
dofile("JustLevelReps.lua")
dofile("JustLevelProfessions.lua")
dofile("JustLevelClass.lua")
dofile("JustLevelTravel.lua")
dofile("JustLevelHearth.lua")
dofile("JustLevelGamepad.lua")
dofile("JustLevelUI.lua")

local function loadTocFolder(folder)
    local file = io.open("JustLevel.toc", "r")
    local text = file:read("*a")
    file:close()
    local loaded = {}
    for name in text:gmatch(folder .. "/([%w_]+%.lua)") do
        loaded[#loaded + 1] = name
        dofile(folder .. "/" .. name)
    end
    return loaded
end

professionFiles = loadTocFolder("Professions")
extraFiles = loadTocFolder("Extra")
loadTocFolder("Attunements")
loadTocFolder("Class")
loadTocFolder("Keys")
loadTocFolder("Reputations")
loadTocFolder("Transmogs")
loadTocFolder("Legendary")
JustLevelProfessions.Audit()

local fails = 0

function check(name, cond)
    if cond then
        io.write("ok   " .. name .. "\n")
    else
        fails = fails + 1
        io.write("FAIL " .. name .. "\n")
    end
end

function failures()
    return fails
end
