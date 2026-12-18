-- Trainers, books, and rank quests for Tailoring.
local pin = JustLevelProfessions.Pin
local A, H, B = "Alliance", "Horde", "Both"

JustLevelProfessions.Define("Tailoring", {
    pin("Grarnik Goodstitch", "Stranglethorn", 0.286, 0.768, "Booty Bay", B, 150),
    pin("Jormund Stonebrow", "Ironforge", 0.440, 0.304, "Ironforge", A, 150),
    pin("Me'lynn", "Darnassus", 0.626, 0.226, "Darnassus", A, 150),
    pin("Othesia Evengale", "Zephras", 0.644, 0.811, "Valanaar", B, 150),
    pin("Sellandus", "Stormwind", 0.523, 0.834, "Stormwind", A, 150),
    pin("Taleen Shimmerthread", "Zephras", 0.448, 0.443, "Shen'dar Village", B, 150),
    pin("Charles Worth", "Alterac", 0.179, 0.607, "Dalaran", A, 225),
    pin("Georgio Bolero", "Stormwind", 0.533, 0.817, "Stormwind", A, 225),
    -- Artisan only. up=300 would steal Expert from Georgio / Charles.
    pin("Timothy Worthington", "Dustwallow", 0.662, 0.516, "Theramore", A, nil, 300),
    pin("Magar", "Orgrimmar", 0.637, 0.500, "Orgrimmar", H, 150),
    pin("Mahani", "Barrens", 0.448, 0.595, "Camp Taurajo", H, 150),
    pin("Rhiannon Davis", "Undercity", 0.704, 0.296, "Undercity", H, 150),
    pin("Tepa", "ThunderBluff", 0.439, 0.448, "Thunder Bluff", H, 150),
    pin("Josef Gregorian", "Undercity", 0.708, 0.306, "Undercity", H, 225),
    -- Artisan only. up=300 would steal Expert from Josef for most Horde origins.
    pin("Daryl Stack", "Hillsbrad", 0.636, 0.208, "Tarren Mill", H, nil, 300),
})
