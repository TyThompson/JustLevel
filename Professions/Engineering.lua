-- Trainers, books, and rank quests for Engineering.
local pin = JustLevelProfessions.Pin
local A, H, B = "Alliance", "Horde", "Both"

JustLevelProfessions.Define("Engineering", {
    pin("Finbus Geargrind", "Duskwood", 0.775, 0.486, "Darkshire", A, 150),
    pin("Lilliam Sparkspindle", "Stormwind", 0.620, 0.306, "Stormwind", A, 150),
    pin("Trixie Quikswitch", "Ironforge", 0.682, 0.442, "Ironforge", A, 150),
    pin("Springspindle Fizzlegear", "Ironforge", 0.688, 0.452, "Ironforge", A, 225),
    -- Artisan only. up=300 would steal Expert away from Springspindle / Roxxik.
    pin("Buzzek Bracketswing", "Tanaris", 0.522, 0.276, "Gadgetzan", B, nil, 300),
    pin("Kaylaena Springwhisper", "Hyjal", 0.602, 0.614, "Mount Hyjal", B, nil, 300),
    pin("Franklin Lloyd", "Undercity", 0.765, 0.750, "Undercity", H, 150),
    pin("Nogg", "Orgrimmar", 0.758, 0.252, "Orgrimmar", H, 150),
    pin("Roxxik", "Orgrimmar", 0.760, 0.250, "Orgrimmar", H, 225),
})
