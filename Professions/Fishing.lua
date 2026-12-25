-- Trainers, books, and rank quests for Fishing.
local pin = JustLevelProfessions.Pin
local A, H, B = "Alliance", "Horde", "Both"

JustLevelProfessions.Define("Fishing", {
    pin("Androl Oakhand", "Teldrassil", 0.558, 0.935, "Rut'theran Village", A, 150),
    pin("Arnold Leland", "Stormwind", 0.551, 0.696, "Stormwind", A, 150),
    pin("Astaia", "Darnassus", 0.475, 0.565, "Darnassus", A, 150),
    pin("Baelann Swiftcurrent", "Zephras", 0.632, 0.757, "Valanaar", B, 150),
    pin("Brannock", "Feralas", 0.322, 0.414, "Feathermoon Stronghold", A, 150),
    pin("Donald Rabonne", "Hillsbrad", 0.503, 0.643, "Southshore", A, 150),
    pin("Fenn Fairweather", "Zephras", 0.450, 0.484, "Shen'dar Village", B, 150),
    pin("Grimnur Stonebrand", "Ironforge", 0.485, 0.062, "Ironforge", A, 150),
    pin("Harold Riggs", "Wetlands", 0.082, 0.583, "Menethil Harbor", A, 150),
    pin("Hunter Moore", "Hillsbrad", 0.540, 0.806, "Hillsbrad Foothills", A, 150),
    pin("Krix", "Riverglades", 0.793, 0.547, "Powderfuse Port", B, 150),
    pin("Lee Brown", "Elwynn", 0.476, 0.623, "Goldshire", A, 150),
    pin("Matthew Hooper", "Redridge", 0.215, 0.510, "Lakeshire", A, 150),
    pin("Myizz Luckycatch", "Stranglethorn", 0.275, 0.772, "Booty Bay", B, 150),
    pin("Paxton Ganter", "DunMorogh", 0.356, 0.404, "Iceflow Lake", A, 150),
    pin("Warg Deepwater", "LochModan", 0.405, 0.394, "Loch Modan", A, 150),
    pin("Armand Cromwell", "Undercity", 0.810, 0.295, "Undercity", H, 150),
    pin("Clyde Kellen", "Tirisfal", 0.671, 0.510, "Brightwater Lake", H, 150),
    pin("Kah Mistrunner", "ThunderBluff", 0.564, 0.476, "Thunder Bluff", H, 150),
    pin("Katoom the Angler", "Hinterlands", 0.805, 0.815, "Revantusk Village", H, 150),
    pin("Kil'Hiwana", "Ashenvale", 0.107, 0.335, "Zoram'gar", H, 150),
    pin("Lau'Tiki", "Durotar", 0.532, 0.815, "Sen'jin Village", H, 150),
    pin("Lui'Mala", "Desolace", 0.227, 0.727, "Shadowprey Village", H, 150),
    pin("Lumak", "Orgrimmar", 0.697, 0.293, "Orgrimmar", H, 150),
    pin("Uthan Stillwater", "Mulgore", 0.442, 0.639, "Bloodhoof Village", H, 150),
    pin("Old Man Heming", "Stranglethorn", 0.275, 0.770, "Booty Bay", B, nil, 225, "buy", "Expert Fishing - The Bass and You"),
    -- Nat Pagle, Angler Extreme (6607). Artisan Fishing; Quest Guide only at 225 skill and level 35.
    -- The quest card lists each fish and its catch location. Clicking a location
    -- waypoints that fish, not the whole list.
    pin("Nat Pagle", "Dustwallow", 0.585, 0.598, "Dustwallow Marsh", B, nil, 300, "talk", nil, nil, 6607, "Nat Pagle, Angler Extreme"),
}, {
    [150] = { skill = 50, level = 10 },
    [225] = { skill = 125, level = 20 },
    [300] = { skill = 225, level = 35 },
})
