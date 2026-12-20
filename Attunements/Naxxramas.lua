-- Naxxramas. The Dread Citadel - Naxxramas. Forever lists the Honored, Revered,
-- and Exalted versions. Any one of them attunes the character. Honored is the
-- first standing that can finish the turn-in. The Argent Dawn reputation guide
-- walks that standing.

local pin = JustLevelAttune.Pin
local step = JustLevelAttune.Step
local quest = JustLevelAttune.Quest
local publish = JustLevelAttune.Define

local ANGELA = pin(1423, 0.717, 0.487, "Archmage Angela Dosantos", 16116)
local HOPE = pin(1423, 0.717, 0.487, "Light's Hope Chapel")

publish({
    id = "naxxramas",
    name = "Naxxramas",
    blurb = "Level 60 · The Dread Citadel - Naxxramas",
    search = "Naxxramas attunement Dread Citadel Angela Dosantos Argent Dawn Honored",
    aliases = { "naxx", "naxxramas", "dread citadel" },
    level = 60,
    quests = {
        quest(9121, "The Dread Citadel - Naxxramas", 60, ANGELA, ANGELA, {
            step("item", 1428, 0.820, 0.438, "Thorium veins", "Arcane Crystals come from thorium veins. Honored needs 5, Revered needs 2, and Exalted needs none."),
            step("item", HOPE.map, HOPE.x, HOPE.y, "Nexus Crystals", "Nexus Crystals come from disenchanting epic items. Honored needs 2, Revered needs 1, and Exalted needs none."),
            step("item", 1423, 0.514, 0.306, "Crimson Courier", "A Righteous Orb drops from Scarlet Crusaders, including the Crimson Courier and Stratholme. Honored needs 1. Revered and Exalted do not."),
            step("talk", 1423, 0.717, 0.487, "Archmage Angela Dosantos", "Reach Honored with the Argent Dawn, then turn in. Forever's Honored text asks for 5 Arcane Crystals, 2 Nexus Crystals, 1 Righteous Orb, and 60 gold. Revered asks for 2 Arcane Crystals, 1 Nexus Crystal, and 30 gold. Exalted is free. The Argent Dawn guide walks that standing. Entry currently reports that the raid is not yet available.", 16116),
        }, {
            ids = { 9121, 9122, 9123 },
        }),
    },
})
