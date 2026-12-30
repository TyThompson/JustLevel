-- Dalaran Sewer Key. Opens the sewer entrance to the City of Dalaran.
-- Alliance and Horde each walk their own chain. Accepting Heart of Disruption
-- hands over the key, and holding the key finishes the card.

local pin = JustLevelKeys.Pin
local step = JustLevelKeys.Step
local quest = JustLevelKeys.Quest
local publish = JustLevelKeys.Define

local JACQUES = pin(1424, 0.4833, 0.6003, "Emissary Jacques", 247264, "A")
local VOIDGLARE = pin(1424, 0.616, 0.2085, "Magus Wordeen Voidglare", 2410, "H")
local MODERA = pin(1421, 0.6862, 0.4513, "Image of Archmage Modera", 269127)

local function alliance(id, name, level, starts, ends, objectives, extra)
    extra = extra or {}
    extra.faction = "Alliance"
    return quest(id, name, level, starts, ends, objectives, extra)
end

local function horde(id, name, level, starts, ends, objectives, extra)
    extra = extra or {}
    extra.faction = "Horde"
    return quest(id, name, level, starts, ends, objectives, extra)
end

local footlocker = step("object", 1416, 0.163, 0.8931, "Warden's Footlocker",
    "Loot the Grimy Key from Warden's Footlocker in the Lordamere Internment Camp.")
footlocker.instruction = true

-- The key comes with the pickup, so the dungeon objective is left off.
local HEART = "Accept it from Image of Archmage Modera to receive the Dalaran Sewer Key."

publish({
    id = "dalaran-sewer-key",
    name = "Dalaran Sewer Key",
    blurb = "Level 30 · City of Dalaran",
    search = "Dalaran Sewer Key City of Dalaran Modera Emissary Jacques An Alarming Request Voidglare Prison Break In Grimy Key Dalaran Patrols Blood in the Streets Heart of Disruption",
    aliases = { "dalaran key", "dalaran sewer key", "sewer key" },
    icon = "Interface\\Icons\\INV_Misc_Key_02",
    item = 277507,
    level = 30,
    quests = {
        alliance(92432, "An Alarming Request", 33, JACQUES, MODERA, nil, {
            note = "Report to the Image of Archmage Modera on the shore of Lordamere Lake, west of Dalaran.",
        }),
        alliance(92458, "Heart of Disruption", 33, MODERA, nil, nil, { pickupNote = HEART }),

        horde(544, "Prison Break In", 33, VOIDGLARE, VOIDGLARE, {
            step("kill", 1416, 0.1991, 0.8597, "Dermot",
                "Kill Dermot for the Bloodstone Wedge in the Lordamere Internment Camp.", 2413),
            step("kill", 1416, 0.2016, 0.8428, "Ricter",
                "Kill Ricter for the Bloodstone Marble in the Lordamere Internment Camp.", 2411),
            step("kill", 1416, 0.2034, 0.864, "Alina",
                "Kill Alina for the Bloodstone Shard in the Lordamere Internment Camp.", 2412),
            step("kill", 1416, 0.178, 0.832, "Kegan Darkmar",
                "Kill Kegan Darkmar for the Bloodstone Oval in the Lordamere Internment Camp.", 2414),
        }, { together = "internment-camp" }),
        horde(93680, "Key to the City", 33, VOIDGLARE, VOIDGLARE, { footlocker },
            { together = "internment-camp" }),
        horde(545, "Dalaran Patrols", 35, VOIDGLARE, VOIDGLARE, {
            step("kill", 1416, 0.244, 0.560, "Dalaran Summoner",
                "Kill 6 Dalaran Summoners on the east side of Dalaran.", 2358),
            step("kill", 1416, 0.2467, 0.5869, "Elemental Slave",
                "Kill 8 Elemental Slaves on the east side of Dalaran.", 2359),
        }),
        horde(92434, "Blood in the Streets", 34, VOIDGLARE, MODERA, nil, {
            note = "Find the Image of Archmage Modera on the shore of Lordamere Lake, west of Dalaran.",
        }),
        horde(96984, "Heart of Disruption", 33, MODERA, nil, nil, { pickupNote = HEART }),
    },
})
