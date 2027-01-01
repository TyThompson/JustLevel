-- Automatic party and raid quest share. Options stores autoShare, and it
-- starts off. When it is off this scan shares nothing. Quest menu Share and
-- the dungeon Share button stay a separate click. When it is on, the quest
-- log has to say the quest is pushable. Leveling shares a quest only when
-- you are standing within 50 yards of that quest's current objective or its
-- turn-in, and only outside an instance. An open dungeon guide shares only
-- that guide's own quests, even when they are farther away, including while
-- the party is inside that instance, and leaves other dungeon guides and
-- the rest of the log unshared. A grouped member counts as nearby inside 10
-- yards, because Forever still rejects a share that is too far and does not
-- publish that distance. Each quest is offered once to each nearby member
-- who lacks it. A missing pin does not share. Quest filters do not gate
-- this scan.

JustLevel = JustLevel or {}

local function secureShare(fn, ...)
    if JustLevelUI and type(JustLevelUI.SecureCall) == "function" then
        return JustLevelUI.SecureCall(fn, ...)
    end
    if type(fn) ~= "function" then
        return false
    end
    local ok = pcall(fn, ...)
    return ok and true or false
end

function JustLevel.PartyShareState()
    local state = JustLevel._partyShare
    if type(state) ~= "table" then
        state = { tried = {}, nextAt = 0 }
        JustLevel._partyShare = state
    end
    if type(state.tried) ~= "table" then
        state.tried = {}
    end
    return state
end

local function partyShareGrouped()
    if type(IsInGroup) == "function" then
        local ok, grouped = pcall(IsInGroup)
        if ok then
            return grouped and true or false
        end
    end
    if type(IsInRaid) == "function" then
        local ok, raid = pcall(IsInRaid)
        if ok and raid then
            return true
        end
    end
    if type(GetNumSubgroupMembers) == "function" then
        local ok, count = pcall(GetNumSubgroupMembers)
        if ok and type(count) == "number" and count > 0 then
            return true
        end
    end
    return false
end

local function partyShareInCombat()
    if type(InCombatLockdown) == "function" then
        local ok, locked = pcall(InCombatLockdown)
        if ok and locked then
            return true
        end
    end
    if type(UnitAffectingCombat) == "function" then
        local ok, fighting = pcall(UnitAffectingCombat, "player")
        if ok and fighting then
            return true
        end
    end
    return false
end

local function partyShareInInstance()
    if type(IsInInstance) == "function" then
        local ok, inside = pcall(IsInInstance)
        if ok and inside then
            return true
        end
    end
    if type(GetInstanceInfo) == "function" then
        local ok, _, kind = pcall(GetInstanceInfo)
        if ok and type(kind) == "string" and kind ~= "" and kind ~= "none" then
            return true
        end
    end
    return false
end

local function partyShareUnits()
    local units = {}
    local raid = false
    if type(IsInRaid) == "function" then
        local ok, inRaid = pcall(IsInRaid)
        raid = ok and inRaid and true or false
    end
    if raid then
        local count = 0
        if type(GetNumGroupMembers) == "function" then
            local ok, value = pcall(GetNumGroupMembers)
            if ok and type(value) == "number" then
                count = value
            end
        end
        for i = 1, count do
            local unit = "raid" .. i
            local selfUnit = false
            if type(UnitIsUnit) == "function" then
                local ok, same = pcall(UnitIsUnit, unit, "player")
                selfUnit = ok and same and true or false
            end
            if not selfUnit then
                units[#units + 1] = unit
            end
        end
        return units
    end
    local count = 4
    if type(GetNumSubgroupMembers) == "function" then
        local ok, value = pcall(GetNumSubgroupMembers)
        if ok and type(value) == "number" then
            count = value
        end
    end
    for i = 1, count do
        units[#units + 1] = "party" .. i
    end
    return units
end

local function partyShareReadable(value)
    if JustLevel.DungeonShareReadableText then
        return JustLevel.DungeonShareReadableText(value)
    end
    if type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

local function partyShareMemberKey(unit)
    local guid
    if type(UnitGUID) == "function" then
        local ok, value = pcall(UnitGUID, unit)
        if ok then
            guid = partyShareReadable(value)
        end
    end
    local name
    if type(UnitName) == "function" then
        local ok, value = pcall(UnitName, unit)
        if ok then
            name = partyShareReadable(value)
        end
    end
    return JustLevelFilter.PartyShareMemberKey(guid, name)
end

local function partyShareNearby(unit)
    if type(UnitDistanceSquared) ~= "function" then
        return false
    end
    local ok, distanceSquared, checked = pcall(UnitDistanceSquared, unit)
    if not ok then
        return false
    end
    return JustLevelFilter.PartyShareNearby(distanceSquared, checked)
end

local function partyShareLacksQuest(unit, questId)
    if not (C_QuestLog and type(C_QuestLog.IsUnitOnQuest) == "function") then
        return false
    end
    local ok, onQuest = pcall(C_QuestLog.IsUnitOnQuest, unit, questId)
    if not ok then
        return false
    end
    return not onQuest
end

local function partyShareLogIndex(questId)
    if C_QuestLog and type(C_QuestLog.GetLogIndexForQuestID) == "function" then
        local ok, index = pcall(C_QuestLog.GetLogIndexForQuestID, questId)
        index = ok and tonumber(index) or nil
        if index and index > 0 then
            return index
        end
    end
    return nil
end

-- The quest log's own pushable answer. GetQuestLogPushable reads the selected
-- row. IsPushableQuest is the Forever Share button's check when that classic
-- reader is missing.
function JustLevel.PartyShareLogPushable(questId)
    questId = tonumber(questId)
    if not questId then
        return false
    end
    local index = partyShareLogIndex(questId)
    if type(GetQuestLogPushable) == "function" and type(SelectQuestLogEntry) == "function" and index then
        local previous
        if type(GetQuestLogSelection) == "function" then
            local ok, value = pcall(GetQuestLogSelection)
            if ok then
                previous = tonumber(value)
            end
        end
        secureShare(SelectQuestLogEntry, index)
        local ok, pushable = pcall(GetQuestLogPushable)
        if type(previous) == "number" and previous > 0 and previous ~= index then
            secureShare(SelectQuestLogEntry, previous)
        end
        return ok and pushable and true or false
    end
    if C_QuestLog and type(C_QuestLog.IsPushableQuest) == "function" then
        local ok, pushable = pcall(C_QuestLog.IsPushableQuest, questId)
        return ok and pushable and true or false
    end
    return false
end

-- Local chat line for the party quest that just went out. Same wording as
-- dungeon Share. The player's own chat frame shows it. Party, raid, and
-- instance chat stay unused.
local function partySharePrint(questId)
    local link = JustLevel.QuestCompleteLink and JustLevel.QuestCompleteLink(questId)
    if type(link) ~= "string" or link == "" then
        return false
    end
    if not (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage) then
        return false
    end
    DEFAULT_CHAT_FRAME:AddMessage("Sharing " .. link)
    return true
end

-- QuestLogPushQuest is the client share call. Forever's own Share button
-- looks up the log index and calls it. SecureCall keeps that call off
-- Blizzard quest-frame Lua.
local function partySharePush(questId)
    local index = partyShareLogIndex(questId)
    if type(index) ~= "number" or index < 1 or type(QuestLogPushQuest) ~= "function" then
        return false
    end
    local previous
    if type(GetQuestLogSelection) == "function" then
        local ok, value = pcall(GetQuestLogSelection)
        if ok then
            previous = tonumber(value)
        end
    end
    if type(SelectQuestLogEntry) == "function" then
        secureShare(SelectQuestLogEntry, index)
    end
    local pushed = secureShare(QuestLogPushQuest, index)
    if type(previous) == "number" and previous > 0 and previous ~= index and type(SelectQuestLogEntry) == "function" then
        secureShare(SelectQuestLogEntry, previous)
    end
    return pushed
end

-- Live pin, so walking onto an objective counts before the stable spot
-- catches up. World yards come from the same map pins as the route.
local function partySharePlayerSpot()
    if JustLevelFilter.LivePlayerSpot then
        local live = JustLevelFilter.LivePlayerSpot()
        if type(live) == "table" and live.map then
            return live
        end
    end
    if JustLevelFilter.PlayerSpot then
        return JustLevelFilter.PlayerSpot()
    end
    return nil
end

-- Nearest world-yard distance from the player to this quest's current
-- objective or turn-in. Nil when the pin or the player cannot be placed.
local function partyShareQuestYards(questId)
    if not (JustLevelData and type(JustLevelData.PartyShareQuestPlaces) == "function") then
        return nil
    end
    if not (JustLevelTravel and type(JustLevelTravel.Yards) == "function") then
        return nil
    end
    local player = partySharePlayerSpot()
    if type(player) ~= "table" then
        return nil
    end
    local places = JustLevelData.PartyShareQuestPlaces(questId)
    if type(places) ~= "table" then
        return nil
    end
    local best
    for i = 1, #places do
        local yards = JustLevelTravel.Yards(player, places[i])
        if type(yards) == "number" and yards >= 0 and (not best or yards < best) then
            best = yards
        end
    end
    return best
end

-- An open dungeon guide is the one DungeonById matches. Leveling and the
-- other non-dungeon guides stay on the 50 yard pin.
local function partyShareDungeonOpen()
    local guide = JustLevelDB and JustLevelDB.guide
    return JustLevelGuides and type(JustLevelGuides.DungeonById) == "function"
        and JustLevelGuides.DungeonById(guide) and true or false
end

-- Leveling uses every log id and then the 50 yard pin. An open dungeon
-- guide uses only that guide's quests and skips the pin check.
local function partyShareQuestIds()
    local guide = JustLevelDB and JustLevelDB.guide
    if partyShareDungeonOpen() then
        if JustLevel.DungeonShareLogIds then
            return JustLevel.DungeonShareLogIds(guide) or {}, true
        end
        return {}, true
    end
    local ids = JustLevel.QuestCompleteLogIds and JustLevel.QuestCompleteLogIds() or {}
    return ids, false
end

-- Share one pushable quest to nearby grouped members who lack it. Leveling
-- offers only a quest you are standing at, and only outside an instance.
-- A dungeon guide offers only that guide's quests, including inside that
-- instance. Each quest is offered once to each of those members.
-- After a share goes out, a local chat line names that quest, the same way
-- dungeon Share does. A later scan may share a different quest, or the same
-- quest to a member who was not nearby yet.
-- The scan does not push the same quest to the same member again.
function JustLevel.AutoSharePartyQuests()
    if not (JustLevelDB and JustLevelDB.autoShare == true) then
        return 0
    end
    if not JustLevelFilter.PartyShareCanRun(partyShareGrouped(), partyShareInCombat(), partyShareInInstance(), partyShareDungeonOpen()) then
        return 0
    end
    local state = JustLevel.PartyShareState()
    local now = 0
    if type(GetTime) == "function" then
        local ok, value = pcall(GetTime)
        if ok and type(value) == "number" then
            now = value
        end
    end
    if now > 0 and type(state.nextAt) == "number" and now < state.nextAt then
        return 0
    end
    local units = partyShareUnits()
    local ids, dungeonOpen = partyShareQuestIds()
    for i = 1, #ids do
        local questId = ids[i]
        local nearEnough = not JustLevelFilter.PartyShareNeedsQuestNear(dungeonOpen)
            or JustLevelFilter.PartyShareQuestNear(partyShareQuestYards(questId))
        if JustLevel.PartyShareLogPushable(questId) and nearEnough then
            local waiting = {}
            for u = 1, #units do
                local unit = units[u]
                local exists = true
                if type(UnitExists) == "function" then
                    local ok, value = pcall(UnitExists, unit)
                    exists = ok and value and true or false
                end
                if exists and partyShareNearby(unit) and partyShareLacksQuest(unit, questId) then
                    local key = partyShareMemberKey(unit)
                    if key and not JustLevelFilter.PartyShareAlreadyTried(state.tried, questId, key) then
                        waiting[#waiting + 1] = key
                    end
                end
            end
            if #waiting > 0 then
                local pushed = partySharePush(questId)
                for w = 1, #waiting do
                    JustLevelFilter.PartyShareMarkTried(state.tried, questId, waiting[w])
                end
                if pushed then
                    partySharePrint(questId)
                    if now > 0 then
                        state.nextAt = now + 2
                    end
                    return 1
                end
            end
        end
    end
    return 0
end

-- Walking into share range does not fire a quest event. The scan looks, and
-- the once-per-member ledger keeps that look from pushing the same share again.
function JustLevel.WatchPartyQuestShare()
    if JustLevel._partyShareWatching then
        return false
    end
    JustLevel._partyShareWatching = true
    local function scan()
        if JustLevel.AutoSharePartyQuests then
            JustLevel.AutoSharePartyQuests()
        end
    end
    if C_Timer and type(C_Timer.NewTicker) == "function" then
        C_Timer.NewTicker(1, scan)
        return true
    end
    if C_Timer and type(C_Timer.After) == "function" then
        local function again()
            scan()
            C_Timer.After(1, again)
        end
        C_Timer.After(1, again)
        return true
    end
    return false
end
