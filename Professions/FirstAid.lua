-- Trainers, books, and rank quests for First Aid.
local pin = JustLevelProfessions.Pin
local A, H, B = "Alliance", "Horde", "Both"

JustLevelProfessions.Define("First Aid", {
    pin("Angelique Butler", "Alterac", 0.171, 0.610, "Dalaran", A, 150),
    pin("Byancie", "Teldrassil", 0.554, 0.569, "Dolanaar", A, 150),
    pin("Dannelor", "Darnassus", 0.515, 0.137, "Darnassus", A, 150),
    pin("Fremal Doohickey", "Wetlands", 0.108, 0.611, "Menethil Harbor", A, 150),
    pin("Melasa Fairmend", "Zephras", 0.631, 0.726, "Valanaar", B, 150),
    pin("Michelle Belle", "Elwynn", 0.434, 0.657, "Goldshire", A, 150),
    pin("Naleeia Tattermend", "Zephras", 0.431, 0.463, "Shen'dar Village", B, 150),
    pin("Nissa Firestone", "Ironforge", 0.548, 0.586, "Ironforge", A, 150),
    pin("Shaina Fuller", "Stormwind", 0.529, 0.449, "Stormwind", A, 150),
    pin("Thamner Pol", "DunMorogh", 0.472, 0.526, "Kharanos", A, 150),
    pin("Arnok", "Orgrimmar", 0.340, 0.843, "Orgrimmar", H, 150),
    pin("Mary Edras", "Undercity", 0.735, 0.555, "Undercity", H, 150),
    pin("Nurse Neela", "Tirisfal", 0.618, 0.528, "Brill", H, 150),
    pin("Pand Stonebinder", "ThunderBluff", 0.292, 0.217, "Thunder Bluff", H, 150),
    pin("Rawrk", "Durotar", 0.540, 0.420, "Razor Hill", H, 150),
    pin("Vira Younghoof", "Mulgore", 0.462, 0.648, "Bloodhoof Village", H, 150),
    pin("Deneb Walker", "Arathi", 0.270, 0.588, "Stromgarde Keep", A, nil, 225, "buy", "Expert First Aid - Under Wraps"),
    pin("Balai Lok'Wein", "Dustwallow", 0.365, 0.305, "Brackenwall Village", H, nil, 225, "buy", "Expert First Aid - Under Wraps"),
    pin("Doctor Gustaf VanHowzen", "Dustwallow", 0.675, 0.488, "Theramore", A, nil, 300, "talk"),
    pin("Doctor Gregory Victor", "Arathi", 0.735, 0.369, "Hammerfall", H, nil, 300, "talk"),
}, {
    [150] = { skill = 50, level = 10 },
    [225] = { skill = 125 },
    [300] = { skill = 225, level = 35 },
})
