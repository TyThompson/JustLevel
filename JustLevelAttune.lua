-- Attunement chains. Same quest shape as a class chain: ClassChain walks every
-- unfinished quest, and the pane keeps the first eight steps.
-- Onyxia ends when the Drakefire Amulet is earned. Molten Core ends at
-- Attunement to the Core. Questie treats 7487 as a duplicate of 7848.

JustLevelGuides = JustLevelGuides or {}
JustLevelGuides.LIST = JustLevelGuides.LIST or {}

local function pin(map, x, y, where, npcId, fac)
    return { map = map, x = x, y = y, where = where, npcId = npcId, fac = fac }
end

local function step(kind, map, x, y, where, detail, npcId)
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

local function quest(id, name, level, starts, ends, objectives, extra)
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

local function publish(guide)
    guide.group = "Attune"
    guide.attune = true
    JustLevelGuides.LIST[#JustLevelGuides.LIST + 1] = guide
end

local A = "A"
local H = "H"

local HELENDIS = pin(1428, 0.858, 0.690, "Helendis Riverhorn", 9562, A)
local MAXWELL = pin(1428, 0.847, 0.690, "Marshal Maxwell", 9560, A)
local RAGGED = pin(1428, 0.650, 0.236, "Ragged John", 9563, A)
local SOLOMON = pin(1433, 0.249, 0.445, "Magistrate Solomon", 344, A)
local BOLVAR = pin(1453, 0.802, 0.383, "Highlord Bolvar Fordragon", 1748, A)
local ROWE = pin(1453, 0.712, 0.890, "Squire Rowe", nil, A)
local WINDSOR_GATE = pin(1453, 0.736, 0.911, "Marshal Windsor", nil, A)
local HALEH = pin(1452, 0.545, 0.512, "Haleh", 10929, A)
local WINDSOR = pin(1428, 0.264, 0.246, "Marshal Windsor", nil, A)

local GORETOOTH = pin(1418, 0.058, 0.475, "Warlord Goretooth", 9077, H)
local THRALL = pin(1454, 0.317, 0.378, "Thrall", 4949, H)
local EITRIGG = pin(1454, 0.342, 0.390, "Eitrigg", 3144, H)
local REXXAR = pin(1444, 0.464, 0.182, "Rexxar", 10182, H)
local MYRANDA = pin(1422, 0.508, 0.778, "Myranda the Hag", 11872, H)
local EMBERSTRIFE = pin(1445, 0.567, 0.877, "Emberstrife", 10321, H)

local LOTHOS = pin(1428, 0.264, 0.246, "Lothos Riftwaker", 14387)

local BRM_X, BRM_Y = 0.264, 0.246

local function mountain(kind, where, detail)
    return step(kind, 1428, BRM_X, BRM_Y, where, detail)
end

publish({
    id = "onyxia-alliance",
    name = "Onyxia",
    blurb = "Level 48 · Alliance · Drakefire Amulet",
    search = "Onyxia Drakefire Amulet attune key Blackrock",
    aliases = { "onyxia", "ony" },
    faction = "Alliance",
    level = 48,
    quests = {
        quest(4182, "Dragonkin Menace", 54, HELENDIS, HELENDIS, {
            step("kill", 1428, 0.854, 0.272, "Black Dragonspawn",
                "Kill 15 Black Broodlings, 10 Black Dragonspawn, 4 Black Wyrmkin, and a Black Drake."),
        }),
        quest(4183, "The True Masters", 54, HELENDIS, SOLOMON, nil, {
            note = "Bring Helendis's letter to Magistrate Solomon in Lakeshire.",
        }),
        quest(4184, "The True Masters", 54, SOLOMON, BOLVAR, nil, {
            note = "Bring Solomon's plea to Highlord Bolvar Fordragon in Stormwind Keep.",
        }),
        quest(4185, "The True Masters", 54, BOLVAR, BOLVAR, {
            step("talk", 1453, 0.802, 0.383, "Lady Katrana Prestor",
                "Speak with Lady Katrana Prestor beside Bolvar, then return to him.", 1749),
        }),
        quest(4186, "The True Masters", 54, BOLVAR, SOLOMON, nil, {
            note = "Bring Bolvar's decree to Magistrate Solomon.",
        }),
        quest(4223, "The True Masters", 54, SOLOMON, MAXWELL, nil, {
            note = "Speak with Marshal Maxwell at Morgan's Vigil.",
        }),
        quest(4224, "The True Masters", 54, MAXWELL, MAXWELL, {
            step("talk", 1428, 0.650, 0.236, "Ragged John",
                "Hear Ragged John's story, then return to Marshal Maxwell.", 9563),
        }),
        quest(4241, "Marshal Windsor", 54, MAXWELL, WINDSOR, {
            mountain("explore", "Marshal Windsor",
                "Find Marshal Windsor in the Blackrock Depths Detention Block."),
        }),
        quest(4242, "Abandoned Hope", 54, WINDSOR, MAXWELL, nil, {
            note = "Bring Windsor's news back to Marshal Maxwell.",
        }),
        quest(4264, "A Crumpled Up Note", 58, nil, WINDSOR, {
            mountain("item", "Marshal Windsor",
                "Loot the Crumpled Note in Blackrock Depths and bring it to Marshal Windsor."),
        }),
        quest(4282, "A Shred of Hope", 58, WINDSOR, WINDSOR, {
            mountain("kill", "General Angerforge",
                "Recover Windsor's lost information from General Angerforge and Golem Lord Argelmach, then return to him."),
        }),
        quest(4322, "Jail Break!", 58, WINDSOR, MAXWELL, {
            mountain("escort", "Marshal Windsor",
                "Escort Marshal Windsor out of Blackrock Depths, then speak with Marshal Maxwell."),
        }),
        quest(6402, "Stormwind Rendezvous", 60, MAXWELL, WINDSOR_GATE, {
            step("talk", 1453, 0.712, 0.890, "Squire Rowe",
                "Speak with Squire Rowe at the gates of Stormwind. Marshal Windsor meets you there."),
        }),
        quest(6403, "The Great Masquerade", 60, WINDSOR_GATE, BOLVAR, {
            step("escort", 1453, 0.736, 0.911, "Marshal Windsor",
                "Escort Marshal Windsor from the gates to Stormwind Keep, then speak with Bolvar."),
        }),
        quest(6501, "The Dragon's Eye", 60, BOLVAR, HALEH, nil, {
            note = "Bring the Fragment of the Dragon's Eye to Haleh in Winterspring. The Mazthoril rune is near 52.8, 55.8.",
        }),
        quest(6502, "Drakefire Amulet", 60, HALEH, HALEH, {
            mountain("kill", "General Drakkisath",
                "Kill General Drakkisath in Upper Blackrock Spire. Haleh forges the Drakefire Amulet, and it stays in your bags."),
        }),
    },
})

publish({
    id = "onyxia-horde",
    name = "Onyxia",
    blurb = "Level 55 · Horde · Drakefire Amulet",
    search = "Onyxia Drakefire Amulet attune key Blackrock Rexxar",
    faction = "Horde",
    level = 55,
    quests = {
        quest(98325, "Blood and Thunder", 60, GORETOOTH, GORETOOTH, nil, {
            note = "Speak with Warlord Goretooth in Kargath. He gives you Warlord Goretooth's Command.",
        }),
        quest(4903, "Warlord's Command", 60, GORETOOTH, GORETOOTH, {
            mountain("kill", "Highlord Omokk",
                "In Lower Blackrock Spire, kill Highlord Omokk, War Master Voone, and Overlord Wyrmthalak, and collect the Important Blackrock Documents."),
        }, {
            item = { id = 12563, name = "Warlord Goretooth's Command" },
        }),
        quest(4941, "Eitrigg's Wisdom", 60, GORETOOTH, THRALL, {
            step("talk", 1454, 0.342, 0.390, "Eitrigg",
                "Speak with Eitrigg in Orgrimmar, then with Thrall.", 3144),
        }),
        quest(4974, "For The Horde!", 60, THRALL, THRALL, {
            mountain("kill", "Rend Blackhand",
                "Kill Rend Blackhand in Upper Blackrock Spire, then return to Thrall."),
        }),
        quest(6566, "What the Wind Carries", 60, THRALL, THRALL, nil, {
            note = "Listen to Thrall.",
        }),
        quest(6567, "The Champion of the Horde", 60, THRALL, REXXAR, nil, {
            note = "Find Rexxar. He patrols from Stonetalon through Desolace into northern Feralas.",
        }),
        quest(6568, "The Testament of Rexxar", 60, REXXAR, MYRANDA, nil, {
            note = "Bring Rexxar's testament to Myranda the Hag in Western Plaguelands.",
        }),
        quest(6569, "Oculus Illusions", 60, MYRANDA, MYRANDA, {
            mountain("item", "Black Dragonspawn",
                "Collect 20 Black Dragonspawn Eyes in Blackrock Spire, then return to Myranda."),
        }),
        quest(6570, "Emberstrife", 60, MYRANDA, EMBERSTRIFE, nil, {
            note = "Equip the Amulet of Draconic Subversion, then speak with Emberstrife in Dustwallow. The disguise does not work inside Blackrock Spire.",
        }),
        quest(6582, "The Test of Skulls, Scryer", 60, EMBERSTRIFE, EMBERSTRIFE, {
            step("kill", 1452, 0.536, 0.558, "Scryer",
                "Kill Scryer in Mazthoril and bring his skull to Emberstrife."),
        }),
        quest(6583, "The Test of Skulls, Somnus", 60, EMBERSTRIFE, EMBERSTRIFE, {
            step("kill", 1435, 0.760, 0.666, "Somnus",
                "Kill Somnus in the Swamp of Sorrows and bring his skull to Emberstrife."),
        }),
        quest(6584, "The Test of Skulls, Chronalis", 60, EMBERSTRIFE, EMBERSTRIFE, {
            step("kill", 1446, 0.646, 0.506, "Chronalis",
                "Kill Chronalis outside the Caverns of Time and bring his skull to Emberstrife."),
        }),
        quest(6585, "The Test of Skulls, Axtroz", 60, EMBERSTRIFE, EMBERSTRIFE, {
            step("kill", 1437, 0.818, 0.482, "Axtroz",
                "Kill Axtroz on the road to Grim Batol and bring his skull to Emberstrife. He is last, after Scryer, Somnus, and Chronalis."),
        }),
        quest(6601, "Ascension...", 60, EMBERSTRIFE, REXXAR, nil, {
            note = "Bring the Dull Drakefire Amulet to Rexxar.",
        }),
        quest(6602, "Blood of the Black Dragon Champion", 60, REXXAR, REXXAR, {
            mountain("kill", "General Drakkisath",
                "Bring the blood of General Drakkisath to Rexxar. He gives you the Drakefire Amulet."),
        }),
    },
})

publish({
    id = "moltencore",
    name = "Molten Core",
    blurb = "Level 55 · Attunement to the Core",
    search = "Molten Core attunement Lothos attune key Ragnaros",
    aliases = { "mc", "molten", "moltencore", "core" },
    level = 55,
    quests = {
        quest(7848, "Attunement to the Core", 60, LOTHOS, LOTHOS, {
            mountain("object", "Core Fragment",
                "Click the Core Fragment at the Molten Core portal inside Blackrock Depths, then return to Lothos Riftwaker."),
        }, {
            ids = { 7848, 7487 },
        }),
    },
})
