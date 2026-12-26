-- Attunement chains. Same quest shape as a class chain: ClassChain walks every
-- unfinished quest, and the pane keeps the first eight steps.
-- Each chain is a file in Attunements/. Onyxia carries the Drakefire Amulet icon
-- and item id for its guide card, and ends when that amulet is earned. Molten
-- Core ends at Attunement to the Core. Naxxramas ends at The Dread Citadel.
-- Extra/, Class/, Transmogs/, and Legendary/ may reuse Pin/Step/Quest/Define
-- for ClassChain cards that are not raid attunes.

JustLevelAttune = JustLevelAttune or {}
JustLevelGuides = JustLevelGuides or {}
JustLevelGuides.LIST = JustLevelGuides.LIST or {}

-- Blackrock Mountain balcony. Lothos and the dungeon steps of both chains meet here.
local BRM_MAP, BRM_X, BRM_Y = 1428, 0.264, 0.246

function JustLevelAttune.Pin(map, x, y, where, npcId, fac)
    return { map = map, x = x, y = y, where = where, npcId = npcId, fac = fac }
end

function JustLevelAttune.Step(kind, map, x, y, where, detail, npcId)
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

function JustLevelAttune.Quest(id, name, level, starts, ends, objectives, extra)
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

function JustLevelAttune.Mountain(kind, where, detail)
    return JustLevelAttune.Step(kind, BRM_MAP, BRM_X, BRM_Y, where, detail)
end

function JustLevelAttune.Define(guide)
    if type(guide) ~= "table" or type(guide.id) ~= "string" or guide.id == "" then
        error("JustLevel attune guide is missing an id")
    end
    if type(guide.group) ~= "string" or guide.group == "" then
        guide.group = "Attunements"
    end
    if guide.group == "Attunements" then
        guide.attune = true
    end
    JustLevelGuides.LIST[#JustLevelGuides.LIST + 1] = guide
end
