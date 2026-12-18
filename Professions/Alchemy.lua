-- Trainers, books, and rank quests for Alchemy.
local pin = JustLevelProfessions.Pin
local A, H, B = "Alliance", "Horde", "Both"

JustLevelProfessions.Define("Alchemy", {
    pin("Alchemist Narett", "Dustwallow", 0.640, 0.476, "Theramore", A, 150),
    pin("Jaxin Chong", "Stranglethorn", 0.280, 0.780, "Booty Bay", B, 150),
    pin("Kylanna", "Ashenvale", 0.508, 0.671, "Silverwind Refuge", A, 150),
    pin("Lilyssia Nightbreeze", "Stormwind", 0.555, 0.854, "Stormwind", A, 150),
    pin("Tally Berryfizz", "Ironforge", 0.672, 0.542, "Ironforge", A, 150),
    pin("Ainethil", "Darnassus", 0.555, 0.231, "Darnassus", A, 225),
    pin("Linzy Blackbolt", "Alterac", 0.187, 0.624, "Dalaran", A, 225),
    pin("Patricia Egan", "Alterac", 0.187, 0.624, "Dalaran", A, 225),
    pin("Sylvanna Forestmoon", "Darnassus", 0.561, 0.243, "Darnassus", A, 225),
    -- Artisan trainers teach only the 225-300 bracket (only=300), not Expert.
    pin("Kylanna Windwhisper", "Feralas", 0.326, 0.437, "Feathermoon Stronghold", A, nil, 300),
    pin("Master Mycologist Shurome", "Felwood", 0.515, 0.819, "Emerald Sanctuary", B, nil, 300),
    pin("Bena Winterhoof", "ThunderBluff", 0.466, 0.332, "Thunder Bluff", H, 150),
    pin("Doctor Marsh", "Undercity", 0.516, 0.754, "Undercity", H, 150),
    pin("Serge Hinott", "Hillsbrad", 0.615, 0.192, "Tarren Mill", H, 150),
    pin("Yelmak", "Orgrimmar", 0.564, 0.338, "Orgrimmar", H, 150),
    pin("Doctor Herbert Halsey", "Undercity", 0.478, 0.733, "the Apothecarium", H, 225),
    pin("Rogvar", "Swamp", 0.483, 0.555, "Stonard", H, nil, 300),
})
