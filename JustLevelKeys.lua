-- Instance key chains. Same quest shape as Attune and class guides: ClassChain
-- walks every unfinished quest, and the pane keeps the first eight steps.
-- Each chain is a file in Keys/. Drop-only keys use a sentinel quest id so the
-- kill step still routes; owning the key item finishes the card.

JustLevelKeys = JustLevelKeys or {}
JustLevelGuides = JustLevelGuides or {}
JustLevelGuides.LIST = JustLevelGuides.LIST or {}

-- Blackrock Mountain balcony. BRD and Blackrock Spire steps meet here.
local BRM_MAP, BRM_X, BRM_Y = 1428, 0.264, 0.246

function JustLevelKeys.Pin(map, x, y, where, npcId, fac)
    return { map = map, x = x, y = y, where = where, npcId = npcId, fac = fac }
end

function JustLevelKeys.Step(kind, map, x, y, where, detail, npcId)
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

function JustLevelKeys.Quest(id, name, level, starts, ends, objectives, extra)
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

function JustLevelKeys.Mountain(kind, where, detail, npcId)
    return JustLevelKeys.Step(kind, BRM_MAP, BRM_X, BRM_Y, where, detail, npcId)
end

-- A drop guide with no real quest. ClassChain still walks the objectives.
function JustLevelKeys.Drop(itemId, name, level, objectives, extra)
    local row = JustLevelKeys.Quest(-itemId, name, level, nil, nil, objectives, extra)
    return row
end

function JustLevelKeys.Define(guide)
    if type(guide) ~= "table" or type(guide.id) ~= "string" or guide.id == "" then
        error("JustLevel key guide is missing an id")
    end
    guide.group = "Keys"
    guide.key = true
    JustLevelGuides.LIST[#JustLevelGuides.LIST + 1] = guide
end
