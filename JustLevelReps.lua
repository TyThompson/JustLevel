-- Reputation chains. Same quest shape as Keys and Attunements: ClassChain walks
-- every unfinished quest. On these cards it picks up and finishes the open
-- quests before the turn-ins, and it holds a repeatable turn-in until the
-- unique quests that are open now are done.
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
