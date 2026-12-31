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

check("debug links never replace Blizzard's SetItemRef", (function()
    local savedUtil, savedRef, savedHook = LinkUtil, SetItemRef, hooksecurefunc
    local savedOpen = JustLevel.OpenDebugDump
    local opened = {}
    JustLevel.OpenDebugDump = function(id) opened[#opened + 1] = id end
    local handlers, hooks = {}, {}
    local blizzard = function() end
    LinkUtil = {
        IsLinkHandlerRegistered = function(kind) return handlers[kind] ~= nil end,
        RegisterLinkHandler = function(kind, fn) handlers[kind] = fn end,
    }
    SetItemRef = blizzard
    hooksecurefunc = function(name, fn) hooks[name] = fn end
    local mode = JustLevel.ClaimDebugLinks()
    local unchanged = SetItemRef == blizzard and hooks.SetItemRef == nil
    local handled = false
    if handlers.justlevel then
        handled = handlers.justlevel("justlevel:12", "|cff88ccff|Hjustlevel:12|h[copy]|h|r", { type = "justlevel", options = "12" }) == nil
            and opened[1] == 12
    end
    LinkUtil = nil
    local legacy = JustLevel.ClaimDebugLinks()
    local legacyOk = legacy == "hook" and SetItemRef == blizzard and type(hooks.SetItemRef) == "function"
    if legacyOk then
        hooks.SetItemRef("item:5", "item")
        hooks.SetItemRef("justlevel:13", "[copy]")
        legacyOk = #opened == 2 and opened[2] == 13
    end
    LinkUtil, SetItemRef, hooksecurefunc = savedUtil, savedRef, savedHook
    JustLevel.OpenDebugDump = savedOpen
    return mode == "linkutil" and unchanged and handled and legacyOk
end)())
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
    local previousDb = JustLevelDB
    local previousDui = DUIQuestFrame
    DUIQuestFrame = nil
    JustLevelDB = {}
    check("unset accept delay stays at the current 0 ms timing", JustLevel.QuestAcceptDelayMs() == 0)
    check("unset turn-in delay is 100 ms", JustLevel.QuestTurnInDelayMs() == 100)
    DUIQuestFrame = {}
    check("unset accept delay stays 50 ms when DialogueUI is loaded", JustLevel.QuestAcceptDelayMs() == 50)
    JustLevelDB.questAcceptDelayMs = 80
    JustLevelDB.questTurnInDelayMs = 250
    check("a saved accept delay drives accept timing", JustLevel.QuestAcceptDelayMs() == 80)
    check("a saved turn-in delay drives turn-in timing", JustLevel.QuestTurnInDelayMs() == 250)
    JustLevelDB = previousDb
    DUIQuestFrame = previousDui
end
do
    local skillAt = mainText:find('if event == "SKILL_LINES_CHANGED" then', 1, true)
    local skillBody = skillAt and mainText:sub(skillAt, skillAt + 1400)
    local refreshAt = skillBody and skillBody:find("JustLevel.Refresh(true)", 1, true)
    local returnAt = skillBody and skillBody:find("\n        return\n", 1, true)
    local blockedAt = skillBody and skillBody:find("JustLevel.RecalcBlocked()", 1, true)
    check("a lockpicking skill-up refreshes the bar and guide while standing still",
        skillBody ~= nil
        and refreshAt ~= nil
        and returnAt ~= nil
        and refreshAt < returnAt
        and (blockedAt == nil or returnAt < blockedAt)
        and skillBody:find("DropBuiltGuides", 1, true) ~= nil
        and skillBody:find("JustLevel.PaintLockboxes()", 1, true) ~= nil)
end

do
    dofile("JustLevelLockboxes.lua")
    local lockboxFile = io.open("JustLevelLockboxes.lua", "r")
    local lockboxSource = lockboxFile:read("*a")
    lockboxFile:close()
    check("lockbox tracking never hooks world map frame scripts",
        lockboxSource:find("WorldMapFrame:HookScript", 1, true) == nil
        and lockboxSource:find("WorldMapFrame.HookScript", 1, true) == nil)
    check("lockbox map show waits for WorldMapOnShow after quest pins",
        lockboxSource:find('RegisterCallbackWithHandle("WorldMapOnShow"', 1, true) ~= nil
        and lockboxSource:find('RegisterCallbackWithHandle("WorldMapOnHide"', 1, true) ~= nil
        and lockboxSource:find("C_Timer.After(0, run)", 1, true) ~= nil)
    check("WORLD_MAP_OPEN does not paint lockboxes before quest pins",
        lockboxSource:find('driver:RegisterEvent("WORLD_MAP_OPEN")', 1, true) ~= nil
        and lockboxSource:find('if event == "WORLD_MAP_OPEN" then', 1, true) ~= nil)
    local previousLockDb = JustLevelDB
    JustLevelDB = {}
    check("a lock below the rogue's skill is red", JustLevel.LockSkillBand(69, 70) == "red")
    check("a lock at the rogue's skill is orange", JustLevel.LockSkillBand(70, 70) == "orange")
    check("a lock stays orange until 25 above it", JustLevel.LockSkillBand(94, 70) == "orange")
    check("a lock turns yellow at 25 above it", JustLevel.LockSkillBand(95, 70) == "yellow")
    check("a lock turns green at 50 above it", JustLevel.LockSkillBand(120, 70) == "green")
    check("a shore footlocker stays green through 149", JustLevel.LockSkillBand(149, 70) == "green")
    check("a shore footlocker turns grey at 150", JustLevel.LockSkillBand(150, 70) == "grey")
    check("a lock 110 chest stays green at 189 and turns grey at 190",
        JustLevel.LockSkillBand(189, 110) == "green" and JustLevel.LockSkillBand(190, 110) == "grey")
    check("a lock 150 chest turns grey at 230",
        JustLevel.LockSkillBand(229, 150) == "green" and JustLevel.LockSkillBand(230, 150) == "grey")
    check("a dented footlocker uses its published grey",
        JustLevel.LockSkillBand(250, 175, 179492) == "green" and JustLevel.LockSkillBand(251, 175, 179492) == "grey"
        and JustLevel.LockSkillBand(299, 200, 179494) == "green" and JustLevel.LockSkillBand(300, 200, 179494) == "grey"
        and JustLevel.LockSkillBand(300, 225, 179496) == "green" and JustLevel.LockSkillBand(301, 225, 179496) == "grey")
    check("a Practice Lockbox uses its published bands", JustLevel.LockSkillBand(29, 1, 178244) == "orange" and JustLevel.LockSkillBand(30, 1, 178244) == "yellow" and JustLevel.LockSkillBand(55, 1, 178244) == "green" and JustLevel.LockSkillBand(100, 1, 178244) == "grey")
    check("a Buccaneer's Strongbox uses its published grey", JustLevel.LockSkillBand(104, 1, 123330) == "green" and JustLevel.LockSkillBand(105, 1, 123330) == "grey")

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
        GetMapPosFromWorldPos = function(_, vec, mapId)
            local wx = vec.x or vec[1]
            local wy = vec.y or vec[2]
            return mapId, { x = 0.5 - wy / 1000, y = 0.5 - wx / 1000 }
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
    CreateFrame = function(_, _, parent)
        local frame = {
            shown = false,
            texture = nil,
            parent = parent,
            SetSize = function(self, width, height)
                self.width, self.height = width, height
            end,
            SetFrameStrata = function() end,
            SetFrameLevel = function(self, level) self.level = level end,
            SetParent = function(self, nextParent) self.parent = nextParent end,
            EnableMouse = function(self, enabled)
                self.mouse = enabled and true or false
            end,
            EnableMouseMotion = function(self, enabled)
                self.mouseMotion = enabled and true or false
            end,
            SetMouseClickEnabled = function(self, enabled)
                self.mouseClick = enabled and true or false
            end,
            SetScript = function(self, script, handler) self[script] = handler end,
            RegisterEvent = function(self, event)
                self.events = self.events or {}
                self.events[event] = true
            end,
            ClearAllPoints = function() end,
            SetPoint = function(self, _, _, _, x, y)
                self.x, self.y = x, y
            end,
            Show = function(self) self.shown = true end,
            Hide = function(self) self.shown = false end,
            CreateTexture = function(self)
                local texture = {
                    SetAllPoints = function() end,
                    SetSize = function() end,
                    SetPoint = function() end,
                    SetTexture = function(tex, path) tex.path = path end,
                    SetColorTexture = function() end,
                    SetVertexColor = function(tex, r, g, b)
                        tex.r, tex.g, tex.b = r, g, b
                    end,
                    AddMaskTexture = function(tex, mask) tex.mask = mask end,
                }
                self.texture = texture
                return texture
            end,
            CreateMaskTexture = function()
                return {
                    SetTexture = function(mask, path) mask.path = path end,
                    SetAllPoints = function() end,
                }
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
    local previousLive = JustLevelFilter.LivePlayerSpot
    local liveSpot = { map = 1440, x = 0.5, y = 0.5, wx = 0, wy = 0, continent = 1 }
    -- The settled route pin stays put while the live pin is the one that walks.
    JustLevelFilter.PlayerSpot = function()
        return { map = 1440, x = 0.5, y = 0.5, wx = 0, wy = 0, continent = 1 }
    end
    JustLevelFilter.LivePlayerSpot = function()
        return liveSpot
    end
    local previousWorldMap = WorldMapFrame
    local canvas = {
        GetWidth = function() return 1000 end,
        GetHeight = function() return 800 end,
        GetFrameLevel = function() return 4 end,
    }
    WorldMapFrame = {
        IsShown = function() return true end,
        GetMapID = function() return 1440 end,
        GetCanvas = function() return canvas end,
        ScrollContainer = { Child = canvas },
        HookScript = function() end,
    }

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
    local orange, red, round = false, false, true
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.texture and frame.surface == "minimap" then
            shown = shown + 1
            if not (frame.round and frame.outline and frame.rim and frame.texture.path == "Interface\\CharacterFrame\\TempPortraitAlphaMask" and frame.outline.r == 0.06) then
                round = false
            end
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
    check("lockbox minimap markers are outlined circles", round and shown == 2)
    check("a shore footlocker at skill 70 is orange and a deeper one is red",
        orange and red)
    -- Test yards are 1000 per map, so some Zoram finds sit inside the 12 yard
    -- match. Each uploaded find still has to land on a drawn lock 70 pin.
    local extraFinds = {
        { 0.1372054219245911, 0.2468168139457703 },
        { 0.1238895654678345, 0.2570281028747559 },
        { 0.117209792137146, 0.2586007118225098 },
        { 0.1396135687828064, 0.2569336891174316 },
        { 0.1304914355278015, 0.295568585395813 },
        { 0.1324605941772461, 0.2873328328132629 },
        { 0.1091336011886597, 0.300667405128479 },
        { 0.1190667152404785, 0.3016541004180908 },
        { 0.131397008895874, 0.2616886496543884 },
        { 0.1352739334106445, 0.2954001426696777 },
    }
    local function testYards(ax, ay, bx, by)
        local dx = ((0.5 - ay) - (0.5 - by)) * 1000
        local dy = ((0.5 - ax) - (0.5 - bx)) * 1000
        return math.sqrt(dx * dx + dy * dy)
    end
    local covered, builtinLock, drawnExtra = true, true, 0
    for i = 1, #pins do
        local pin = pins[i]
        if pin.id == 179487 and pin.map == 1440 and (pin.x or 1) < 0.2 then
            drawnExtra = drawnExtra + 1
            if pin.required ~= 70 then
                builtinLock = false
            end
        end
    end
    for n = 1, #extraFinds do
        local hit = false
        for i = 1, #pins do
            local pin = pins[i]
            if pin.id == 179487 and pin.map == 1440 and testYards(extraFinds[n][1], extraFinds[n][2], pin.x, pin.y) <= 12 then
                hit = true
            end
        end
        if not hit then
            covered = false
        end
    end
    check("built-in Zoram shore finds show without a character save",
        covered and builtinLock and drawnExtra > 0 and #pins == 2 + drawnExtra)
    local previousSkillPlayer = JustLevelGuides.Player
    local previousSkillInfo = C_SkillInfo
    JustLevelGuides.Player = previousPlayer
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == 633 then
                return { skillID = 633, name = "Lockpicking", rank = 100, maxRank = 150, modifier = 0, tempPoints = 0 }
            end
        end,
    }
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local shoreYellow, shoreGreen = false, false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179487 then
            shoreYellow = frame.band == "yellow" and frame.texture and frame.texture.r == 1 and frame.texture.g == 1 and frame.texture.b == 0
            shoreGreen = frame.band == "green" or frame.band == "grey"
        end
    end
    check("marker color uses the current skill, not the skill cap",
        shoreYellow and not shoreGreen)
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == 633 then
                return { skillID = 633, name = "Lockpicking", rank = 149, maxRank = 150, modifier = 0, tempPoints = 0 }
            end
        end,
    }
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local shoreWasGreen = false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179487 then
            shoreWasGreen = frame.band == "green"
        end
    end
    C_SkillInfo = {
        GetSkillLineInfoByID = function(id)
            if id == 633 then
                return { skillID = 633, name = "Lockpicking", rank = 150, maxRank = 150, modifier = 0, tempPoints = 0 }
            end
        end,
    }
    local painted = JustLevel.PaintLockboxes()
    local shoreGrey, deeperYellow = false, false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179487 then
            shoreGrey = frame.band == "grey" and frame.texture and frame.texture.r == 0.5 and frame.texture.g == 0.5 and frame.texture.b == 0.5
        end
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179489 then
            deeperYellow = frame.band == "yellow"
        end
    end
    check("a shore footlocker stays green at 149", shoreWasGreen)
    check("skill 150 paints a shore footlocker grey without waiting on the guide",
        painted == true and shoreGrey)
    check("the deeper Zoram footlocker stays yellow at skill 150", deeperYellow)
    C_SkillInfo = previousSkillInfo
    JustLevelGuides.Player = previousSkillPlayer
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local north, northY = false, nil
    for i = 1, #frames do
        if frames[i].shown and frames[i].surface == "minimap" and frames[i].objectId == 179487 then
            -- y 0.49 is north of 0.50 in the test world, so the dot sits above center.
            north = frames[i].y and frames[i].y > 0 and math.abs(frames[i].x or 0) < 0.01
            northY = frames[i].y
        end
    end
    check("a lockbox north of the player sits above the minimap center", north)
    local worldShown, worldPlaced, worldRound = 0, false, true
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "world" then
            worldShown = worldShown + 1
            if not (frame.round and frame.outline and frame.rim) then
                worldRound = false
            end
            if frame.objectId == 179487 and math.abs((frame.mapX or 0) - 0.5) < 0.001 and math.abs((frame.mapY or 0) - 0.49) < 0.001 then
                worldPlaced = math.abs((frame.x or 0) - 500) < 0.01 and math.abs((frame.y or 0) + 392) < 0.01
            end
        end
    end
    local worldLevel = true
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "world" and (not frame.level or frame.level < 2000) then
            worldLevel = false
        end
    end
    check("the open world map shows the same QuestieDB lockboxes",
        worldShown == #JustLevel.LockboxDots() and worldPlaced and worldRound and worldLevel)
    local previousHoverTip = GameTooltip
    local hoverText, hoverShown, hoverOwner = nil, false, nil
    GameTooltip = {
        SetOwner = function(_, owner) hoverOwner = owner end,
        GetOwner = function() return hoverOwner end,
        SetText = function(_, text) hoverText = text end,
        Show = function() hoverShown = true end,
        Hide = function()
            hoverShown = false
            hoverOwner = nil
        end,
        HookScript = function() end,
        HasScript = function() return false end,
    }
    local shoreWorld, minimapHover = nil, false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "world" and frame.objectId == 179487 then
            shoreWorld = frame
        end
        if frame.shown and frame.surface == "minimap" and frame.OnEnter then
            minimapHover = true
        end
    end
    if shoreWorld and shoreWorld.OnEnter then
        shoreWorld.OnEnter(shoreWorld)
    end
    check("hovering a world map lockbox pin shows Waterlogged Footlocker",
        shoreWorld ~= nil and hoverText == "Waterlogged Footlocker" and hoverShown == true)
    check("minimap lockbox pins stay without a hover name", not minimapHover)
    local previousHoverAccess = canaccessvalue
    local previousHoverSecret = issecretvalue
    local unreadName = "Waterlogged Footlocker"
    canaccessvalue = function(value)
        return value ~= unreadName
    end
    issecretvalue = function(value)
        return value == unreadName
    end
    hoverText = nil
    local unreadOk = pcall(function()
        if shoreWorld and shoreWorld.OnEnter then
            shoreWorld.OnEnter(shoreWorld)
        end
    end)
    check("an unreadable lockbox name shows Lockbox on world map hover",
        unreadOk == true and hoverText == "Lockbox")
    canaccessvalue = previousHoverAccess
    issecretvalue = previousHoverSecret
    if shoreWorld and shoreWorld.OnLeave then
        shoreWorld.OnLeave(shoreWorld)
    end
    check("leaving a world map lockbox pin hides the name", hoverShown == false)
    local previousMapShown = WorldMapFrame.IsShown
    WorldMapFrame.IsShown = function() return false end
    local flightPin = { name = "flight location" }
    GameTooltip:SetOwner(flightPin, "ANCHOR_RIGHT")
    GameTooltip:SetText("Sentinel Hill", 1, 1, 1)
    GameTooltip:Show()
    JustLevel.PaintLockboxes()
    check("a flight location tooltip stays while the cursor is over that location",
        hoverShown == true and hoverOwner == flightPin)
    local itemButton = { name = "bag item" }
    GameTooltip:SetOwner(itemButton, "ANCHOR_RIGHT")
    GameTooltip:SetText("Hearthstone", 1, 1, 1)
    GameTooltip:Show()
    JustLevel.PaintLockboxes()
    check("an item tooltip stays while the cursor is over the item",
        hoverShown == true and hoverOwner == itemButton)
    if shoreWorld and shoreWorld.OnEnter then
        shoreWorld.OnEnter(shoreWorld)
    end
    JustLevel.PaintLockboxes()
    check("a lockbox name still hides when the world map closes under that pin",
        hoverShown == false)
    WorldMapFrame.IsShown = previousMapShown
    GameTooltip = previousHoverTip
    local minimapSize, worldSize = true, true
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.width ~= 12 then
            minimapSize = false
        end
        if frame.shown and frame.surface == "world" and frame.width ~= 11.2 then
            worldSize = false
        end
    end
    check("minimap lockbox icons stay 12 while world map icons are about 30% smaller",
        minimapSize and worldSize)
    local foreverCanvas = WorldMapFrame.GetCanvas
    WorldMapFrame.GetCanvas = nil
    WorldMapFrame.ScrollContainer = { Child = canvas }
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local foreverShown = 0
    for i = 1, #frames do
        if frames[i].shown and frames[i].surface == "world" then
            foreverShown = foreverShown + 1
        end
    end
    check("the Forever world map canvas still shows lockbox markers", foreverShown == #JustLevel.LockboxDots())
    WorldMapFrame.GetCanvas = foreverCanvas
    WorldMapFrame.GetMapID = function() return 1414 end
    WorldMapFrame.GetCanvas = nil
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local continentShown = 0
    for i = 1, #frames do
        if frames[i].shown and frames[i].surface == "world" then
            continentShown = continentShown + 1
        end
    end
    check("the continent world map still shows lockboxes from the zone spawns", continentShown == #JustLevel.LockboxDots())
    WorldMapFrame.GetMapID = function() return 1440 end
    WorldMapFrame.GetCanvas = function() return canvas end
    -- Walk 5 yards north. The settled route pin stays at the origin, so a
    -- marker that followed that pin would keep the old offset.
    liveSpot = { map = 1440, x = 0.5, y = 0.495, wx = 5, wy = 0, continent = 1 }
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local moved = false
    for i = 1, #frames do
        if frames[i].shown and frames[i].surface == "minimap" and frames[i].objectId == 179487 then
            moved = northY and frames[i].y and frames[i].y < northY - 1
        end
    end
    check("a lockbox stays on the ground when the player walks", moved)

    local previousTime = time
    local previousGuid = UnitGUID
    local previousChat = DEFAULT_CHAT_FRAME
    local chat = {}
    DEFAULT_CHAT_FRAME = {
        AddMessage = function(_, text)
            chat[#chat + 1] = text
        end,
    }
    local newFindChat = "|cffd4b44aJustLevel|r  A new lockpicking node was added."
    local function newFindChatCount()
        local n = 0
        for i = 1, #chat do
            if chat[i] == newFindChat then
                n = n + 1
            end
        end
        return n
    end
    local now = 10000
    time = function()
        return now
    end
    UnitGUID = function(unit)
        if unit == "player" then
            return "LockboxTester"
        end
    end
    JustLevelDB = {}
    -- Stand on the shore footlocker. Test yards put y 0.49 at 10 yards north.
    liveSpot = { map = 1440, x = 0.5, y = 0.49, wx = 10, wy = 0, continent = 1 }
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local chatBeforeHide = newFindChatCount()
    local hid = JustLevel.NoteLockboxLoot({ id = 179487, name = "Waterlogged Footlocker", now = now })
    check("looting a known lockbox pin does not print a new-node chat line",
        hid == true and newFindChatCount() == chatBeforeHide)
    local shoreShown, deepShown, shoreWorld, deepWorld = false, false, false, false
    local shoreOrange = false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179487 then
            shoreShown = true
            shoreOrange = frame.band == "orange" and frame.texture and frame.texture.r == 1 and frame.texture.g == 0.5
        end
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179489 then
            deepShown = true
        end
        if frame.shown and frame.surface == "world" and frame.objectId == 179487
            and math.abs((frame.mapX or 0) - 0.5) < 0.001 and math.abs((frame.mapY or 0) - 0.49) < 0.001 then
            shoreWorld = true
        end
        if frame.shown and frame.surface == "world" and frame.objectId == 179489 then
            deepWorld = true
        end
    end
    check("looting a lockbox hides that dot on the minimap and the world map",
        hid == true and not shoreShown and not shoreWorld and deepShown and deepWorld)
    now = 10000 + 464
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    shoreShown = false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.objectId == 179487 and frame.surface == "minimap" then
            shoreShown = true
        end
        if frame.shown and frame.surface == "world" and frame.objectId == 179487
            and math.abs((frame.mapX or 0) - 0.5) < 0.001 and math.abs((frame.mapY or 0) - 0.49) < 0.001 then
            shoreShown = true
        end
    end
    check("a looted footlocker stays hidden until shortly before the 8 minute respawn", not shoreShown)
    now = 10000 + 465
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    shoreShown, shoreWorld, shoreOrange = false, false, false
    local roundAgain = true
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.objectId == 179487 then
            if frame.surface == "minimap" then
                shoreShown = true
                shoreOrange = frame.band == "orange" and frame.texture and frame.texture.r == 1 and frame.texture.g == 0.5
            end
            if frame.surface == "world" and math.abs((frame.mapX or 0) - 0.5) < 0.001 and math.abs((frame.mapY or 0) - 0.49) < 0.001 then
                shoreWorld = true
            end
            if not (frame.round and frame.outline and frame.rim) then
                roundAgain = false
            end
        end
    end
    check("the footlocker dot returns 15 seconds before the 8 minute respawn",
        shoreShown and shoreWorld and shoreOrange and roundAgain)

    liveSpot = { map = 1440, x = 0.54, y = 0.54, wx = -40, wy = -40, continent = 1 }
    now = 20000
    local beforeFind = #JustLevel.LockboxDots()
    local found, saved = JustLevel.NoteLockboxLoot({ id = 179487, name = "Waterlogged Footlocker", now = now })
    local record = JustLevelDB.characters and JustLevelDB.characters.LockboxTester
    local finds = record and record.lockboxFinds
    check("a lockbox away from a known pin is saved on that character",
        found == true and saved == true and type(finds) == "table" and #finds == 1
        and finds[1].id == 179487 and finds[1].map == 1440
        and math.abs((finds[1].x or 0) - 0.54) < 0.001)
    check("saving a new lockpicking node prints that it was added",
        newFindChatCount() == 1 and chat[#chat] == newFindChat)
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local afterFind = #JustLevel.LockboxDots()
    check("the saved find joins the QuestieDB pins", afterFind == beforeFind + 1)
    UnitGUID = function(unit)
        if unit == "player" then
            return "OtherLockbox"
        end
    end
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local otherCovered, otherExtra = true, 0
    local otherPins = JustLevel.LockboxDots()
    for i = 1, #otherPins do
        local pin = otherPins[i]
        if pin.id == 179487 and pin.map == 1440 and (pin.x or 1) < 0.2 then
            otherExtra = otherExtra + 1
        end
        if pin.id == 179487 and math.abs((pin.x or 0) - 0.54) < 0.001 then
            otherCovered = false
        end
    end
    for n = 1, #extraFinds do
        local hit = false
        for i = 1, #otherPins do
            local pin = otherPins[i]
            if pin.id == 179487 and pin.map == 1440 and testYards(extraFinds[n][1], extraFinds[n][2], pin.x, pin.y) <= 12 then
                hit = true
            end
        end
        if not hit then
            otherCovered = false
        end
    end
    check("another character does not inherit that lockbox find", #otherPins == afterFind - 1)
    check("another character still sees the built-in Zoram shore finds", otherCovered and otherExtra > 0)
    local knownSpawns = JustLevelData.SpawnsFor
    JustLevelData.SpawnsFor = function(kind, id)
        if id == 179487 then
            return { { map = 1440, x = 0.1372054219245911, y = 0.2468168139457703 } }
        end
        return knownSpawns(kind, id)
    end
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local sameFind = 0
    for i = 1, #JustLevel.LockboxDots() do
        local pin = JustLevel.LockboxDots()[i]
        if pin.id == 179487 and math.abs((pin.x or 0) - 0.1372054219245911) < 0.0000001
            and math.abs((pin.y or 0) - 0.2468168139457703) < 0.0000001 then
            sameFind = sameFind + 1
        end
    end
    check("a built-in find already on a Questie pin is not drawn twice", sameFind == 1)
    JustLevelData.SpawnsFor = knownSpawns
    UnitGUID = function(unit)
        if unit == "player" then
            return "LockboxTester"
        end
    end
    liveSpot = { map = 1440, x = 0.5, y = 0.49, wx = 10, wy = 0, continent = 1 }
    now = 21000
    JustLevel.NoteLockboxLoot({ id = 179487, name = "Waterlogged Footlocker", now = now })
    finds = JustLevelDB.characters.LockboxTester.lockboxFinds
    check("looting a known pin does not save a second copy", type(finds) == "table" and #finds == 1)
    check("re-seeing a saved lockpicking node does not print another new-node line",
        newFindChatCount() == 1)

    JustLevelDB = {}
    -- 20 yards from the shore pin. The old loot match treated this as that pin.
    liveSpot = { map = 1440, x = 0.5, y = 0.47, wx = 30, wy = 0, continent = 1 }
    local chatBeforeNear = newFindChatCount()
    local nearFound, nearSaved = JustLevel.NoteLockboxLoot({ name = "Waterlogged Footlocker", now = 22000 })
    finds = JustLevelDB.characters.LockboxTester.lockboxFinds
    check("a new lockbox beside a known pin is still saved",
        nearFound == true and nearSaved == true and type(finds) == "table" and #finds == 1
        and math.abs((finds[1].y or 0) - 0.47) < 0.001)
    check("a new lockbox beside a known pin prints that a node was added",
        newFindChatCount() == chatBeforeNear + 1 and chat[#chat] == newFindChat)

    JustLevelDB = {}
    liveSpot = { map = 1440, x = 0.54, y = 0.54, wx = -40, wy = -40, continent = 1 }
    local secretFind = "Waterlogged Footlocker"
    canaccessvalue = function(value)
        return value ~= secretFind
    end
    C_TooltipInfo = {
        GetWorldCursor = function()
            return {
                lines = {
                    { leftText = secretFind },
                    { leftText = "Requires Lockpicking (110)" },
                },
            }
        end,
    }
    local chatBeforeSecret = newFindChatCount()
    local secretSaved = JustLevel.NoteLockboxLoot({ now = 23000 })
    finds = JustLevelDB.characters.LockboxTester and JustLevelDB.characters.LockboxTester.lockboxFinds
    check("a secret tooltip name still saves the new lockbox location",
        secretSaved == true and type(finds) == "table" and #finds == 1
        and finds[1].id == 179489 and finds[1].required == 110)
    check("a secret tooltip name still prints when that new node is saved",
        newFindChatCount() == chatBeforeSecret + 1 and chat[#chat] == newFindChat)
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local deepFind = false
    for i = 1, #JustLevel.LockboxDots() do
        local pin = JustLevel.LockboxDots()[i]
        if pin.id == 179489 and math.abs((pin.x or 0) - 0.54) < 0.001 then
            deepFind = pin.required == 110
        end
    end
    check("the saved underwater find is colored from lock 110", deepFind)
    canaccessvalue = nil
    C_TooltipInfo = nil

    JustLevelDB = {}
    liveSpot = { map = 1440, x = 0.54, y = 0.54, wx = -40, wy = -40, continent = 1 }
    local unreadName = "Waterlogged Footlocker"
    canaccessvalue = function(value)
        return value ~= unreadName
    end
    C_TooltipInfo = {
        GetWorldCursor = function()
            return { lines = { { leftText = unreadName } } }
        end,
    }
    now = 24000
    local previousGetTime = GetTime
    local staleAt = ((type(GetTime) == "function" and GetTime()) or 0) + 30
    GetTime = function()
        return staleAt
    end
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local unreadDriver
    for i = 1, #frames do
        if frames[i].OnEvent then
            unreadDriver = frames[i]
        end
    end
    local chatBeforeUnread = newFindChatCount()
    if unreadDriver then
        -- Forever Pick Lock is spell 633. A secret chest name still saves
        -- because this rogue just picked the lock.
        unreadDriver.OnEvent(unreadDriver, "UNIT_SPELLCAST_SUCCEEDED", "player", nil, 633)
        unreadDriver.OnEvent(unreadDriver, "LOOT_OPENED", false, false)
    end
    finds = JustLevelDB.characters.LockboxTester and JustLevelDB.characters.LockboxTester.lockboxFinds
    check("a find with no id and no lock is still saved",
        unreadDriver ~= nil and type(finds) == "table" and #finds == 1
        and finds[1].id == nil and finds[1].required == nil
        and math.abs((finds[1].x or 0) - 0.54) < 0.001)
    check("a secret name with no readable lock still prints when that new node is saved",
        newFindChatCount() == chatBeforeUnread + 1 and chat[#chat] == newFindChat)
    local chatAfterUnread = newFindChatCount()
    liveSpot = { map = 1440, x = 0.54, y = 0.54, wx = -40, wy = -40, continent = 1 }
    if unreadDriver then
        unreadDriver.OnEvent(unreadDriver, "UNIT_SPELLCAST_SUCCEEDED", "player", nil, 633)
    end
    finds = JustLevelDB.characters.LockboxTester and JustLevelDB.characters.LockboxTester.lockboxFinds
    check("re-seeing a saved find with no id does not print another new-node line",
        type(finds) == "table" and #finds == 1 and newFindChatCount() == chatAfterUnread)
    now = 24000 + 464
    liveSpot = { map = 1440, x = 0.54, y = 0.54, wx = -40, wy = -40, continent = 1 }
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local unreadHidden = true
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == nil and frame.band == nil then
            unreadHidden = false
        end
    end
    check("a find saved with no id stays hidden until shortly before the 8 minute respawn", unreadHidden)
    now = 24000 + 465
    liveSpot = { map = 1440, x = 0.54, y = 0.54, wx = -40, wy = -40, continent = 1 }
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local unreadDrawn, unreadGreen = false, false
    for i = 1, #JustLevel.LockboxDots() do
        local pin = JustLevel.LockboxDots()[i]
        if pin.id == nil and math.abs((pin.x or 0) - 0.54) < 0.001 then
            unreadDrawn = pin.required == nil and pin.band ~= "green" and pin.band ~= "yellow"
        end
    end
    local unreadShown = false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == nil and frame.band == nil then
            unreadShown = true
            unreadGreen = frame.texture and frame.texture.g == 0.75
        end
    end
    check("a find saved with no id and no lock is drawn after the chest is opened",
        unreadDrawn and unreadShown and not unreadGreen)
    canaccessvalue = nil
    C_TooltipInfo = nil
    liveSpot = { map = 1440, x = 0.54, y = 0.54, wx = -40, wy = -40, continent = 1 }
    JustLevel.NoteLockboxLoot({
        id = 179487,
        name = "Waterlogged Footlocker",
        required = 70,
        now = now,
    })
    finds = JustLevelDB.characters.LockboxTester and JustLevelDB.characters.LockboxTester.lockboxFinds
    check("filling in a saved find's id does not add a second node",
        type(finds) == "table" and #finds == 1 and finds[1].id == 179487)
    check("updating a saved lockpicking node does not print another new-node line",
        newFindChatCount() == chatAfterUnread)

    JustLevelDB = {}
    -- 20 yards from the shore pin, with no hover and no readable tooltip.
    liveSpot = { map = 1440, x = 0.5, y = 0.47, wx = 30, wy = 0, continent = 1 }
    now = 25000
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local chatBeforeFar = newFindChatCount()
    local farDriver
    for i = 1, #frames do
        if frames[i].OnEvent then
            farDriver = frames[i]
        end
    end
    if farDriver then
        farDriver.OnEvent(farDriver, "UNIT_SPELLCAST_SUCCEEDED", "player", nil, 633)
    end
    local farLoot = farDriver ~= nil
    local shoreHidden = true
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179487 then
            shoreHidden = false
        end
        if frame.shown and frame.surface == "world" and frame.objectId == 179487
            and math.abs((frame.mapX or 0) - 0.5) < 0.001 and math.abs((frame.mapY or 0) - 0.49) < 0.001 then
            shoreHidden = false
        end
    end
    finds = JustLevelDB.characters.LockboxTester and JustLevelDB.characters.LockboxTester.lockboxFinds
    check("looting more than 12 yards from the pin hides that marker without a hover",
        farLoot == true and shoreHidden and (finds == nil or #finds == 0))
    check("hiding a known pin without saving does not print a new-node line",
        newFindChatCount() == chatBeforeFar)
    local chatBeforeSkip = newFindChatCount()
    local skipped = JustLevel.NoteLockboxLoot({ fromItem = true, now = now })
    check("a skipped lockbox save does not print a new-node line",
        skipped == false and newFindChatCount() == chatBeforeSkip)

    -- Corpse loot in the open world, including beside a known pin, is not a
    -- lockbox. Low Plains loot of Iron Ore must not save a node or hide a marker.
    JustLevelDB = {}
    liveSpot = { map = 1440, x = 0.5, y = 0.49, wx = 10, wy = 0, continent = 1 }
    now = 26000
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    C_TooltipInfo = {
        GetWorldCursor = function()
            return {
                lines = {
                    { leftText = "Low Plains Buzzard" },
                    { leftText = "Iron Ore" },
                },
            }
        end,
    }
    local chatBeforeCorpse = newFindChatCount()
    local corpseDriver = farDriver
    if corpseDriver then
        corpseDriver.OnEvent(corpseDriver, "LOOT_OPENED", false, false)
        corpseDriver.OnEvent(corpseDriver, "LOOT_READY")
        corpseDriver.OnEvent(corpseDriver, "LOOT_CLOSED")
    end
    local corpseNote = JustLevel.NoteLockboxLoot({ now = now })
    finds = JustLevelDB.characters and JustLevelDB.characters.LockboxTester
        and JustLevelDB.characters.LockboxTester.lockboxFinds
    local shoreStill, deepStillCorpse = false, false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179487 then
            shoreStill = true
        end
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179489 then
            deepStillCorpse = true
        end
    end
    check("looting a corpse does not save a lockpicking node",
        corpseDriver ~= nil and corpseNote == false and (finds == nil or #finds == 0))
    check("looting a corpse does not print a new lockpicking node line",
        newFindChatCount() == chatBeforeCorpse)
    check("looting a corpse beside a known lockbox leaves that marker up",
        shoreStill and deepStillCorpse)

    liveSpot = { map = 1440, x = 0.54, y = 0.54, wx = -40, wy = -40, continent = 1 }
    local chatBeforeAway = newFindChatCount()
    if corpseDriver then
        corpseDriver.OnEvent(corpseDriver, "LOOT_OPENED", false, false)
    end
    finds = JustLevelDB.characters and JustLevelDB.characters.LockboxTester
        and JustLevelDB.characters.LockboxTester.lockboxFinds
    check("a corpse away from every lockbox pin does not create a saved node",
        (finds == nil or #finds == 0) and newFindChatCount() == chatBeforeAway)

    -- A real new lockbox still saves and prints after that corpse loot.
    C_TooltipInfo = nil
    local chatBeforeReal = newFindChatCount()
    local realFound, realSaved = JustLevel.NoteLockboxLoot({
        id = 179487,
        name = "Waterlogged Footlocker",
        now = now,
    })
    finds = JustLevelDB.characters.LockboxTester and JustLevelDB.characters.LockboxTester.lockboxFinds
    check("a real lockbox still saves a new node and prints that it was added",
        realFound == true and realSaved == true and type(finds) == "table" and #finds == 1
        and finds[1].id == 179487 and newFindChatCount() == chatBeforeReal + 1
        and chat[#chat] == newFindChat)
    C_TooltipInfo = nil
    GetTime = previousGetTime

    time = previousTime
    UnitGUID = previousGuid
    DEFAULT_CHAT_FRAME = previousChat
    JustLevelDB = {}
    liveSpot = { map = 1440, x = 0.5, y = 0.495, wx = 5, wy = 0, continent = 1 }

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

    local laterSteps = {
        { where = "Battered Footlocker", detail = "Pick Battered Footlockers at Angor Fortress, Badlands. They need Lockpicking 150. Shadowforge dwarves there are about 37–39." },
    }
    local kept = JustLevel.SyncLockboxTracking(laterSteps, { guide = "lockpicking" })
    local keptShore = false
    for i = 1, #JustLevel.LockboxDots() do
        if JustLevel.LockboxDots()[i].id == 179487 then
            keptShore = true
        end
    end
    check("lockbox nodes stay up after the Lockpicking guide moves past those chests",
        kept == true and keptShore and #JustLevel.LockboxDots() > 0)
    check("an open Lockpicking guide still draws lockboxes when the step list is empty",
        JustLevel.SyncLockboxTracking({}, { guide = "lockpicking" }) == true
        and #JustLevel.LockboxDots() > 0)

    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    liveSpot = { map = 1440, x = 0.5, y = 0.49, wx = 10, wy = 0, continent = 1 }
    local driver
    for i = 1, #frames do
        if frames[i].OnEvent then
            driver = frames[i]
        end
    end
    local previousAccess = canaccessvalue
    local previousTip = C_TooltipInfo
    local secretName = "Waterlogged Footlocker"
    canaccessvalue = function(value)
        return value ~= secretName
    end
    C_TooltipInfo = {
        GetWorldCursor = function()
            return { lines = { { leftText = secretName } } }
        end,
    }
    local tipOk = pcall(function()
        JustLevel.NoteLockboxLoot({})
    end)
    check("a secret minimap tooltip name does not break lockbox tracking", tipOk == true)
    canaccessvalue = previousAccess
    C_TooltipInfo = previousTip

    JustLevelDB = {}
    now = 30000
    time = function()
        return now
    end
    UnitGUID = function(unit)
        if unit == "player" then
            return "LockboxTester"
        end
    end
    liveSpot = { map = 1440, x = 0.5, y = 0.49, wx = 10, wy = 0, continent = 1 }
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local money = 50
    GetMoney = function()
        return money
    end
    money = 64
    if driver and driver.OnEvent then
        driver.OnEvent(driver, "PLAYER_MONEY")
    end
    local stillUp = false
    for i = 1, #frames do
        if frames[i].shown and frames[i].surface == "minimap" and frames[i].objectId == 179487 then
            stillUp = true
        end
    end
    check("copper alone does not hide a lockbox marker", stillUp)
    if driver and driver.OnEvent then
        driver.OnEvent(driver, "UNIT_SPELLCAST_SUCCEEDED", "player", nil, 633)
        driver.OnEvent(driver, "LOOT_OPENED", false, false)
    end
    local lootedHidden, deepStill = true, false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179487 then
            lootedHidden = false
        end
        if frame.shown and frame.surface == "world" and frame.objectId == 179487
            and math.abs((frame.mapX or 0) - 0.5) < 0.001 and math.abs((frame.mapY or 0) - 0.49) < 0.001 then
            lootedHidden = false
        end
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179489 then
            deepStill = true
        end
    end
    check("opening the chest loot hides that marker on the minimap and the world map",
        driver ~= nil and lootedHidden and deepStill)
    money = 80
    if driver and driver.OnEvent then
        driver.OnEvent(driver, "PLAYER_MONEY")
        driver.OnEvent(driver, "LOOT_CLOSED")
    end
    lootedHidden = true
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179487 then
            lootedHidden = false
        end
        if frame.shown and frame.surface == "world" and frame.objectId == 179487
            and math.abs((frame.mapX or 0) - 0.5) < 0.001 and math.abs((frame.mapY or 0) - 0.49) < 0.001 then
            lootedHidden = false
        end
    end
    check("the copper from that chest leaves the marker hidden", lootedHidden)
    time = previousTime
    UnitGUID = previousGuid
    GetMoney = nil

    local previousGuideTip = GameTooltip
    local previousCursor = C_TooltipInfo
    local previousGuideAccess = canaccessvalue
    local previousSecret = issecretvalue
    local guideSecret = "Secret Footlocker"
    local shownHook
    canaccessvalue = function(value)
        return value ~= guideSecret
    end
    issecretvalue = function(value)
        return value == guideSecret
    end
    C_TooltipInfo = {
        GetWorldCursor = function()
            return { lines = { { leftText = guideSecret } } }
        end,
    }
    GameTooltip = {
        HookScript = function(_, script, fn)
            if script == "OnShow" then
                shownHook = fn
            end
        end,
        HasScript = function()
            return false
        end,
    }
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local guideOk = pcall(function()
        if shownHook then
            shownHook()
        end
        JustLevel.NoteLockboxLoot({})
    end)
    check("a secret lockbox tooltip name does not stop the guide",
        guideOk and shownHook ~= nil)
    canaccessvalue = previousGuideAccess
    issecretvalue = previousSecret
    C_TooltipInfo = previousCursor
    GameTooltip = previousGuideTip

    JustLevelGuides.Player = function()
        return { lockpicking = 100, lockpickingMax = 150 }
    end
    local lockTime = time
    -- The last loot hid this shore chest. Move past that hide so the marker is drawn.
    time = function()
        return 40000
    end
    liveSpot = { map = 1440, x = 0.5, y = 0.49, wx = 10, wy = 0, continent = 1 }
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local shoreDriver
    for i = 1, #frames do
        if frames[i].OnEvent then
            shoreDriver = frames[i]
        end
    end
    C_TooltipInfo = {
        GetWorldCursor = function()
            return {
                guid = "GameObject-0-0-0-0-179487-0000000000",
                lines = {
                    { leftText = "Waterlogged Footlocker" },
                    { leftText = "Lockpicking 1" },
                },
            }
        end,
    }
    if shoreDriver then
        shoreDriver.OnEvent(shoreDriver, "WORLD_CURSOR_TOOLTIP_UPDATE")
    end
    JustLevel.SyncLockboxTracking(steps, { guide = "lockpicking" })
    local shoreStaysYellow = false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179487 then
            shoreStaysYellow = frame.band == "yellow"
        end
    end
    check("a Lockpicking 1 tooltip does not turn a yellow shore footlocker green",
        shoreDriver ~= nil and shoreStaysYellow)
    C_TooltipInfo = nil
    time = lockTime

    local waterName = JustLevelData.ObjectName
    local waterSpawns = JustLevelData.SpawnsFor
    JustLevelData.ObjectName = function(id)
        if id == 179486 or id == 179488 or id == 179490 then
            return "Battered Footlocker"
        end
        return waterName(id)
    end
    JustLevelData.SpawnsFor = function(kind, id)
        if id == 179486 then
            return { { map = 1440, x = 0.52, y = 0.5 } }
        end
        return waterSpawns(kind, id)
    end
    JustLevel.SyncLockboxTracking({
        { where = "Battered Footlocker", detail = "Pick Battered Footlockers." },
    }, { guide = "lockpicking" })
    local batteredRed = false
    for i = 1, #frames do
        local frame = frames[i]
        if frame.shown and frame.surface == "minimap" and frame.objectId == 179486 then
            batteredRed = frame.band == "red"
        end
    end
    local batteredLock = nil
    for i = 1, #JustLevel.LockboxDots() do
        local pin = JustLevel.LockboxDots()[i]
        if pin.id == 179486 then
            batteredLock = pin.required
        end
    end
    check("a Battered Footlocker 179486 needs 110 and is red at skill 100",
        batteredRed and batteredLock == 110)
    JustLevelData.ObjectName = waterName
    JustLevelData.SpawnsFor = waterSpawns
    JustLevelGuides.Player = previousSkillPlayer

    JustLevel.SyncLockboxTracking(steps, { guide = "dynamic" })

    JustLevelDB = previousLockDb
    JustLevelFilter.PlayerSpot = previousSpot
    JustLevelFilter.LivePlayerSpot = previousLive
    WorldMapFrame = previousWorldMap
    JustLevelGuides.Player = previousPlayer
    JustLevelData = previousData
    C_Map = previousMap
    C_Minimap = previousRadius
    Minimap = previousMinimap
    CreateFrame = previousFrame
    Questie = previousQuestie
    QuestieLoader = previousLoader
end
