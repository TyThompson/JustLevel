-- Timbermaw Hold. Do the unique kill and travel quests first. Deadwood feathers,
-- Winterfall beads, Legashi horns, and Blackmaw pouches stay held until those
-- quests are done, because the kills stop paying before the turn-ins do.

local pin = JustLevelReps.Pin
local step = JustLevelReps.Step
local quest = JustLevelReps.Quest
local publish = JustLevelReps.Define

local F = 1448
local W = 1452
local A = 1447
local GRAZLE = pin(F, 0.509, 0.850, "Grazle", 11554)
local NAFIEN = pin(F, 0.648, 0.081, "Nafien", 15395)
local SALFA = pin(W, 0.277, 0.345, "Salfa", 11556)
local KERNDA = pin(F, 0.655, 0.035, "Kernda", 11558)
local MEILOSH = pin(F, 0.657, 0.028, "Meilosh", 11557)
local GORN = pin(F, 0.652, 0.027, "Gorn One Eye", 11555)
local EKKAL = pin(A, 0.420, 0.389, "Ekkal", 235903)
local RAGE = pin(A, 0.423, 0.201, "Gatekeeper Rageroar", 236573)
local KORSA = pin(A, 0.630, 0.214, "Korsa", 236770)
local BRAMBLE = pin(A, 0.417, 0.195, "Elder Bramblesnap", 235906)
local FURZE = pin(A, 0.453, 0.223, "Furze", 235909)
local CAULDRON = pin(A, 0.577, 0.210, "Legashi Cauldron")
local HOLD = pin(A, 0.386, 0.332, "Blackmaw Hold")

publish({
    id = "timbermaw-hold",
    name = "Timbermaw Hold",
    blurb = "Level 45 · Felwood, Winterspring, and Azshara",
    search = "Timbermaw Hold reputation Felwood Winterspring Azshara Grazle Nafien Salfa Ekkal",
    aliases = { "timbermaw", "timbermaw hold" },
    level = 45,
    factionId = 576,
    quests = {
        quest(8460, "Timbermaw Ally", 48, GRAZLE, GRAZLE, {
            step("kill", F, 0.480, 0.910, "Deadwood camp", "Kill 6 Deadwood Warriors, Pathfinders, and Gardeners southwest of Grazle."),
        }),
        quest(8462, "Speak to Nafien", 55, GRAZLE, NAFIEN, {
            step("talk", F, 0.648, 0.081, "Nafien", "Follow the road north and speak with Nafien outside Timbermaw Hold.", 15395),
        }, { after = { 8460 } }),
        quest(8461, "Deadwood of the North", 55, NAFIEN, NAFIEN, {
            step("kill", F, 0.620, 0.080, "Felpaw Village", "Kill 6 Deadwood Den Watchers, Avengers, and Shamans west of Nafien."),
        }, { after = { 8462 } }),
        quest(8465, "Speak to Salfa", 55, NAFIEN, SALFA, {
            step("talk", W, 0.277, 0.345, "Salfa", "Walk through Timbermaw Hold and speak with Salfa in Winterspring.", 11556),
        }, { after = { 8461 } }),
        quest(8464, "Winterfall Activity", 58, SALFA, SALFA, {
            step("kill", W, 0.670, 0.370, "Winterfall Village", "Kill 8 Winterfall Shamans, Den Watchers, and Ursas."),
        }, { after = { 8465 } }),
        quest(8470, "Deadwood Ritual Totem", 55, pin(F, 0.620, 0.080, "Deadwood Ritual Totem"), KERNDA, {
            step("talk", F, 0.655, 0.035, "Kernda", "Take a Deadwood Ritual Totem to Kernda once you are Neutral.", 11558),
        }, { optional = true }),
        quest(8471, "Winterfall Ritual Totem", 56, pin(W, 0.670, 0.370, "Winterfall Ritual Totem"), KERNDA, {
            step("talk", F, 0.655, 0.035, "Kernda", "Take a Winterfall Ritual Totem to Kernda once you are Neutral.", 11558),
        }, { optional = true }),
        quest(86746, "The Legashi Threat", 53, EKKAL, EKKAL, {
            step("kill", A, 0.630, 0.200, "Legashi camps", "Kill 5 Legashi Satyrs, Rogues, and Hellcallers."),
        }),
        quest(86752, "Report to Rageroar", 53, EKKAL, RAGE, {
            step("talk", A, 0.423, 0.201, "Gatekeeper Rageroar", "Speak with Gatekeeper Rageroar at Ursolan.", 236573),
        }, { after = { 86746 }, optional = true }),
        quest(86791, "Missing Blackmaw Scouts", 53, RAGE, KORSA, {
            step("explore", A, 0.630, 0.214, "Korsa", "Find the Blackmaw scouts near the Legashi camps and speak with Korsa.", 236770),
        }, { after = { 86752 }, optional = true }),
        quest(86799, "Encroaching Corruption", 53, FURZE, BRAMBLE, {
            step("talk", A, 0.417, 0.195, "Elder Bramblesnap", "Tell Elder Bramblesnap about Furze's illness.", 235906),
        }, { optional = true }),
        quest(86804, "An Unlikely Source", 53, BRAMBLE, CAULDRON, {
            step("object", A, 0.577, 0.210, "Legashi Cauldron", "Find a way to get Legashi Firewater at the Legashi encampment."),
        }, { after = { 86799 }, optional = true }),
        quest(86925, "Toil and Trouble", 53, CAULDRON, CAULDRON, {
            step("item", A, 0.630, 0.200, "Legashi satyrs", "Take a Legashi Firewater Recipe from the satyrs."),
        }, { after = { 86804 }, optional = true }),
        quest(86926, "Felfire Burn, Cauldron Bubble", 53, CAULDRON, CAULDRON, {
            step("object", A, 0.588, 0.226, "Satyrweed", "Bring 5 Satyrweed and a Fel Mote to the Legashi Cauldron."),
        }, { after = { 86925 }, optional = true }),
        quest(86927, "Running Firewater", 53, CAULDRON, BRAMBLE, {
            step("talk", A, 0.417, 0.195, "Elder Bramblesnap", "Bring the Legashi Firewater to Elder Bramblesnap.", 235906),
        }, { after = { 86926 }, optional = true }),
        quest(86812, "Transmuted Tincture", 53, BRAMBLE, BRAMBLE, {
            step("use", A, 0.550, 0.200, "Mosshoof Coursers", "Use the Satyrweed Tincture on weakened coursers or skystormers."),
        }, { after = { 86927 }, optional = true }),
        quest(86813, "Potential Panacea", 53, BRAMBLE, BRAMBLE, {
            step("talk", A, 0.453, 0.223, "Furze", "Give Bramblesnap's Panacea to Furze.", 235909),
        }, { after = { 86812 }, optional = true }),
        quest(86777, "Master Feardred", 53, KORSA, KORSA, {
            step("kill", A, 0.615, 0.249, "Master Feardred", "Kill Master Feardred and take his amulet.", 236496),
        }, { after = { 86791 }, optional = true }),
        quest(86792, "Thinning Their Forces", 54, KORSA, KORSA, {
            step("kill", A, 0.655, 0.172, "Legashi Stronghold", "Kill the Hellraisers, Soulstealers, and Blackguards outside the stronghold."),
        }, { after = { 86791 }, optional = true }),
        quest(86796, "Later, Satyr", 54, pin(A, 0.666, 0.146, "Graal", 237007), KORSA, {
            step("talk", A, 0.630, 0.214, "Korsa", "Help Graal leave Legashi Stronghold, then tell Korsa.", 236770),
        }, { after = { 86791 }, optional = true }),
        quest(86797, "Return to Rageroar", 53, KORSA, RAGE, {
            step("talk", A, 0.423, 0.201, "Gatekeeper Rageroar", "Return to Gatekeeper Rageroar at Ursolan.", 236573),
        }, { after = { 86777, 86792 }, optional = true }),
        quest(86798, "Timbermaw Reinforcements", 55, RAGE, GORN, {
            step("talk", F, 0.652, 0.027, "Gorn One Eye", "Ask Gorn One Eye in Timbermaw Hold for reinforcements.", 11555),
        }, { after = { 86797 }, optional = true }),
        quest(87346, "Chieftain Bloodmaw", 55, GORN, GORN, {
            step("kill", F, 0.628, 0.077, "Chieftain Bloodmaw", "Kill Chieftain Bloodmaw and take his mace.", 9462),
        }, { after = { 86798 }, optional = true }),
        quest(86814, "Blackmaw Counter-Offensive", 55, GORN, RAGE, {
            step("kill", A, 0.669, 0.189, "Prince Halanox", "Plant the Timbermaw War Banner and kill Prince Halanox.", 235892),
        }, { after = { 87346 }, optional = true }),
        quest(97327, "Blackmaw Pouches", 60, EKKAL, EKKAL, {
            step("item", A, 0.370, 0.300, "Blackmaw Hold", "Recover 5 Blackmaw Pouches inside Blackmaw Hold."),
        }, { optional = true }),
        quest(92066, "The Twin Bears", 55, pin(A, 0.413, 0.201, "Lorekeeper Nok", 249853), pin(A, 0.413, 0.201, "Lorekeeper Nok", 249853), {
            step("object", A, 0.386, 0.332, "Blackmaw Hold", "Find the Totems of Ursoc and Ursol inside Blackmaw Hold."),
        }, { optional = true }),
        quest(92069, "Claws That Rend, Tusks that Gore", 58, pin(A, 0.424, 0.426, "Ogtinc", 8405), pin(A, 0.424, 0.426, "Ogtinc", 8405), {
            step("item", A, 0.386, 0.332, "Blackmaw Hold", "Take the claws and tusks from the bosses inside Blackmaw Hold."),
        }, { optional = true }),
        quest(92070, "A Lost Memento", 55, pin(A, 0.370, 0.300, "Feathered Charm Necklace"), pin(A, 0.432, 0.181, "Unele", 249855), {
            step("talk", A, 0.432, 0.181, "Unele", "Return the Feathered Charm Necklace to Unele at Ursolan.", 249855),
        }, { optional = true }),
        quest(92065, "Blackmaw Reclamation", 60, RAGE, RAGE, {
            step("kill", HOLD.map, HOLD.x, HOLD.y, "Varrox Bleakhoof", "Bring Varrox Bleakhoof's head from Blackmaw Hold to Gatekeeper Rageroar."),
        }, { after = { 86814 }, optional = true }),
        quest(6031, "Runecloth", 55, MEILOSH, MEILOSH, {
            step("talk", F, 0.657, 0.028, "Meilosh", "Bring 30 Runecloth to Meilosh. This needs Friendly.", 11557),
        }, { optional = true }),
        quest(6032, "Sacred Cloth", 55, MEILOSH, MEILOSH, {
            step("talk", F, 0.657, 0.028, "Meilosh", "Bring 2 Mooncloth to Meilosh. Tailoring only.", 11557),
        }, { profession = "Tailoring", optional = true }),
        quest(8466, "Feathers for Grazle", 55, GRAZLE, GRAZLE, {
            step("item", F, 0.480, 0.910, "Deadwood furbolgs", "Hold Deadwood feathers until the unique quests are done, then turn in 5."),
        }, { after = { 8460 }, repeatable = true }),
        quest(8467, "Feathers for Nafien", 55, NAFIEN, NAFIEN, {
            step("item", F, 0.620, 0.080, "Deadwood furbolgs", "Turn in 5 Deadwood Headdress Feathers to Nafien."),
        }, { after = { 8461 }, repeatable = true }),
        quest(8469, "Beads for Salfa", 56, SALFA, SALFA, {
            step("item", W, 0.670, 0.370, "Winterfall furbolgs", "Turn in 5 Winterfall Spirit Beads to Salfa."),
        }, { after = { 8464 }, repeatable = true }),
        quest(86747, "Legashi Horns", 53, EKKAL, EKKAL, {
            step("item", A, 0.630, 0.200, "Legashi satyrs", "Turn in 5 Severed Legashi Horns to Ekkal."),
        }, { after = { 86746 }, repeatable = true }),
        quest(96246, "Blackmaw Pouches", 60, EKKAL, EKKAL, {
            step("item", A, 0.370, 0.300, "Blackmaw Hold", "Turn in 5 Blackmaw Pouches to Ekkal. This hand-in repeats."),
        }, { after = { 97327 }, repeatable = true }),
        quest(8481, "The Root of All Evil", 60, GORN, GORN, {
            step("kill", W, 0.698, 0.382, "Xandivious", "At Exalted, plant the torch at High Chief Winterfall's cave and defeat Xandivious."),
        }, { optional = true }),
    },
})
