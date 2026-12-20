-- Nightclaw Druids. Open with Lotheluum or Elegael, pick up the three collect
-- quests and Mercy Falls so ears drop while you work, then turn the story in
-- before the ear hand-ins. More Al'Aketh Ears stays as the repeatable farm.

local pin = JustLevelReps.Pin
local step = JustLevelReps.Step
local quest = JustLevelReps.Quest
local publish = JustLevelReps.Define

local Z = 2521
local LOTHELUUM = pin(Z, 0.640, 0.751, "Lotheluum Starbreeze", 252359)
local ELEGAEL = pin(Z, 0.618, 0.391, "Elegael Thornpaw", 257944)
local VAYN = pin(Z, 0.638, 0.360, "Vayn Moongaze", 254151)
local OPEN = { 94484, 94493 }

publish({
    id = "nightclaw-druids",
    name = "Nightclaw Druids",
    blurb = "Level 8 · Zephras Isle · Skyborne pack",
    search = "Nightclaw Druids reputation Zephras Shadowgale Vayn Moongaze Elegael",
    aliases = { "nightclaw", "nightclaw druids" },
    level = 8,
    factionId = 2758,
    quests = {
        quest(94484, "Unnerving Silence", 11, LOTHELUUM, ELEGAEL, {
            step("talk", Z, 0.618, 0.391, "Elegael Thornpaw", "Find Elegael Thornpaw in northeast Shadowgale Forest. A Sacrifice in Vain from Elegael is the other way in.", 257944),
        }, { ids = { 94484, 94493 } }),
        quest(94485, "Tears of the Lady", 12, ELEGAEL, ELEGAEL, {
            step("object", Z, 0.616, 0.377, "Lady's Tear Moss", "Collect 8 Lady's Tear Moss from the trees near the cave."),
        }, { after = OPEN, afterAny = true }),
        quest(94486, "Feathers for Binding", 11, ELEGAEL, ELEGAEL, {
            step("item", Z, 0.573, 0.378, "Shadowgale Shriekling", "Collect 20 feathers from Shadowgale Shrieklings."),
        }, { after = OPEN, afterAny = true }),
        quest(94487, "Unwanted and Unworthy", 11, ELEGAEL, ELEGAEL, {
            step("item", Z, 0.635, 0.374, "Al'Aketh cultists", "Collect 10 Bloodied Heirlooms from Al'Aketh Footsoldiers and Stormchasers."),
        }, { after = OPEN, afterAny = true }),
        quest(93165, "Mercy Falls on Deaf Ears", 13, VAYN, VAYN, {
            step("item", Z, 0.630, 0.500, "Shrine of Akir", "Collect 5 Al'Aketh Cultist's Ears. The shrine is the densest camp."),
        }, { after = OPEN, afterAny = true }),
        quest(94488, "The Ties That Bind", 11, ELEGAEL, ELEGAEL, {
            step("kill", Z, 0.655, 0.363, "Commander Haalien", "Kill Commander Haalien and take his head.", 253622),
        }, { after = { 94485, 94486, 94487 } }),
        quest(94489, "The Wounds of Betrayal", 12, ELEGAEL, ELEGAEL, {
            step("talk", Z, 0.645, 0.347, "Jorel Windsinger", "Heal 7 druids in the Nightfang Den and find Jorel Windsinger.", 258130),
        }, { after = { 94485, 94486, 94487 } }),
        quest(94490, "Ripped Missive", 12, pin(Z, 0.654, 0.362, "Ripped Missive"), ELEGAEL, {
            step("item", Z, 0.655, 0.363, "Commander Haalien", "Loot the Ripped Missive from Commander Haalien and bring it to Elegael."),
        }, { after = { 94485, 94486, 94487 } }),
        quest(94491, "The Fate of the Den", 12, ELEGAEL, LOTHELUUM, {
            step("talk", Z, 0.640, 0.751, "Lotheluum Starbreeze", "Give the missive to Lotheluum in Valanaar. Keep the Mysterious Orders.", 252359),
        }, { after = { 94490 } }),
        quest(93459, "More Al'Aketh Ears", 13, VAYN, VAYN, {
            step("item", Z, 0.630, 0.500, "Shrine of Akir", "Turn in 5 Al'Aketh Cultist's Ears. This hand-in repeats."),
        }, { after = { 93165, 94491 }, repeatable = true }),
    },
})
