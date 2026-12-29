-- Reputation chains. Same quest shape as Keys and Attunements: ClassChain walks
-- every unfinished quest. On these cards a step you can do now comes before a
-- step that still waits, and the nearer current step comes first. A repeatable
-- turn-in waits until the unique quests that are open now are done.
-- Each chain is a file in Reputations/.

JustLevelReps = JustLevelReps or {}
JustLevelGuides = JustLevelGuides or {}
JustLevelGuides.LIST = JustLevelGuides.LIST or {}

function JustLevelReps.Pin(map, x, y, where, npcId, fac)
    return { map = map, x = x, y = y, where = where, npcId = npcId, fac = fac }
end

function JustLevelReps.Step(kind, map, x, y, where, detail, npcId)
    return {
        kind = kind,
        map = map,
        x = x,
        y = y,
        where = where,
        detail = detail,
        npcId = npcId,
    }
end

function JustLevelReps.Quest(id, name, level, starts, ends, objectives, extra)
    local row = {
        id = id,
        name = name,
        level = level,
        questLevel = level,
        starts = starts,
        ends = ends,
        objectives = objectives,
    }
    if extra then
        for key, value in pairs(extra) do
            row[key] = value
        end
    end
    return row
end

function JustLevelReps.Define(guide)
    if type(guide) ~= "table" or type(guide.id) ~= "string" or guide.id == "" then
        error("JustLevel reputation guide is missing an id")
    end
    guide.group = "Reputations"
    guide.reputation = true
    JustLevelGuides.LIST[#JustLevelGuides.LIST + 1] = guide
end

-- Same watch the Reputation window sets with Show as Experience Bar.
-- A faction the client does not list for this character stays off the bar.
local function factionListed(factionId)
    if type(factionId) ~= "number" or factionId <= 0 then
        return false
    end
    if not (C_Reputation and C_Reputation.GetFactionDataByID) then
        return false
    end
    local ok, data = pcall(C_Reputation.GetFactionDataByID, factionId)
    if not ok or type(data) ~= "table" then
        return false
    end
    if type(data.factionID) == "number" and data.factionID ~= factionId then
        return false
    end
    return true
end

function JustLevelReps.ShowAsExperienceBar(factionId)
    if not factionListed(factionId) then
        return false
    end
    if not (C_Reputation and C_Reputation.SetWatchedFactionByID) then
        return false
    end
    local ok = pcall(C_Reputation.SetWatchedFactionByID, factionId)
    if not ok then
        return false
    end
    -- Do not call StatusTrackingBarManager:UpdateBarsShown. It would write
    -- the manager's shownBarIndices under JustLevel taint. Blizzard refreshes
    -- the bars itself on the client events that follow.
    return true
end

-- Opening a reputation guide picks that faction on the experience bar.
-- Other guides leave the bar alone. A missing or other-faction list entry
-- leaves the bar alone and does not error.
function JustLevelReps.ShowGuideBar(guide, player)
    if type(guide) ~= "table" or not guide.reputation then
        return false
    end
    if type(guide.faction) == "string" and guide.faction ~= "" then
        if player == nil and JustLevelGuides.Player then
            player = JustLevelGuides.Player()
        end
        if type(player) == "table" and type(player.faction) == "string" and player.faction ~= guide.faction then
            return false
        end
    end
    return JustLevelReps.ShowAsExperienceBar(guide.factionId)
end
