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
    dofile("JustLevelLockboxes.lua")
    check("a lock below the rogue's skill is red", JustLevel.LockSkillBand(69, 70) == "red")
    check("a lock at the rogue's skill is orange", JustLevel.LockSkillBand(70, 70) == "orange")
    check("a lock stays orange until 25 above it", JustLevel.LockSkillBand(94, 70) == "orange")
    check("a lock turns yellow at 25 above it", JustLevel.LockSkillBand(95, 70) == "yellow")
    check("a lock turns green at 50 above it", JustLevel.LockSkillBand(120, 70) == "green")
    check("a lock turns grey at 100 above it", JustLevel.LockSkillBand(170, 70) == "grey")

    local previousQuestie = Questie
    local previousLoader = QuestieLoader
    local previousData = JustLevelData
    local previousMap = C_Map
    local previousMinimap = Minimap
    local previousFrame = CreateFrame
    local previousPlayer = JustLevelGuides.Player
    local previousRadius = C_Minimap
    Questie = nil
    QuestieLoader = nil
    C_Minimap = { GetViewRadius = function() return 100 end }
    C_Map = {
        GetWorldPosFromMapPos = function(_, vec)
            local x = vec.x or vec[1]
            local y = vec.y or vec[2]
            -- Test yards: map fraction 0.5 is the origin.
            return 1, { x = (0.5 - y) * 1000, y = (0.5 - x) * 1000 }
        end,
    }
    JustLevelData = {
        RawSpawns = function() end,
        ObjectName = function(id)
            if id == 179487 or id == 179489 then
                return "Waterlogged Footlocker"
            end
            return "Object " .. tostring(id)
        end,
        SpawnsFor = function(_, id)
            if id == 179487 then
                return { { map = 1440, x = 0.5, y = 0.49 } }
            end
            if id == 179489 then
                return { { map = 1440, x = 0.51, y = 0.5 } }
            end
            return {}
        end,
    }
    JustLevelGuides.Player = function()
        return { lockpicking = 70, lockpickingMax = 150 }
    end
    local frames = {}
    CreateFrame = function()
        local frame = {
            shown = false,
            texture = nil,
            SetSize = function() end,
            SetFrameStrata = function() end,
            EnableMouse = function() end,
            SetScript = function() end,
            RegisterEvent = function() end,
            ClearAllPoints = function() end,
            SetPoint = function(self, _, _, _, x, y)
                self.x, self.y = x, y
            end,
            Show = function(self) self.shown = true end,
            Hide = function(self) self.shown = false end,
            CreateTexture = function(self)
                local texture = {
                    SetAllPoints = function() end,
                    SetTexture = function() end,
                    SetVertexColor = function(tex, r, g, b)
                        tex.r, tex.g, tex.b = r, g, b
                    end,
                }
                self.texture = texture
                return texture
            end,
        }
        frames[#frames + 1] = frame
        return frame
    end
    Minimap = {
        GetWidth = function() return 140 end,
        GetHeight = function() return 140 end,
        GetZoom = function() return 0 end,
    }
    local previousSpot = JustLevelFilter.PlayerSpot
    JustLevelFilter.PlayerSpot = function()
        return { map = 1440, x = 0.5, y = 0.5, wx = 0, wy = 0, continent = 1 }
    end

    local steps = {
        { where = "Waterlogged Footlocker", detail = "Waterlogged Footlockers on the strand. Shore chests open at 70–80, deeper ones at 110. Mobs here average 18–22. Stay until 150." },
    }
    local tracked = JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local pins = JustLevel.LockboxDots()
    local byId = {}
    for i = 1, #pins do
        byId[pins[i].id] = pins[i]
    end
    local shown = 0
    local orange, red = false, false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.texture then
            shown = shown + 1
            if frame.objectId == 179487 and frame.band == "orange" then
                orange = frame.texture.r == 1 and frame.texture.g == 0.5
            end
            if frame.objectId == 179489 and frame.band == "red" then
                red = frame.texture.r == 1 and frame.texture.g == 0.1
            end
        end
    end
    check("the Lockpicking guide draws lockbox dots from QuestieDB without Questie",
        tracked == true and byId[179487] and byId[179489] and shown == 2)
    check("a shore footlocker at skill 70 is orange and a deeper one is red",
        orange and red)
    local north = false
    for i = 1, #frames do
        if frames[i].shown and frames[i].objectId == 179487 then
            -- y 0.49 is north of 0.50 in the test world, so the dot sits above center.
            north = frames[i].y and frames[i].y > 0 and math.abs(frames[i].x or 0) < 0.01
        end
    end
    check("a lockbox north of the player sits above the minimap center", north)
    local cleared = JustLevel.SyncLockboxTracking(steps, { guide = "dynamic" })
    local stillShown = false
    for i = 1, #frames do
        if frames[i].shown and frames[i].objectId then
            stillShown = true
        end
    end
    check("leaving the Lockpicking guide clears the lockbox dots",
        cleared == false and not stillShown and #JustLevel.LockboxDots() == 0)
    check("another guide does not draw lockbox dots",
        JustLevel.SyncLockboxTracking(steps, { guide = "deadmines" }) == false)

    JustLevelFilter.PlayerSpot = previousSpot
    JustLevelGuides.Player = previousPlayer
    JustLevelData = previousData
    C_Map = previousMap
    C_Minimap = previousRadius
    Minimap = previousMinimap
    CreateFrame = previousFrame
    Questie = previousQuestie
    QuestieLoader = previousLoader
end
