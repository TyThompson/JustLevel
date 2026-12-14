-- Trainers, books, and rank quests for Cooking.
local pin = JustLevelProfessions.Pin
local A, H, B = "Alliance", "Horde", "Both"

JustLevelProfessions.Define("Cooking", {
    pin("Alegorn", "Darnassus", 0.489, 0.213, "Darnassus", A, 150),
    pin("Cook Ghilm", "DunMorogh", 0.684, 0.545, "Gol'Bolar Quarry", A, 150),
    pin("Crystal Boughman", "Redridge", 0.177, 0.436, "Lakeshire", A, 150),
    pin("Daryl Riknussun", "Ironforge", 0.604, 0.381, "Ironforge", A, 150),
    pin("Gremlock Pilsnor", "DunMorogh", 0.476, 0.524, "Kharanos", A, 150),
    pin("Hnaz Blunderflame", "Hyjal", 0.156, 0.502, "Elderwild", A, 150),
    pin("Katherine Lee", "Alterac", 0.125, 0.657, "Dalaran", A, 150),
    pin("Nyalah Brightfire", "Zephras", 0.606, 0.727, "Valanaar", B, 150),
    pin("Stephen Ryback", "Stormwind", 0.783, 0.531, "Stormwind", A, 150),
    pin("Tomas", "Elwynn", 0.443, 0.660, "Goldshire", A, 150),
    pin("Zarrin", "Teldrassil", 0.571, 0.612, "Dolanaar", A, 150),
    pin("Zerril Softbreeze", "Zephras", 0.438, 0.439, "Shen'dar Village", B, 150),
    pin("Aska Mistrunner", "ThunderBluff", 0.510, 0.523, "Thunder Bluff", H, 150),
    pin("Cook Torka", "Durotar", 0.511, 0.425, "Razor Hill", H, 150),
    pin("Duhng", "Barrens", 0.552, 0.318, "the Crossroads", H, 150),
    pin("Eunice Burch", "Undercity", 0.626, 0.448, "Undercity", H, 150),
    pin("Gorg", "Riverglades", 0.588, 0.445, "Rog'mar", H, 150),
    pin("Mudduk", "Stranglethorn", 0.314, 0.280, "Grom'gol", H, 150),
    pin("Ortak Lomgok", "Hyjal", 0.132, 0.528, "Elderwild", H, 150),
    pin("Pyall Silentstride", "Mulgore", 0.451, 0.615, "Bloodhoof Village", H, 150),
    pin("William Pickman", "Tirisfal", 0.618, 0.515, "Brill", H, 150),
    pin("Zamja", "Orgrimmar", 0.574, 0.538, "Orgrimmar", H, 150),
    pin("Shandrina", "Ashenvale", 0.495, 0.670, "Silverwind Refuge", A, nil, 225, "buy", "Expert Cookbook"),
    pin("Wulan", "Desolace", 0.261, 0.697, "Shadowprey Village", H, nil, 225, "buy", "Expert Cookbook"),
    -- Clamlette Surprise (6610). Artisan Cooking; Quest Guide only at 225 skill and level 35.
    -- Guide emits accept (Talk to Dirge) first, then the quest card with bag reagents
    -- so players can gather on the long trip to Gadgetzan.
    pin("Dirge Quikcleave", "Tanaris", 0.526, 0.279, "Gadgetzan", B, nil, 300, "talk", nil, nil, 6610, "Clamlette Surprise"),
}, {
    [150] = { skill = 50, level = 10 },
    [225] = { skill = 125 },
    [300] = { skill = 225, level = 35 },
})
