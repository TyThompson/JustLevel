-- Magram Clan. Buying Friendship comes before the Friendly quests. Unique
-- quests come before the repeatable totem turn-in. Siding with the Magram
-- spends Gelkis reputation.

local pin = JustLevelReps.Pin
local step = JustLevelReps.Step
local quest = JustLevelReps.Quest
local publish = JustLevelReps.Define

local D = 1443
local S = 2652
local B = 1418
local PENTIGAST = pin(D, 0.664, 0.108, "Captain Pentigast", 5396, "Alliance")
local GURDA = pin(D, 0.563, 0.597, "Gurda Wildmane", 5412, "Horde")
local GORHAK = pin(D, 0.662, 0.794, "Gorhak", 253139)
local WARUG = pin(D, 0.750, 0.682, "Warug", 5398)
local ORGRUL = pin(S, 0.357, 0.127, "Orgrul", 253136)
local HAGIAK = pin(S, 0.593, 0.539, "Hagiak", 253851)

publish({
    id = "magram-clan",
    name = "Magram Clan",
    blurb = "Level 30 · Desolace and Shen'dralas",
    search = "Magram Clan Centaur reputation Desolace Gorhak Warug Buying Friendship",
    aliases = { "magram", "magram clan" },
    level = 30,
    factionId = 93,
    quests = {
        quest(93224, "Carved Centaur Totems", 40, PENTIGAST, PENTIGAST, {
            step("item", D, 0.700, 0.740, "Desolace centaurs", "Collect 5 Carved Centaur Totems from centaurs in Desolace."),
        }, { faction = "Alliance" }),
        quest(93225, "Carved Centaur Totems", 40, GURDA, GURDA, {
            step("item", D, 0.700, 0.740, "Desolace centaurs", "Collect 5 Carved Centaur Totems from centaurs in Desolace."),
        }, { faction = "Horde" }),
        quest(93226, "Buying Friendship: Magram", 45, PENTIGAST, GORHAK, {
            step("talk", D, 0.662, 0.794, "Gorhak", "Deliver the Totem Tote to Gorhak. This reaches Friendly and costs Gelkis standing.", 253139),
        }, { faction = "Alliance", after = { 93224, 93225 }, afterAny = true }),
        quest(94872, "Buying Friendship: Magram", 45, GURDA, GORHAK, {
            step("talk", D, 0.662, 0.794, "Gorhak", "Deliver the Totem Tote to Gorhak. This reaches Friendly and costs Gelkis standing.", 253139),
        }, { faction = "Horde", after = { 93224, 93225 }, afterAny = true }),
        quest(1385, "Brutal Politics", 35, PENTIGAST, WARUG, {
            step("talk", D, 0.750, 0.682, "Warug", "Reach Friendly with the Magram, then speak with Warug.", 5398),
        }, { faction = "Alliance", after = { 93226, 94872 }, afterAny = true }),
        quest(1367, "Magram Alliance", 33, GURDA, WARUG, {
            step("talk", D, 0.750, 0.682, "Warug", "Reach Friendly with the Magram, then speak with Warug.", 5398),
        }, { faction = "Horde", after = { 93226, 94872 }, afterAny = true }),
        quest(1386, "Assault on the Kolkar", 32, WARUG, WARUG, {
            step("kill", D, 0.690, 0.450, "Kolkar centaurs", "Kill Kolkar Centaurs, Scouts, and Maulers."),
        }, { faction = "Alliance", after = { 1385 } }),
        quest(1369, "Broken Tears", 33, WARUG, WARUG, {
            step("object", D, 0.391, 0.933, "Tear of Theradras", "Bring 3 Broken Tears to Warug."),
        }, { after = { 1386, 1367 }, afterAny = true }),
        quest(1371, "Gizmo for Warug", 35, WARUG, WARUG, {
            step("talk", D, 0.750, 0.682, "Warug", "Bring an Advanced Target Dummy to Warug.", 5398),
        }, { profession = "Engineering", after = { 1369 } }),
        quest(92754, "A New Need for Shadow Protection", 35, pin(D, 0.705, 0.704, "Mirda", 253097), pin(D, 0.705, 0.704, "Mirda", 253097), {
            step("talk", D, 0.705, 0.704, "Mirda", "Bring 3 Greater Shadow Protection Potions to Mirda.", 253097),
        }, { profession = "Alchemy", after = { 1369 } }),
        quest(92818, "Big, No, MASSIVE Iron Axes", 35, pin(D, 0.698, 0.779, "Grolkar", 253163), pin(D, 0.698, 0.779, "Grolkar", 253163), {
            step("talk", D, 0.698, 0.779, "Grolkar", "Bring 2 Massive Iron Axes to Grolkar.", 253163),
        }, { profession = "Blacksmithing", after = { 1369 } }),
        quest(92743, "A Conqueror's Crown", 40, WARUG, WARUG, {
            step("object", B, 0.571, 0.401, "Conqueror's Helm", "Take the Conqueror's Helm in the Badlands back to Warug."),
        }, { after = { 1369 } }),
        quest(92841, "Valley of Bones", 40, WARUG, ORGRUL, {
            step("talk", S, 0.357, 0.127, "Orgrul", "Find Orgrul near the Valley of Bones in Shen'dralas. Honored unlocks this.", 253136),
        }, { after = { 92743 }, optional = true }),
        quest(92844, "Mountain of Bones", 42, ORGRUL, ORGRUL, {
            step("object", S, 0.359, 0.175, "Valley bones", "Collect Gently Cursed Bones in the Valley of Bones."),
        }, { after = { 92841 }, optional = true }),
        quest(92846, "Outcast Necromancers", 40, ORGRUL, ORGRUL, {
            step("kill", S, 0.226, 0.262, "Outcast Necromancer", "Slay Outcast Necromancers in the Valley of Bones."),
        }, { after = { 92841 }, optional = true }),
        quest(92847, "Corrupting Tears", 42, ORGRUL, ORGRUL, {
            step("object", S, 0.452, 0.378, "Petrified Tree", "Bring Petrified Bark and Imbued Tears to Orgrul. Warug sells the tears."),
        }, { after = { 92844, 92846 }, optional = true }),
        quest(92873, "Proof of Concept", 41, ORGRUL, ORGRUL, {
            step("kill", S, 0.400, 0.250, "Nascent Undead Ravager", "Use the staff on the bones and collect Well Cursed Bones."),
        }, { after = { 92847 }, optional = true }),
        quest(92893, "No Mercy for the Weak", 42, ORGRUL, ORGRUL, {
            step("kill", S, 0.454, 0.302, "Gelkis Captive", "Slay 5 Gelkis Captives in the Valley of Bones."),
        }, { after = { 92873 }, optional = true }),
        quest(92894, "Bone Raising", 40, ORGRUL, ORGRUL, {
            step("use", S, 0.386, 0.298, "Haggard Bones", "Raise or slay Haggard Bones with the Enhanced Necromancy Staff."),
        }, { after = { 92873 }, optional = true }),
        quest(93066, "Bristleback Retreat", 43, ORGRUL, HAGIAK, {
            step("kill", S, 0.650, 0.240, "Bristleback Retreat", "Slay the quilboar, then report to Hagiak at the Magram Front."),
        }, { after = { 92893, 92894 }, optional = true }),
        quest(93072, "Long-Term Solutions", 43, HAGIAK, HAGIAK, {
            step("kill", S, 0.360, 0.750, "Outcast camps", "Slay Outcast Scouts, Marauders, and Necromancers."),
        }, { after = { 93066 }, optional = true }),
        quest(93129, "Threat of Starvation", 43, HAGIAK, HAGIAK, {
            step("object", S, 0.325, 0.757, "Centaur Supplies", "Bring 6 Stolen Supplies to Hagiak."),
        }, { after = { 93066 }, optional = true }),
        quest(93188, "Return to Orgrul", 43, HAGIAK, ORGRUL, {
            step("talk", S, 0.357, 0.127, "Orgrul", "Report back to Orgrul.", 253136),
        }, { after = { 93072, 93129 }, optional = true }),
        quest(93196, "Khan Jehn", 42, ORGRUL, pin(D, 0.738, 0.739, "Khan Jehn", 254357), {
            step("use", D, 0.738, 0.738, "Khan Jehn", "Resurrect Khan Jehn in the tent at the Magram lake."),
        }, { after = { 93188 }, optional = true }),
        quest(92811, "Economic Warfare", 60, GORHAK, GORHAK, {
            step("talk", D, 0.662, 0.794, "Gorhak", "Turn in 5 Carved Centaur Totems. Do the unique quests first.", 253139),
        }, { after = { 93226, 94872 }, afterAny = true, repeatable = true }),
    },
})
