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

do
    local shown, hidden, styled = {}, {}, {}
    local frames = {}
    local function frameFor(id)
        local texture = {
            color = nil,
            SetVertexColor = function(self, r, g, b)
                self.color = { r, g, b }
                styled[id] = self.color
            end,
        }
        return { data = {}, texture = texture }
    end
    local previousLoader = QuestieLoader
    local previousQuestie = Questie
    local previousColor = PowerBarColor
    PowerBarColor = { ENERGY = { r = 1, g = 1, b = 0 } }
    Questie = {
        API = { isReady = true },
        icons = { object = "Interface\\AddOns\\Questie\\Icons\\object.blp" },
    }
    QuestieLoader = {
        ImportModule = function(_, name)
            if name ~= "QuestieMap" then
                return nil
            end
            return {
                manualFrames = { any = {} },
                ShowObject = function(self, id, icon, scale)
                    shown[#shown + 1] = { id = id, icon = icon, scale = scale }
                    self.manualFrames.any[-id] = { "lock" .. id }
                    frames[id] = frameFor(id)
                end,
                GetManualFrames = function(_, id)
                    local objectId = -id
                    if frames[objectId] then
                        return { frames[objectId] }
                    end
                    return {}
                end,
                UnloadManualFrames = function(self, id)
                    hidden[#hidden + 1] = -id
                    self.manualFrames.any[id] = nil
                    frames[-id] = nil
                end,
            }
        end,
    }
    local steps = {
        { where = "Waterlogged Footlocker", detail = "Waterlogged Footlockers on the strand. Shore chests open at 70–80, deeper ones at 110. Mobs here average 18–22. Stay until 150." },
    }
    local tracked = JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local shownById = {}
    for i = 1, #shown do
        shownById[shown[i].id] = shown[i]
    end
    check("the Lockpicking guide tracks its lockboxes with Questie",
        tracked == true
        and shownById[179487] and shownById[179489]
        and shownById[179487].scale > 0.7
        and shownById[179487].icon == Questie.icons.object)
    check("tracked lockboxes use the rogue energy yellow and a larger icon",
        styled[179487] and styled[179487][1] == 1 and styled[179487][2] == 1 and styled[179487][3] == 0
        and styled[179489] and styled[179489][1] == 1 and styled[179489][2] == 1 and styled[179489][3] == 0
        and shownById[179487].scale == 1.6)
    local cleared = JustLevel.SyncLockboxTracking(steps, { guide = "dynamic" })
    local hiddenSet = {}
    for i = 1, #hidden do
        hiddenSet[hidden[i]] = true
    end
    check("leaving the Lockpicking guide clears the lockbox notes JustLevel added",
        cleared == false and hiddenSet[179487] and hiddenSet[179489])
    check("another guide does not track lockboxes",
        JustLevel.SyncLockboxTracking(steps, { guide = "deadmines" }) == false)
    QuestieLoader = previousLoader
    Questie = previousQuestie
    PowerBarColor = previousColor
end
