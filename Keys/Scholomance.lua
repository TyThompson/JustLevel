-- Skeleton Key. Alliance and Horde each walk their own Scholomance key chain.
-- Starts after All Along the Watchtowers.

local pin = JustLevelKeys.Pin
local step = JustLevelKeys.Step
local quest = JustLevelKeys.Quest
local publish = JustLevelKeys.Define

local A = "A"
local H = "H"

local ASHLAM = pin(1422, 0.427, 0.840, "Commander Ashlam Valorfist", 10838, A)
local ARBINGTON = pin(1422, 0.427, 0.838, "Alchemist Arbington", 11056, A)
local DERRINGTON = pin(1420, 0.831, 0.689, "High Executor Derrington", 10837, H)
local DITHERS = pin(1420, 0.833, 0.692, "Apothecary Dithers", 11057, H)
local KRINKLE = pin(1446, 0.515, 0.288, "Krinkle Goodsteel", 5411)

publish({
    id = "scholo-alliance",
    name = "Scholomance",
    blurb = "Level 55 · Alliance · Skeleton Key",
    search = "Scholomance Skeleton Key Arbington Chillwind Araj",
    aliases = { "scholo key", "skeleton key", "scholomance key" },
    icon = "Interface\\Icons\\INV_Misc_Key_11",
    item = 13704,
    faction = "Alliance",
    level = 55,
    quests = {
        quest(5533, "Scholomance", 55, ASHLAM, ARBINGTON, nil, {
            note = "After All Along the Watchtowers, speak with Alchemist Arbington at Chillwind.",
        }),
        quest(5537, "Skeletal Fragments", 57, ARBINGTON, ARBINGTON, {
            step("item", 1422, 0.375, 0.563, "Skeletal Fragments",
                "Collect 15 Skeletal Fragments from skeletons around Sorrow Hill and Andorhal.", nil),
        }),
        quest(5538, "Mold Rhymes With...", 57, ARBINGTON, KRINKLE, nil, {
            note = "Bring the Imbued Skeletal Fragments and 15 gold to Krinkle Goodsteel in Gadgetzan.",
        }),
        quest(5801, "Fire Plume Forged", 57, KRINKLE, ARBINGTON, {
            step("object", 1449, 0.489, 0.470, "Fire Plume Ridge lava lake",
                "Take the mold and 2 Thorium Bars to the Fire Plume Ridge lava lake, forge the unfinished key, then return to Arbington."),
        }),
        quest(5803, "Araj's Scarab", 60, ARBINGTON, ARBINGTON, {
            step("kill", 1422, 0.453, 0.692, "Araj the Summoner",
                "Kill Araj the Summoner in Andorhal and loot Araj's Scarab from his phylactery."),
        }),
        quest(5505, "The Key to Scholomance", 60, ARBINGTON, ARBINGTON, nil, {
            note = "Turn in Araj's Scarab. Arbington forges the Skeleton Key.",
        }),
    },
})

publish({
    id = "scholo-horde",
    name = "Scholomance",
    blurb = "Level 55 · Horde · Skeleton Key",
    search = "Scholomance Skeleton Key Dithers Bulwark Araj",
    aliases = { "scholo key", "skeleton key", "scholomance key" },
    icon = "Interface\\Icons\\INV_Misc_Key_11",
    item = 13704,
    faction = "Horde",
    level = 55,
    quests = {
        quest(838, "Scholomance", 55, DERRINGTON, DITHERS, nil, {
            note = "After All Along the Watchtowers, speak with Apothecary Dithers at the Bulwark.",
        }),
        quest(964, "Skeletal Fragments", 57, DITHERS, DITHERS, {
            step("item", 1422, 0.375, 0.563, "Skeletal Fragments",
                "Collect 15 Skeletal Fragments from skeletons around Sorrow Hill and Andorhal.", nil),
        }),
        quest(5514, "Mold Rhymes With...", 57, DITHERS, KRINKLE, nil, {
            note = "Bring the Imbued Skeletal Fragments and 15 gold to Krinkle Goodsteel in Gadgetzan.",
        }),
        quest(5802, "Fire Plume Forged", 57, KRINKLE, DITHERS, {
            step("object", 1449, 0.489, 0.470, "Fire Plume Ridge lava lake",
                "Take the mold and 2 Thorium Bars to the Fire Plume Ridge lava lake, forge the unfinished key, then return to Dithers."),
        }),
        quest(5804, "Araj's Scarab", 60, DITHERS, DITHERS, {
            step("kill", 1422, 0.453, 0.692, "Araj the Summoner",
                "Kill Araj the Summoner in Andorhal and loot Araj's Scarab from his phylactery."),
        }),
        quest(5511, "The Key to Scholomance", 60, DERRINGTON, DERRINGTON, nil, {
            note = "Turn in Araj's Scarab to High Executor Derrington. He forges the Skeleton Key.",
        }),
    },
})
