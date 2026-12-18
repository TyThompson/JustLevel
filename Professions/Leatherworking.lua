-- Trainers, books, and rank quests for Leatherworking.
local pin = JustLevelProfessions.Pin
local A, H, B = "Alliance", "Horde", "Both"

JustLevelProfessions.Define("Leatherworking", {
    pin("Aayndia Floralwind", "Ashenvale", 0.359, 0.521, "Astranaar", A, 150),
    pin("Emerii Tallgust", "Zephras", 0.638, 0.807, "Valanaar", B, 150),
    pin("Faldron", "Darnassus", 0.644, 0.216, "Darnassus", A, 150),
    pin("Fimble Finespindle", "Ironforge", 0.398, 0.335, "Ironforge", A, 150),
    pin("Simon Tanner", "Stormwind", 0.719, 0.627, "Stormwind", A, 150),
    pin("Telonis", "Darnassus", 0.646, 0.215, "Darnassus", A, 225),
    -- Artisan only. up=300 would steal Expert from Telonis.
    pin("Drakk Stonehand", "Hinterlands", 0.134, 0.434, "Aerie Peak", A, nil, 300),
    pin("Arthur Moore", "Undercity", 0.706, 0.585, "Undercity", H, 150),
    pin("Brawn", "Stranglethorn", 0.314, 0.288, "Grom'gol", H, 150),
    pin("Karolek", "Orgrimmar", 0.626, 0.448, "Orgrimmar", H, 150),
    pin("Krulmoo Fullmoon", "Barrens", 0.449, 0.595, "Camp Taurajo", H, 150),
    pin("Narv Hidecrafter", "Desolace", 0.552, 0.563, "Ghost Walker Post", H, 150),
    pin("Tarn", "ThunderBluff", 0.425, 0.430, "Thunder Bluff", H, 150),
    pin("Una", "ThunderBluff", 0.417, 0.427, "Thunder Bluff", H, 225),
    -- Artisan only. up=300 would steal Expert from Una for most Horde origins.
    pin("Hahrana Ironhide", "Feralas", 0.744, 0.431, "Camp Mojache", H, nil, 300),
})
