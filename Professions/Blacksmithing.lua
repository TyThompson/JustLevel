-- Trainers, books, and rank quests for Blacksmithing.
local pin = JustLevelProfessions.Pin
local A, H, B = "Alliance", "Horde", "Both"

JustLevelProfessions.Define("Blacksmithing", {
    pin("Clarise Gnarltree", "Duskwood", 0.740, 0.481, "Darkshire", A, 150),
    pin("Daeann Steelwind", "Zephras", 0.654, 0.800, "Valanaar", B, 150),
    pin("Rotgath Stonebeard", "Ironforge", 0.512, 0.432, "Ironforge", A, 150),
    pin("Therum Deepforge", "Stormwind", 0.634, 0.370, "Stormwind", A, 150),
    pin("Alard Schmied", "Alterac", 0.197, 0.632, "Dalaran", A, 225),
    pin("Bengus Deepforge", "Ironforge", 0.516, 0.424, "Ironforge", A, 225),
    -- Artisan only. up=300 would steal Expert near Booty Bay / EK Horde.
    pin("Brikk Keencraft", "Stranglethorn", 0.290, 0.755, "Booty Bay", B, nil, 300),
    pin("Angus Hammerhand", "Tirisfal", 0.212, 0.458, "Bandarion Keep", H, 150),
    pin("James Van Brunt", "Undercity", 0.616, 0.302, "Undercity", H, 150),
    pin("Karn Stonehoof", "ThunderBluff", 0.397, 0.555, "Thunder Bluff", H, 150),
    pin("Snarl", "Orgrimmar", 0.798, 0.234, "Orgrimmar", H, 150),
    pin("Traugh", "Barrens", 0.512, 0.288, "the Crossroads", H, 150),
    pin("Saru Steelfury", "Orgrimmar", 0.824, 0.235, "Orgrimmar", H, 225),
})
