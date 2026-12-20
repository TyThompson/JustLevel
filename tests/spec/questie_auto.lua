-- Questie Auto Accept / Auto Complete yield to JustLevel's own automation prefs.

local previousFrame = CreateFrame
local previousSlash = SlashCmdList
SlashCmdList = SlashCmdList or {}
CreateFrame = CreateFrame or function()
    return {
        RegisterEvent = function() end,
        SetScript = function() end,
    }
end
JustLevelPath = JustLevelPath or {}
JustLevelPath.OnCleared = JustLevelPath.OnCleared or function() end
if (not JustLevel or not JustLevel.PreferOwnQuestAutomation) and JustLevelGuides then
    dofile("JustLevel.lua")
end
CreateFrame = previousFrame
SlashCmdList = previousSlash

local previousQuestie = Questie
local previousDb = JustLevelDB

local function questieProfile(acceptOn, completeOn, breadcrumbOn)
    return {
        autoAccept = {
            enabled = acceptOn and true or false,
            trivial = false,
            repeatable = true,
            pvp = true,
            dungeon = true,
            rejectSharedInBattleground = false,
            abandonBreadcrumbFollowup = breadcrumbOn and true or false,
        },
        autocomplete = completeOn and true or false,
        autoModifier = "shift",
    }
end

Questie = { db = { profile = questieProfile(true, true, true) } }
JustLevelDB = { autoGrab = false, autoComplete = false }
check("JustLevel turns off Questie auto-accept and auto-complete",
    JustLevel.PreferOwnQuestAutomation() == true
    and Questie.db.profile.autoAccept.enabled == false
    and Questie.db.profile.autocomplete == false)
check("turning Questie off leaves other Questie auto settings",
    Questie.db.profile.autoAccept.abandonBreadcrumbFollowup == true
    and Questie.db.profile.autoAccept.repeatable == true
    and Questie.db.profile.autoAccept.pvp == true
    and Questie.db.profile.autoAccept.dungeon == true
    and Questie.db.profile.autoModifier == "shift")
check("turning Questie off does not force JustLevel grab or complete on",
    JustLevelDB.autoGrab == false and JustLevelDB.autoComplete == false)

JustLevelDB.autoGrab = true
JustLevelDB.autoComplete = true
Questie.db.profile = questieProfile(true, true, false)
JustLevel.PreferOwnQuestAutomation()
check("JustLevel grab and complete stay on when the player enabled them",
    JustLevelDB.autoGrab == true and JustLevelDB.autoComplete == true
    and Questie.db.profile.autoAccept.enabled == false
    and Questie.db.profile.autocomplete == false)
check("breadcrumb protection stays off when the player left it off",
    Questie.db.profile.autoAccept.abandonBreadcrumbFollowup == false)

JustLevelDB.autoGrab = false
JustLevelDB.autoComplete = true
Questie.db.profile = questieProfile(false, false, true)
JustLevel.PreferOwnQuestAutomation()
check("JustLevel prefs still decide when Questie automation was already off",
    JustLevelDB.autoGrab == false and JustLevelDB.autoComplete == true
    and Questie.db.profile.autoAccept.enabled == false
    and Questie.db.profile.autocomplete == false)

Questie = nil
JustLevelDB = { autoGrab = false, autoComplete = false }
check("missing Questie is a no-op", JustLevel.PreferOwnQuestAutomation() == false
    and JustLevelDB.autoGrab == false and JustLevelDB.autoComplete == false)

Questie = previousQuestie
JustLevelDB = previousDb

local mainFile = io.open("JustLevel.lua", "r")
local mainText = mainFile:read("*a")
mainFile:close()
check("JustLevel load turns Questie quest automation off",
    mainText:find("function JustLevel.PreferOwnQuestAutomation()", 1, true) ~= nil
    and mainText:find("JustLevel.PreferOwnQuestAutomation()", 1, true) ~= nil
    and mainText:find('arg1 == "Questie"', 1, true) ~= nil
    and mainText:find("PLAYER_LOGIN", 1, true) ~= nil)
check("JustLevel does not turn Questie auto-accept or auto-complete back on",
    mainText:find("autoAccept.enabled = true", 1, true) == nil
    and mainText:find("profile.autocomplete = true", 1, true) == nil)
check("JustLevel automation still reads its own grab and complete prefs",
    mainText:find("local grabOn = JustLevelDB.autoGrab and true or false", 1, true) ~= nil
    and mainText:find("local completeOn = JustLevelDB.autoComplete and true or false", 1, true) ~= nil
    and mainText:find("if not grabOn and not completeOn then", 1, true) ~= nil)
