-- Gelkis Clan. Buying Friendship comes before the Friendly quests. Unique
-- quests come before the repeatable totem turn-in. Siding with the Gelkis
-- spends Magram reputation.

local pin = JustLevelReps.Pin
local step = JustLevelReps.Step
local quest = JustLevelReps.Quest
local publish = JustLevelReps.Define

local D = 1443
local S = 2652
local SWAMP = 1435
local PENTIGAST = pin(D, 0.664, 0.108, "Captain Pentigast", 5396, "Alliance")
local GURDA = pin(D, 0.563, 0.597, "Gurda Wildmane", 5412, "Horde")
local MOLKAR = pin(D, 0.357, 0.922, "Molkar", 253140)
local UTHEK = pin(D, 0.362, 0.792, "Uthek the Wise", 5397)
local NERLOKH = pin(S, 0.209, 0.227, "Nerlokh", 253177)

publish({
    id = "gelkis-clan",
    name = "Gelkis Clan",
    blurb = "Level 30 · Desolace and Shen'dralas",
    search = "Gelkis Clan Centaur reputation Desolace Molkar Uthek Buying Friendship",
    aliases = { "gelkis", "gelkis clan" },
    level = 30,
    factionId = 92,
    quests = {
        quest(93224, "Carved Centaur Totems", 40, PENTIGAST, PENTIGAST, {
            step("item", D, 0.380, 0.900, "Desolace centaurs", "Collect 5 Carved Centaur Totems from centaurs in Desolace."),
        }, { faction = "Alliance" }),
        quest(93225, "Carved Centaur Totems", 40, GURDA, GURDA, {
            step("item", D, 0.380, 0.900, "Desolace centaurs", "Collect 5 Carved Centaur Totems from centaurs in Desolace."),
        }, { faction = "Horde" }),
        quest(93227, "Buying Friendship: Gelkis", 45, PENTIGAST, MOLKAR, {
            step("talk", D, 0.357, 0.922, "Molkar", "Deliver the Totem Tote to Molkar. This reaches Friendly and costs Magram standing.", 253140),
        }, { faction = "Alliance", after = { 93224, 93225 }, afterAny = true }),
        quest(94873, "Buying Friendship: Gelkis", 45, GURDA, MOLKAR, {
            step("talk", D, 0.357, 0.922, "Molkar", "Deliver the Totem Tote to Molkar. This reaches Friendly and costs Magram standing.", 253140),
        }, { faction = "Horde", after = { 93224, 93225 }, afterAny = true }),
        quest(1382, "Strange Alliance", 35, PENTIGAST, UTHEK, {
            step("talk", D, 0.362, 0.792, "Uthek the Wise", "Reach Friendly with the Gelkis, then speak with Uthek.", 5397),
        }, { faction = "Alliance", after = { 93227, 94873 }, afterAny = true }),
        quest(1368, "Gelkis Alliance", 33, GURDA, UTHEK, {
            step("talk", D, 0.362, 0.792, "Uthek the Wise", "Reach Friendly with the Gelkis, then speak with Uthek.", 5397),
        }, { faction = "Horde", after = { 93227, 94873 }, afterAny = true }),
        quest(1384, "Raid on the Kolkar", 32, UTHEK, UTHEK, {
            step("item", D, 0.690, 0.450, "Kolkar centaurs", "Bring 10 Crude Charms from the Kolkar to Uthek."),
        }, { faction = "Alliance", after = { 1382 } }),
        quest(1370, "Stealing Supplies", 35, UTHEK, UTHEK, {
            step("object", D, 0.700, 0.760, "Sack of Meat", "Bring 6 bags of Crudely Dried Meat from Magram Village."),
        }, { after = { 1384, 1368 }, afterAny = true }),
        quest(1373, "Ongeku", 37, UTHEK, UTHEK, {
            step("kill", SWAMP, 0.614, 0.217, "Ongeku", "Take a Draenethyst Shard from Ongeku in the Swamp of Sorrows.", 5622),
        }, { after = { 1370 } }),
        quest(92755, "Mysterious Mysticism", 35, pin(D, 0.355, 0.922, "Halea", 253096), pin(D, 0.355, 0.922, "Halea", 253096), {
            step("talk", D, 0.355, 0.922, "Halea", "Bring 3 Greater Mystic Essences to Halea.", 253096),
        }, { profession = "Enchanting", faction = "Alliance", after = { 1370 } }),
        quest(92814, "I Need a Tailor", 35, MOLKAR, MOLKAR, {
            step("talk", D, 0.357, 0.922, "Molkar", "Bring a White Bandit Mask to Molkar.", 253140),
        }, { profession = "Tailoring", after = { 1370 } }),
        quest(92817, "Leather Technique", 35, pin(D, 0.345, 0.869, "Talra", 253166), pin(D, 0.345, 0.869, "Talra", 253166), {
            step("talk", D, 0.345, 0.869, "Talra", "Bring a Barbaric Harness to Talra.", 253166),
        }, { profession = "Leatherworking", after = { 1370 } }),
        quest(93034, "Valley of Bones", 38, UTHEK, NERLOKH, {
            step("talk", S, 0.209, 0.227, "Nerlokh", "Find Nerlokh near the Valley of Bones. Honored unlocks this.", 253177),
        }, { after = { 1373 }, optional = true }),
        quest(93035, "Ravaging Ravagers", 38, NERLOKH, NERLOKH, {
            step("kill", S, 0.360, 0.237, "Undead Ravager", "Slay 6 Undead Ravagers in the Valley of Bones."),
        }, { after = { 93034 }, optional = true }),
        quest(93037, "Outing Outcasts", 40, NERLOKH, NERLOKH, {
            step("item", S, 0.226, 0.262, "Outcast Necromancer", "Take Necromantic Garb from an Outcast Necromancer."),
        }, { after = { 93034 }, optional = true }),
        quest(93041, "Facing the Truth", 38, NERLOKH, UTHEK, {
            step("object", S, 0.313, 0.242, "Accursed Skull", "Take the Accursed Skull and the garb to Uthek."),
        }, { after = { 93035, 93037 }, optional = true }),
        quest(93044, "A Cleansing Cry", 38, UTHEK, UTHEK, {
            step("object", D, 0.389, 0.956, "Tear of Theradras", "Bring Tears of Theradras to Uthek."),
        }, { after = { 93041 }, optional = true }),
        quest(93045, "Test Your Theory", 38, UTHEK, NERLOKH, {
            step("object", D, 0.425, 0.820, "Accursed Skull", "Dispel the curse on the Accursed Skull, then report to Nerlokh."),
        }, { after = { 93044 }, optional = true }),
        quest(93058, "Saving Our Own", 42, NERLOKH, NERLOKH, {
            step("talk", S, 0.500, 0.300, "Gelkis Captive", "Rescue 5 Gelkis Captives in the Valley of Bones."),
        }, { after = { 93045 }, optional = true }),
        quest(93062, "Bone Burying", 42, NERLOKH, NERLOKH, {
            step("use", S, 0.386, 0.298, "Haggard Bones", "Lay 8 Haggard Bones to rest with Uthek's staff."),
        }, { after = { 93045 }, optional = true }),
        quest(93125, "Going Home", 43, pin(S, 0.341, 0.779, "Rokren", 254040), NERLOKH, {
            step("escort", S, 0.341, 0.779, "Rokren", "Escort Rokren out of the Outcast Hideaway, then tell Nerlokh.", 254040),
        }, { after = { 93058, 93062 }, optional = true }),
        quest(93122, "Checking Things Out", 43, NERLOKH, NERLOKH, {
            step("explore", S, 0.609, 0.547, "Shen'dralas", "Inspect the centaur sites in Shen'dralas and return to Nerlokh."),
        }, { after = { 93058, 93062 }, optional = true }),
        quest(93128, "Khan Jehn", 42, NERLOKH, UTHEK, {
            step("kill", D, 0.660, 0.804, "Khan Jehn", "Slay Khan Jehn at Magram Village, then report to Uthek.", 5601),
        }, { after = { 93122 }, optional = true }),
        quest(92812, "Economic Warfare", 60, MOLKAR, MOLKAR, {
            step("talk", D, 0.357, 0.922, "Molkar", "Turn in 5 Carved Centaur Totems. Do the unique quests first.", 253140),
        }, { after = { 93227, 94873 }, afterAny = true, repeatable = true }),
    },
})
