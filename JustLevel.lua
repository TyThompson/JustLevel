-- JustLevel: one leveling path for WoW Forever.
-- Dynamic scoring uses Questie for the quests and Shortest Path for the travel.

local ADDON = "JustLevel"
local OWNER = "JustLevel"

local DEFAULTS = {
    levelsBelow = 4,
    levelsAbove = 2,
    hideEscorts = false,
    dungeonPickups = false,
    guide = JustLevelGuides.DYNAMIC,
    enabled = true,
}

JustLevel = JustLevel or {}
JustLevel.skip = {}

local routeKey
local questieHooked = false
local refreshWaiting = false

local function copyDefaults()
    JustLevelDB = JustLevelDB or {}
    for key, value in pairs(DEFAULTS) do
        if JustLevelDB[key] == nil then
            JustLevelDB[key] = value
        end
    end
    local below = tonumber(JustLevelDB.levelsBelow) or DEFAULTS.levelsBelow
    local above = tonumber(JustLevelDB.levelsAbove) or DEFAULTS.levelsAbove
    JustLevelDB.levelsBelow = math.max(0, math.min(20, math.floor(below)))
    JustLevelDB.levelsAbove = math.max(0, math.min(20, math.floor(above)))
    local tabs, active = JustLevelGuides.NormalizeTabs(JustLevelDB.tabs, JustLevelDB.guide)
    JustLevelDB.tabs = tabs
    JustLevelDB.guide = active
end

local function say(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cffd4b44aJustLevel|r  " .. text)
end

local function pathApi()
    local api = ShortestPathForever and ShortestPathForever.API
    if type(api) ~= "table" then
        return nil
    end
    if type(api.version) ~= "number" or api.version < 1 or api.version > 2 then
        return nil
    end
    return api
end

local function stepRouteKey(steps)
    local parts = {}
    for i = 1, math.min(#steps, 8) do
        local step = steps[i]
        if step.map and step.x and step.y then
            parts[#parts + 1] = string.format("%s@%d:%.3f:%.3f", step.key or i, step.map, step.x, step.y)
        end
    end
    return table.concat(parts, "|")
end

local function submitRoute(steps)
    local api = pathApi()
    if not api or (InCombatLockdown and InCombatLockdown()) then
        JustLevel.routePending = true
        return
    end
    JustLevel.routePending = false
    if not JustLevelDB.enabled then
        routeKey = ""
        if api.Cancel and api.CurrentStop and api.CurrentStop(OWNER) then
            api.Cancel(OWNER)
        end
        return
    end
    local key = stepRouteKey(steps)
    if key == routeKey then
        return
    end
    routeKey = key
    if key == "" then
        if api.Cancel and api.CurrentStop and api.CurrentStop(OWNER) then
            api.Cancel(OWNER)
        end
        return
    end
    local stops = {}
    for i = 1, math.min(#steps, 8) do
        local step = steps[i]
        if step.map and step.x and step.y then
            stops[#stops + 1] = {
                map = step.map,
                x = step.x,
                y = step.y,
                title = step.routeTitle or step.title,
                kind = step.stopKind,
                questID = step.questId,
                hold = step.hold,
                radius = step.radius,
                npc = step.npcId,
                handins = step.handins,
            }
        end
    end
    if #stops == 0 then
        return
    end
    local accepted
    if api.NavigateRoute then
        accepted = api.NavigateRoute(OWNER, stops)
    elseif api.Navigate then
        local stop = stops[1]
        accepted = api.Navigate(OWNER, stop.map, stop.x, stop.y, stop.title, stop.kind)
    end
    if accepted == false then
        routeKey = nil
        JustLevel.routePending = true
    end
end

function JustLevel.Rebuild()
    if not JustLevelDB then
        return
    end
    if not JustLevelDB.guide then
        JustLevel.steps = {}
        JustLevel.meta = {
            blurb = "Open a guide.",
            guide = nil,
            waiting = false,
            missingPath = false,
        }
        JustLevelUI.Show({}, JustLevel.meta)
        return
    end
    local settings = {
        levelsBelow = JustLevelDB.levelsBelow,
        levelsAbove = JustLevelDB.levelsAbove,
        hideEscorts = JustLevelDB.hideEscorts and true or false,
        dungeonPickups = JustLevelDB.dungeonPickups and true or false,
        guide = JustLevelDB.guide,
        skip = JustLevel.skip,
    }
    local steps, meta = JustLevelData.Build(settings)
    JustLevel.steps = steps
    JustLevel.meta = meta
    JustLevelUI.Show(steps, meta)
    submitRoute(steps)
end

function JustLevel.Refresh()
    if refreshWaiting then
        return
    end
    refreshWaiting = true
    local function run()
        refreshWaiting = false
        JustLevel.Rebuild()
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0.2, run)
    else
        run()
    end
end

local function hookQuestie()
    if questieHooked or not (Questie and Questie.API and Questie.API.RegisterOnReady) then
        return
    end
    questieHooked = true
    Questie.API.RegisterOnReady(function()
        JustLevel.Refresh()
    end)
    if Questie.API.RegisterForQuestUpdates then
        Questie.API.RegisterForQuestUpdates(function()
            JustLevel.Refresh()
        end)
    end
end

local function currentTargets()
    local step = JustLevel.steps and JustLevel.steps[1]
    if not step or not step.targets then
        return nil
    end
    return step.targets
end

local function noteNameplate(unit)
    if not unit or not UnitName or not UnitGUID then
        return
    end
    local name = UnitName(unit)
    local targets = currentTargets()
    if not name or not targets then
        return
    end
    local matched = false
    for i = 1, #targets do
        if targets[i].name == name then
            matched = true
            break
        end
    end
    if not matched then
        return
    end
    local texture
    if Questie and Questie.API and Questie.API.GetQuestObjectiveIconForUnit and Questie.API.isReady then
        texture = Questie.API.GetQuestObjectiveIconForUnit(UnitGUID(unit))
    end
    if texture then
        JustLevelUI.SetTargetIcon(name, texture)
    end
end

local GUIDE_ALIAS = {
    dynamic = JustLevelGuides.DYNAMIC,
    dungeon = JustLevelGuides.DUNGEON,
    dungeons = JustLevelGuides.DUNGEON,
    bag = JustLevelGuides.SLEEPING_BAG,
    sleepingbag = JustLevelGuides.SLEEPING_BAG,
    sleep = JustLevelGuides.SLEEPING_BAG,
    toy = JustLevelGuides.SLEEPING_BAG,
    knapsack = JustLevelGuides.KNAPSACK,
    cortello = JustLevelGuides.KNAPSACK,
    explorer = JustLevelGuides.KNAPSACK,
    discs = JustLevelGuides.DISCS,
    platinum = JustLevelGuides.DISCS,
    thawpelt = JustLevelGuides.DISCS,
    demon = JustLevelGuides.DEMON,
    rakhlik = JustLevelGuides.DEMON,
    sack = JustLevelGuides.DEMON,
    redbag = JustLevelGuides.RED_BAG,
    red = JustLevelGuides.RED_BAG,
    post = JustLevelGuides.POST,
    hyjal = JustLevelGuides.POST,
    satchel = JustLevelGuides.POST,
}

local function setGuide(id)
    local guide = JustLevelGuides.ById(id)
    if type(id) ~= "string" or guide.id ~= id then
        id = JustLevelGuides.DYNAMIC
    end
    local tabs = JustLevelDB.tabs
    if type(tabs) ~= "table" then
        tabs = {}
        JustLevelDB.tabs = tabs
    end
    local seen = false
    for i = 1, #tabs do
        if tabs[i] == id then
            seen = true
            break
        end
    end
    if not seen then
        tabs[#tabs + 1] = id
    end
    JustLevelDB.guide = id
    routeKey = nil
    if JustLevelUI.RefreshChrome then
        JustLevelUI.RefreshChrome()
    end
    JustLevel.Refresh()
end

function JustLevel.Slash(text)
    text = (text or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    local command, rest = text:match("^(%S+)%s*(.*)$")
    command = command or ""
    if command == "" then
        JustLevelUI.Toggle()
        return
    end
    if command == "options" or command == "config" then
        JustLevelUI.OpenOptions()
        return
    end
    if GUIDE_ALIAS[command] then
        setGuide(GUIDE_ALIAS[command])
        return
    end
    if command == "prof" or command == "profession" or command == "professions" then
        setGuide(JustLevelGuides.PROFESSIONS)
        return
    end
    if command == "class" then
        local player = JustLevelGuides.Player()
        local done = {}
        if JustLevelGuides.CLASS then
            for i = 1, #JustLevelGuides.CLASS do
                local chain = JustLevelGuides.CLASS[i]
                local quests = JustLevelGuides.Matches(chain, player) and chain.quests
                if quests then
                    for q = 1, #quests do
                        local ids = quests[q].ids or { quests[q].id }
                        for n = 1, #ids do
                            local questId = ids[n]
                            if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
                                local ok, result = pcall(C_QuestLog.IsQuestFlaggedCompleted, questId)
                                if ok and result then
                                    done[questId] = true
                                end
                            elseif IsQuestFlaggedCompleted and IsQuestFlaggedCompleted(questId) then
                                done[questId] = true
                            end
                        end
                    end
                end
            end
        end
        local id = JustLevelGuides.NextClass(player, done)
        if not id then
            say("No class quests left for this character.")
            return
        end
        setGuide(id)
        return
    end
    if command == "below" or command == "above" then
        local value = tonumber(rest)
        if not value then
            say("Use /jl " .. command .. " 0-20.")
            return
        end
        value = math.max(0, math.min(20, math.floor(value)))
        if command == "below" then
            JustLevelDB.levelsBelow = value
        else
            JustLevelDB.levelsAbove = value
        end
        routeKey = nil
        JustLevel.Refresh()
        say(command .. " is " .. value .. ".")
        return
    end
    if command == "escort" then
        JustLevelDB.hideEscorts = not JustLevelDB.hideEscorts
        routeKey = nil
        JustLevel.Refresh()
        say(JustLevelDB.hideEscorts and "Escort quests are hidden." or "Escort quests are included.")
        return
    end
    if command == "dungeonpickups" then
        JustLevelDB.dungeonPickups = not JustLevelDB.dungeonPickups
        routeKey = nil
        JustLevel.Refresh()
        say(JustLevelDB.dungeonPickups and "Dungeon pickups are in the dynamic route." or "Dungeon pickups are out of the dynamic route.")
        return
    end
    local named = JustLevelGuides.Find(text) or JustLevelGuides.Find(command)
    if named then
        setGuide(named.id)
        return
    end
    say("/jl toggles the pane. /jl options opens the filters.")
    say("/jl dynamic, /jl dungeon, /jl bag, /jl prof, and /jl class switch guides. /jl <dungeon> opens that dungeon.")
    say("/jl knapsack, /jl discs, /jl demon, /jl redbag, and /jl post are the Extra bag chains.")
    say("/jl below N and /jl above N set the level window. /jl escort toggles escorts.")
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("QUEST_LOG_UPDATE")
frame:RegisterEvent("QUEST_ACCEPTED")
frame:RegisterEvent("QUEST_REMOVED")
frame:RegisterEvent("QUEST_TURNED_IN")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:RegisterEvent("PLAYER_LEVEL_UP")
frame:RegisterEvent("SKILL_LINES_CHANGED")
frame:RegisterEvent("BAG_UPDATE_DELAYED")
frame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then
            copyDefaults()
            JustLevelUI.Init(JustLevelDB, {
                onGuide = setGuide,
                onSkip = function(step)
                    if step and step.key then
                        JustLevel.skip[step.key] = true
                        routeKey = nil
                        JustLevel.Refresh()
                    end
                end,
                onChanged = function()
                    routeKey = nil
                    JustLevel.Refresh()
                end,
            })
        elseif arg1 == "Questie" then
            hookQuestie()
            JustLevel.Refresh()
        end
        return
    end
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        copyDefaults()
        hookQuestie()
        JustLevel.Refresh()
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then
        if JustLevelUI.PaneVisibilityPending() then
            JustLevelUI.ApplyPaneVisibility()
        end
        if JustLevelUI.SecurePending() then
            JustLevelUI.ApplySecure()
        end
        if JustLevel.routePending then
            routeKey = nil
            submitRoute(JustLevel.steps or {})
        end
        return
    end
    if event == "NAME_PLATE_UNIT_ADDED" then
        noteNameplate(arg1)
        return
    end
    if event == "PLAYER_TARGET_CHANGED" then
        JustLevelUI.RefreshTargetState()
        return
    end
    if event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_LEVEL_UP" then
        routeKey = nil
    end
    JustLevel.Refresh()
end)

SLASH_JUSTLEVEL1 = "/jl"
SLASH_JUSTLEVEL2 = "/justlevel"
SlashCmdList.JUSTLEVEL = function(text)
    JustLevel.Slash(text)
end
