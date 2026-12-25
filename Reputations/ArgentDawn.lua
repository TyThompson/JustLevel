-- Argent Dawn. Take the Commission first so Scourgestones drop while you work.
-- Unique Plaguelands quests come before the Scourgestone, cauldron, and scale
-- turn-ins. Those hand-ins repeat, so they wait until the unique quests that
-- are open now are done.

local pin = JustLevelReps.Pin
local step = JustLevelReps.Step
local quest = JustLevelReps.Quest
local publish = JustLevelReps.Define

local W = 1422
local E = 1423
local T = 1420

local PUREHEART = pin(W, 0.430, 0.835, "Argent Officer Pureheart", 10840, "A")
local GARUSH = pin(T, 0.832, 0.685, "Argent Officer Garush", 10839, "H")
local DUKE = pin(E, 0.716, 0.501, "Duke Nicholas Zverenhoff", 11039)
local COMMISSION = { PUREHEART, GARUSH, DUKE }

local ASHLAM = pin(W, 0.427, 0.840, "Commander Ashlam Valorfist", 10838, "A")
local MACDONNELL = pin(W, 0.430, 0.845, "High Priestess MacDonnell", 11053, "A")
local DERRINGTON = pin(T, 0.831, 0.689, "High Executor Derrington", 10837, "H")
local VANDIS = pin(T, 0.830, 0.719, "Shadow Priestess Vandis", 11055, "H")

local FELSTONE = pin(W, 0.372, 0.568, "Felstone Field Cauldron")
local DALSON = pin(W, 0.462, 0.519, "Dalson's Tears Cauldron")
local WRITHING = pin(W, 0.530, 0.656, "Writhing Haunt Cauldron")
local GAHRRON = pin(W, 0.625, 0.585, "Gahrron's Withering Cauldron")

local CHROMIE = pin(W, 0.395, 0.668, "Chromie", 10667)
local PAMELA = pin(E, 0.311, 0.780, "Pamela Redpath", 10926)
local MARLENE = pin(W, 0.492, 0.786, "Marlene Redpath", 10927)
local CARLIN = pin(E, 0.717, 0.500, "Carlin Redpath", 11063)
local ALEN = pin(E, 0.699, 0.537, "Caretaker Alen", 11038)
local BETINA = pin(E, 0.717, 0.499, "Betina Bigglezink", 11035)
local LEONID = pin(E, 0.719, 0.483, "Leonid Barthalomew", 11036)
local TYROSUS = pin(E, 0.719, 0.484, "Lord Maxwell Tyrosus", 11034)
local HOLD = pin(E, 0.720, 0.484, "The Argent Hold")

local STRAT = pin(E, 0.2652, 0.1036, "Stratholme")
local SCHOLO = pin(W, 0.697, 0.732, "Scholomance")

local LIGHTSPARK = pin(W, 0.428, 0.837, "Argent Quartermaster Lightspark", 10857, "A")
local HASANA = pin(T, 0.833, 0.681, "Argent Quartermaster Hasana", 10856, "H")
local MIRANDA = pin(E, 0.718, 0.502, "Quartermaster Miranda Breechlock", 11536)
local MANTLES = { LIGHTSPARK, HASANA, MIRANDA }

local function towers()
    return {
        step("use", W, 0.400, 0.716, "Andorhal Tower One", "Stand in the doorway and mark the tower with the Beacon Torch."),
        step("use", W, 0.423, 0.662, "Andorhal Tower Two", "Stand in the doorway and mark the tower with the Beacon Torch."),
        step("use", W, 0.443, 0.632, "Andorhal Tower Three", "Stand in the doorway and mark the tower with the Beacon Torch."),
        step("use", W, 0.466, 0.710, "Andorhal Tower Four", "Stand in the doorway and mark the tower with the Beacon Torch."),
    }
end

local function cauldronTarget(lord, lordId, x, y, where)
    return {
        step("kill", W, x, y, lord, "Kill " .. lord .. " and take the cauldron key.", lordId),
        step("object", W, where.x, where.y, where.where, "Use the key and the empty bottle at the Scourge Cauldron."),
    }
end

publish({
    id = "argent-dawn",
    name = "Argent Dawn",
    blurb = "Level 50 · Plaguelands and Light's Hope Chapel",
    search = "Argent Dawn reputation Plaguelands Light's Hope Scourgestone Commission cauldron Naxxramas",
    aliases = { "argent", "argent dawn", "dawn" },
    level = 50,
    factionId = 529,
    quests = {
        quest(5401, "Argent Dawn Commission", 55, COMMISSION, COMMISSION, nil, {
            ids = { 5401, 5405, 5503 },
            note = "Take the Argent Dawn Commission from your camp officer or from Duke Nicholas Zverenhoff. Only one Commission can be taken. Wear it so Scourgestones drop, and keep those stones until the unique quests are done.",
        }),
        quest(5092, "Clear the Way", 52, ASHLAM, ASHLAM, {
            step("kill", W, 0.481, 0.819, "Sorrow Hill", "Kill 10 Skeletal Flayers and 10 Slavering Ghouls in Sorrow Hill."),
        }, { faction = "Alliance" }),
        quest(5096, "Scarlet Diversions", 53, DERRINGTON, DERRINGTON, {
            step("use", W, 0.407, 0.520, "Scarlet camp", "Burn the command tent between Felstone Field and Dalson's Tears, plant the Scourge banner, then return to High Executor Derrington."),
        }, { faction = "Horde" }),
        quest(5097, "All Along the Watchtowers", 56, ASHLAM, ASHLAM, towers(), {
            faction = "Alliance",
            after = { 5092 },
        }),
        quest(5098, "All Along the Watchtowers", 56, DERRINGTON, DERRINGTON, towers(), {
            faction = "Horde",
            after = { 5096 },
        }),
        quest(5215, "The Scourge Cauldrons", 53, ASHLAM, MACDONNELL, {
            step("talk", W, 0.430, 0.845, "High Priestess MacDonnell", "Speak with High Priestess MacDonnell at Chillwind Camp.", 11053),
        }, { faction = "Alliance", after = { 5092 } }),
        quest(5228, "The Scourge Cauldrons", 53, DERRINGTON, VANDIS, {
            step("talk", T, 0.830, 0.719, "Shadow Priestess Vandis", "Speak with Shadow Priestess Vandis at the Bulwark.", 11055),
        }, { faction = "Horde", after = { 5096 } }),
        quest(5216, "Target: Felstone Field", 53, MACDONNELL, FELSTONE, cauldronTarget("Cauldron Lord Bilemaw", 11075, 0.369, 0.574, FELSTONE), {
            faction = "Alliance",
            after = { 5215 },
        }),
        quest(5229, "Target: Felstone Field", 53, VANDIS, FELSTONE, cauldronTarget("Cauldron Lord Bilemaw", 11075, 0.369, 0.574, FELSTONE), {
            faction = "Horde",
            after = { 5228 },
        }),
        quest(5217, "Return to Chillwind Camp", 53, FELSTONE, MACDONNELL, {
            step("talk", W, 0.430, 0.845, "High Priestess MacDonnell", "Bring the filled Felstone Field bottle to High Priestess MacDonnell.", 11053),
        }, { faction = "Alliance", after = { 5216 } }),
        quest(5230, "Return to the Bulwark", 53, FELSTONE, VANDIS, {
            step("talk", T, 0.830, 0.719, "Shadow Priestess Vandis", "Bring the filled Felstone Field bottle to Shadow Priestess Vandis.", 11055),
        }, { faction = "Horde", after = { 5229 } }),
        quest(5219, "Target: Dalson's Tears", 55, MACDONNELL, DALSON, cauldronTarget("Cauldron Lord Malvinious", 11077, 0.461, 0.526, DALSON), {
            faction = "Alliance",
            after = { 5217 },
        }),
        quest(5231, "Target: Dalson's Tears", 55, VANDIS, DALSON, cauldronTarget("Cauldron Lord Malvinious", 11077, 0.461, 0.526, DALSON), {
            faction = "Horde",
            after = { 5230 },
        }),
        quest(5220, "Return to Chillwind Camp", 55, DALSON, MACDONNELL, {
            step("talk", W, 0.430, 0.845, "High Priestess MacDonnell", "Bring the filled Dalson's Tears bottle to High Priestess MacDonnell.", 11053),
        }, { faction = "Alliance", after = { 5219 } }),
        quest(5232, "Return to the Bulwark", 55, DALSON, VANDIS, {
            step("talk", T, 0.830, 0.719, "Shadow Priestess Vandis", "Bring the filled Dalson's Tears bottle to Shadow Priestess Vandis.", 11055),
        }, { faction = "Horde", after = { 5231 } }),
        quest(5222, "Target: Writhing Haunt", 55, MACDONNELL, WRITHING, cauldronTarget("Cauldron Lord Razarch", 11076, 0.529, 0.661, WRITHING), {
            faction = "Alliance",
            after = { 5220 },
        }),
        quest(5233, "Target: Writhing Haunt", 55, VANDIS, WRITHING, cauldronTarget("Cauldron Lord Razarch", 11076, 0.529, 0.661, WRITHING), {
            faction = "Horde",
            after = { 5232 },
        }),
        quest(5223, "Return to Chillwind Camp", 55, WRITHING, MACDONNELL, {
            step("talk", W, 0.430, 0.845, "High Priestess MacDonnell", "Bring the filled Writhing Haunt bottle to High Priestess MacDonnell.", 11053),
        }, { faction = "Alliance", after = { 5222 } }),
        quest(5234, "Return to the Bulwark", 55, WRITHING, VANDIS, {
            step("talk", T, 0.830, 0.719, "Shadow Priestess Vandis", "Bring the filled Writhing Haunt bottle to Shadow Priestess Vandis.", 11055),
        }, { faction = "Horde", after = { 5233 } }),
        quest(5225, "Target: Gahrron's Withering", 58, MACDONNELL, GAHRRON, cauldronTarget("Cauldron Lord Soulwrath", 11078, 0.622, 0.591, GAHRRON), {
            faction = "Alliance",
            after = { 5223 },
        }),
        quest(5235, "Target: Gahrron's Withering", 58, VANDIS, GAHRRON, cauldronTarget("Cauldron Lord Soulwrath", 11078, 0.622, 0.591, GAHRRON), {
            faction = "Horde",
            after = { 5234 },
        }),
        quest(5226, "Return to Chillwind Camp", 58, GAHRRON, MACDONNELL, {
            step("talk", W, 0.430, 0.845, "High Priestess MacDonnell", "Bring the filled Gahrron's Withering bottle to High Priestess MacDonnell.", 11053),
        }, { faction = "Alliance", after = { 5225 } }),
        quest(5236, "Return to the Bulwark", 58, GAHRRON, VANDIS, {
            step("talk", T, 0.830, 0.719, "Shadow Priestess Vandis", "Bring the filled Gahrron's Withering bottle to Shadow Priestess Vandis.", 11055),
        }, { faction = "Horde", after = { 5235 } }),
        quest(5237, "Mission Accomplished!", 58, ASHLAM, ASHLAM, nil, {
            faction = "Alliance",
            after = { 5226 },
            note = "Speak with Commander Ashlam Valorfist at Chillwind Camp.",
        }),
        quest(5238, "Mission Accomplished!", 58, DERRINGTON, DERRINGTON, nil, {
            faction = "Horde",
            after = { 5236 },
            note = "Speak with High Executor Derrington at the Bulwark.",
        }),
        quest(211, "Alas, Andorhal", 60, ASHLAM, ASHLAM, {
            step("object", W, 0.453, 0.692, "Araj's Phylactery", "Kill Araj the Summoner in Andorhal and take the phylactery shard."),
        }, { faction = "Alliance", after = { 5097 } }),
        quest(105, "Alas, Andorhal", 60, DERRINGTON, DERRINGTON, {
            step("object", W, 0.453, 0.692, "Araj's Phylactery", "Kill Araj the Summoner in Andorhal and take the phylactery shard."),
        }, { faction = "Horde", after = { 5098 } }),
        quest(5149, "Pamela's Doll", 55, PAMELA, PAMELA, {
            step("item", E, 0.311, 0.780, "Pamela's house", "Find the three doll pieces in Pamela's house and put the doll together."),
        }),
        quest(5152, "Auntie Marlene", 56, PAMELA, MARLENE, {
            step("talk", W, 0.492, 0.786, "Marlene Redpath", "Speak with Marlene south of the Ruins of Andorhal.", 10927),
        }, { after = { 5149 } }),
        quest(5153, "A Strange Historian", 56, MARLENE, CHROMIE, {
            step("object", W, 0.497, 0.768, "Joseph Redpath's Monument", "Take Joseph's Wedding Ring from the monument and bring it to Chromie."),
        }, { after = { 5152 } }),
        quest(5154, "The Annals of Darrowshire", 56, CHROMIE, CHROMIE, {
            step("object", W, 0.435, 0.694, "Musty Tome", "Find the Annals of Darrowshire in the ruined town hall and return them to Chromie."),
        }, { after = { 5153 } }),
        quest(5210, "Brother Carlin", 56, CHROMIE, CARLIN, {
            step("talk", E, 0.717, 0.500, "Carlin Redpath", "Bring the Extended Annals of Darrowshire to Carlin Redpath at Light's Hope Chapel.", 11063),
        }, { after = { 5154 } }),
        quest(5168, "Heroes of Darrowshire", 56, CARLIN, CARLIN, {
            step("object", W, 0.425, 0.190, "Hearthglen", "Take Davil's Libram from the chair in Hearthglen."),
            step("object", W, 0.638, 0.572, "Gahrron's Withering", "Take Redpath's Shield at Gahrron's Withering."),
        }, { after = { 5210 } }),
        quest(5181, "Villains of Darrowshire", 57, CARLIN, CARLIN, {
            step("object", E, 0.443, 0.412, "Horgus' Skull", "Take the Skull of Horgus."),
            step("object", E, 0.469, 0.554, "Shattered Sword of Marduk", "Take the Shattered Sword of Marduk."),
        }, { after = { 5210 } }),
        quest(5206, "Marauders of Darrowshire", 60, CARLIN, CARLIN, {
            step("use", E, 0.500, 0.450, "Scourge Champions", "Use the Mystic Crystal on Fetid Skulls from Scourge Champions and collect 5 Resonating Skulls."),
        }, { after = { 5168, 5181 } }),
        quest(5941, "Return to Chromie", 60, CARLIN, CHROMIE, {
            step("talk", W, 0.395, 0.668, "Chromie", "Take the Bundle of Relics to Chromie in Andorhal.", 10667),
        }, { after = { 5206 } }),
        quest(5721, "The Battle of Darrowshire", 60, CHROMIE, PAMELA, {
            step("use", E, 0.333, 0.783, "Darrowshire town square", "Place the Relic Bundle, keep Davil and Captain Redpath alive, defeat Redpath the Corrupted, then speak with Joseph and Pamela."),
        }, { after = { 5941 } }),
        quest(5942, "Hidden Treasures", 60, PAMELA, pin(E, 0.309, 0.778, "Joseph's Chest"), {
            step("object", E, 0.309, 0.778, "Joseph's Chest", "Use Joseph's Key on Joseph's Chest behind Pamela's house."),
        }, { after = { 5721 } }),
        quest(6021, "Zaeldarr the Outcast", 55, ALEN, ALEN, {
            step("kill", E, 0.231, 0.726, "Zaeldarr the Outcast", "Kill Zaeldarr the Outcast and take his head.", 12250),
        }),
        quest(5212, "The Flesh Does Not Lie", 60, BETINA, BETINA, {
            step("item", STRAT.map, STRAT.x, STRAT.y, "Stratholme", "Collect 20 Plagued Flesh Samples from the Scourge inside Stratholme."),
        }, { optional = true }),
        quest(5213, "The Active Agent", 60, BETINA, BETINA, {
            step("object", STRAT.map, STRAT.x, STRAT.y, "Stratholme ziggurat", "Search the Stratholme ziggurats for the Scourge Data. The reward Seal or Rune of the Dawn still lets Scourgestones drop."),
        }, { after = { 5212 }, optional = true }),
        quest(5529, "Plagued Hatchlings", 58, BETINA, BETINA, {
            step("kill", SCHOLO.map, SCHOLO.x, SCHOLO.y, "Plagued Hatchling", "Kill 20 Plagued Hatchlings in Scholomance.", 10678),
        }, { optional = true }),
        quest(5243, "Houses of the Holy", 60, LEONID, LEONID, {
            step("object", STRAT.map, STRAT.x, STRAT.y, "Stratholme crates", "Collect 5 Stratholme Holy Water from the supply crates."),
        }, { optional = true }),
        quest(5251, "The Archivist", 60, DUKE, DUKE, {
            step("kill", STRAT.map, STRAT.x, STRAT.y, "Archivist Galford", "Kill Archivist Galford and burn the Scarlet Archive in Stratholme.", 10811),
        }, { optional = true }),
        quest(5262, "The Truth Comes Crashing Down", 60, pin(STRAT.map, STRAT.x, STRAT.y, "Head of Balnazzar"), DUKE, {
            step("kill", STRAT.map, STRAT.x, STRAT.y, "Grand Crusader Dathrohan", "Loot the Head of Balnazzar in Stratholme and bring it to Duke Nicholas Zverenhoff.", 10812),
        }, { after = { 5251 }, optional = true }),
        quest(5263, "Above and Beyond", 60, DUKE, DUKE, {
            step("kill", STRAT.map, STRAT.x, STRAT.y, "Baron Rivendare", "Kill Baron Rivendare and take his head.", 10440),
        }, { after = { 5262 }, optional = true }),
        quest(5264, "Lord Maxwell Tyrosus", 60, DUKE, TYROSUS, {
            step("talk", E, 0.719, 0.484, "Lord Maxwell Tyrosus", "Speak with Lord Maxwell Tyrosus inside the chapel.", 11034),
        }, { after = { 5263 }, optional = true }),
        quest(5265, "The Argent Hold", 60, TYROSUS, HOLD, {
            step("object", E, 0.720, 0.484, "The Argent Hold", "Open the Argent Hold. Forever no longer gives the Classic weapon rewards, and the turn-in still pays Argent Dawn reputation."),
        }, { after = { 5264 }, optional = true }),
        quest(5513, "Mantles of the Dawn", 60, MANTLES, MANTLES, {
            step("item", E, 0.718, 0.502, "an Argent Dawn quartermaster", "At Revered, turn in 10 Argent Dawn Valor Tokens. Any of the three camps takes them."),
        }, { ids = { 5513, 5507, 5504 }, optional = true }),
        quest(5517, "Chromatic Mantle of the Dawn", 60, MANTLES, MANTLES, {
            step("item", E, 0.718, 0.502, "an Argent Dawn quartermaster", "At Exalted, turn in 25 Argent Dawn Valor Tokens. Any of the three camps takes them."),
        }, { ids = { 5517, 5521, 5524 }, after = { 5513, 5507, 5504 }, afterAny = true, optional = true }),
        quest(5218, "Felstone Field Cauldron", 53, FELSTONE, FELSTONE, {
            step("object", W, 0.372, 0.568, "Felstone Field Cauldron", "Buy a Vitreous Focuser from the camp alchemist if you do not have one. Then bring 6 Osseous Agitators, 4 Runecloth, and an Arcane Quickener (50 silver). Buy the Quickener last; it fades after 30 minutes."),
        }, { after = { 5217, 5230 }, afterAny = true, repeatable = true }),
        quest(5221, "Dalson's Tears Cauldron", 55, DALSON, DALSON, {
            step("object", W, 0.462, 0.519, "Dalson's Tears Cauldron", "Bring 5 Somatic Intensifiers, 4 Runecloth, and an Arcane Quickener (50 silver). Buy the Quickener last."),
        }, { after = { 5220, 5232 }, afterAny = true, repeatable = true }),
        quest(5224, "Writhing Haunt Cauldron", 55, WRITHING, WRITHING, {
            step("object", W, 0.530, 0.656, "Writhing Haunt Cauldron", "Bring 5 Somatic Intensifiers, 4 Runecloth, and an Arcane Quickener (50 silver). Buy the Quickener last."),
        }, { after = { 5223, 5234 }, afterAny = true, repeatable = true }),
        quest(5227, "Gahrron's Withering Cauldron", 58, GAHRRON, GAHRRON, {
            step("object", W, 0.625, 0.585, "Gahrron's Withering Cauldron", "Bring 4 Ectoplasmic Resonators, 4 Runecloth, and an Arcane Quickener (50 silver). Buy the Quickener last."),
        }, { after = { 5226, 5236 }, afterAny = true, repeatable = true }),
        quest(5510, "Minion's Scourgestones", 55, COMMISSION, COMMISSION, {
            step("item", W, 0.450, 0.660, "Plaguelands Scourge", "Hold Minion's Scourgestones until the unique quests are done, then turn in 20. Wear the Commission while you farm."),
        }, { ids = { 5402, 5408, 5510 }, after = { 5401 }, repeatable = true }),
        quest(5509, "Invader's Scourgestones", 55, COMMISSION, COMMISSION, {
            step("item", E, 0.736, 0.341, "Northdale", "Turn in 10 Invader's Scourgestones. Northdale, north of Light's Hope, is a dense farm."),
        }, { ids = { 5403, 5407, 5509 }, after = { 5401 }, repeatable = true }),
        quest(5508, "Corruptor's Scourgestones", 55, COMMISSION, COMMISSION, {
            step("item", W, 0.453, 0.692, "named Scourge and dungeon bosses", "Turn in 1 Corruptor's Scourgestone from a named Scourge or a Scholomance or Stratholme boss."),
        }, { ids = { 5404, 5406, 5508 }, after = { 5401 }, repeatable = true }),
        quest(5582, "Healthy Dragon Scale", 58, pin(SCHOLO.map, SCHOLO.x, SCHOLO.y, "Healthy Dragon Scale"), BETINA, {
            step("talk", E, 0.717, 0.499, "Betina Bigglezink", "Turn in a Healthy Dragon Scale from a Plagued Hatchling. This hand-in repeats.", 11035),
        }, { after = { 5529 }, repeatable = true, optional = true }),
    },
})
