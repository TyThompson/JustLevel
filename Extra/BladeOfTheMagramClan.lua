-- Blade of the Magram Clan. Honored Valley of Bones chain in Desolace and
-- Shen'dralas. Finish A Conqueror's Crown on the Magram Clan reputation guide
-- first. Proof of Concept awards Blade of the Magram Clan, Staff of
-- Revelations, or Desperate Barrier.

local pin = JustLevelAttune.Pin
local step = JustLevelAttune.Step
local quest = JustLevelAttune.Quest
local publish = JustLevelAttune.Define

-- Keeps the written instructions on the card after the quest is accepted.
local function how(kind, map, x, y, where, detail, npcId, item)
    local row = step(kind, map, x, y, where, detail, npcId)
    row.instruction = true
    row.item = item
    if not npcId then
        row.target = false
    end
    return row
end

local D = 1443
local S = 2652
local WARUG = pin(D, 0.750, 0.682, "Warug", 5398)
local ORGRUL = pin(S, 0.357, 0.127, "Orgrul", 253136)

publish({
    id = "magram-blade",
    group = "Extra",
    name = "Blade of the Magram Clan",
    blurb = "Level 35 · Honored Magram · Valley of Bones",
    search = "Blade of the Magram Clan magram blade magram sword Valley of Bones Proof of Concept Mountain of Bones Outcast Necromancers Corrupting Tears Orgrul Warug Gently Cursed Bones Well Cursed Bones Petrified Bark Imbued Tears Rudimentary Necromancy Staff Staff of Revelations Desperate Barrier",
    aliases = {
        "blade of the magram clan", "magram blade", "magram sword",
        "valley of bones", "proof of concept",
    },
    icon = "Interface\\Icons\\INV_Sword_07",
    item = 271796,
    itemFinishes = true,
    finishItems = { 271796, 271797, 271798 },
    level = 35,
    quests = {
        quest(92841, "Valley of Bones", 40, WARUG, ORGRUL, {
            how("talk", S, 0.357, 0.127, "Orgrul",
                "This chain needs Honored with the Magram. Finish the Magram Clan reputation guide through A Conqueror's Crown first, then find Orgrul near the Valley of Bones in Shen'dralas.",
                253136),
        }, {
            after = { 92743 },
            note = "Requires Honored with the Magram. Do the Magram Clan reputation guide first.",
        }),
        quest(92846, "Outcast Necromancers", 40, ORGRUL, ORGRUL, {
            how("kill", S, 0.226, 0.262, "Outcast Necromancer",
                "Kill 6 Outcast Necromancers in the Valley of Bones. Do this with Mountain of Bones.",
                11559),
        }, { after = { 92841 }, together = "valley-bones" }),
        quest(92844, "Mountain of Bones", 42, ORGRUL, ORGRUL, {
            how("kill", D, 0.644, 0.862, "Undead Ravager",
                "Collect 426 Gently Cursed Bones. They drop from Undead Ravagers in Desolace around 64.4, 86.2 and 63.1, 90.9. The bones stack to 213. Do this with Outcast Necromancers.",
                11561),
            how("object", S, 0.328, 0.253, "Valley Bone",
                "You can also loot Gently Cursed Bones from Valley Bone objects in Shen'dralas around 32.8-34.0, 16.7-25.3.",
                581734),
        }, { after = { 92841 }, together = "valley-bones" }),
        quest(92847, "Corrupting Tears", 42, ORGRUL, ORGRUL, {
            how("object", S, 0.452, 0.378, "Petrified Tree",
                "Collect 3 Petrified Bark from Petrified Trees in Shen'dralas, such as 45.2, 37.8; 46.7, 28.1; 48.3, 39.5; and 50.5, 27.4.",
                582187),
            how("talk", D, 0.750, 0.682, "Warug",
                "Trade 5 Carved Centaur Totems to Warug for 3 Imbued Tears. Totems drop from Desolace and Shen'dralas centaurs, such as Gelkis Windchasers and Gelkis Stampers.",
                5398),
        }, { after = { 92844, 92846 } }),
        quest(92873, "Proof of Concept", 41, ORGRUL, ORGRUL, {
            how("use", S, 0.400, 0.250, "Orgrul's Skeletons",
                "Orgrul gives the Rudimentary Necromancy Staff. Go uphill to the skeletons around Desolace 68.5, 84.7 (Shen'dralas 40.0, 25.0) and use the staff to raise them.",
                nil, { id = 254870, name = "Rudimentary Necromancy Staff" }),
            how("kill", S, 0.400, 0.250, "Nascent Undead Ravager",
                "Kill and loot the Nascent Undead Ravagers (level 40-41) for 426 Well Cursed Bones. Two raised skeletons give enough bones. Return to Orgrul.",
                253360),
        }, {
            after = { 92847 },
            turninNote = "Turn in to Orgrul. Choose Blade of the Magram Clan, Staff of Revelations, or Desperate Barrier.",
        }),
    },
})
