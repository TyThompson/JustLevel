-- Seal of Ascension. Opens Upper Blackrock Spire. Lower Spire has no key.

local pin = JustLevelKeys.Pin
local step = JustLevelKeys.Step
local quest = JustLevelKeys.Quest
local mountain = JustLevelKeys.Mountain
local publish = JustLevelKeys.Define

local VAELAN = pin(1428, 0.264, 0.246, "Scarshield Infiltrator", 10299)

publish({
    id = "seal-of-ascension",
    name = "Seal of Ascension",
    blurb = "Level 57 · Upper Blackrock Spire",
    search = "Seal of Ascension UBRS Vaelan Omokk Voone Wyrmthalak Emberstrife",
    aliases = { "ubrs", "ubrs key", "seal of ascension", "upper blackrock" },
    icon = "Interface\\Icons\\INV_Jewelry_Ring_01",
    item = 12344,
    level = 57,
    quests = {
        quest(4742, "Seal of Ascension", 60, VAELAN, VAELAN, {
            mountain("item", "Unadorned Seal of Ascension",
                "Loot an Unadorned Seal in Lower Blackrock Spire, then speak with the Scarshield Infiltrator (Vaelan)."),
            mountain("kill", "Highlord Omokk",
                "Collect the Gemstone of Spirestone from Highlord Omokk."),
            mountain("kill", "War Master Voone",
                "Collect the Gemstone of Smolderthorn from War Master Voone."),
            mountain("kill", "Overlord Wyrmthalak",
                "Collect the Gemstone of Bloodaxe from Overlord Wyrmthalak, then return to Vaelan."),
        }),
        quest(4743, "Seal of Ascension", 60, VAELAN, VAELAN, {
            step("kill", 1445, 0.567, 0.877, "Emberstrife",
                "In the Wyrmbog, weaken Emberstrife, place the Unforged Seal, use the Orb of Draconic Energy, and forge the Seal of Ascension.", 10321),
        }),
    },
})
