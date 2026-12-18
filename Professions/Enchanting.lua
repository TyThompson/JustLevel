-- Trainers, books, and rank quests for Enchanting.
local pin = JustLevelProfessions.Pin
local A, H, B = "Alliance", "Horde", "Both"

JustLevelProfessions.Define("Enchanting", {
    pin("Gimble Thistlefuzz", "Ironforge", 0.602, 0.456, "Ironforge", A, 150),
    pin("Lucan Cordell", "Stormwind", 0.529, 0.743, "Stormwind", A, 150),
    pin("Taladan", "Darnassus", 0.586, 0.136, "Darnassus", A, 150),
    pin("Xylinnia Starshine", "Feralas", 0.316, 0.442, "Feathermoon Stronghold", A, 150),
    pin("Kitta Firewind", "Elwynn", 0.649, 0.707, "the Tower of Azora", A, 225),
    pin("Melanie Sable", "Riverglades", 0.662, 0.833, "Farholde Keep", A, 225),
    pin("Vanessa Sellers", "Alterac", 0.168, 0.624, "Dalaran", A, 225),
    -- Annora stands inside Uldaman. The pin is the Badlands entrance.
    -- Artisan only. up=300 would steal Expert for nearby EK players.
    pin("Annora", "Badlands", 0.446, 0.121, "Uldaman", B, nil, 300, "train", nil, true),
    pin("Godan", "Orgrimmar", 0.536, 0.383, "Orgrimmar", H, 150),
    pin("Lavinia Crowe", "Undercity", 0.625, 0.613, "Undercity", H, 150),
    pin("Teg Dawnstrider", "ThunderBluff", 0.452, 0.385, "Thunder Bluff", H, 150),
    pin("Hgarth", "Stonetalon", 0.492, 0.572, "Sun Rock Retreat", H, 225),
})
