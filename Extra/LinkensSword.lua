-- Linken's Sword of Mastery. The 13-quest Linken chain in Un'Goro Crater,
-- Winterspring, Feralas, Tanaris, and Felwood. Starts at level 47 from A
-- Wrecked Raft. It's Dangerous to Go Alone awards Linken's Sword of Mastery
-- or Spirit of Aquementas, plus Linken's Boomerang.

local pin = JustLevelAttune.Pin
local step = JustLevelAttune.Step
local quest = JustLevelAttune.Quest
local publish = JustLevelAttune.Define

-- Un'Goro Crater
local RAFT = pin(1449, 0.630, 0.686, "A Wrecked Raft", 161505)
local PACK = pin(1449, 0.631, 0.691, "A Small Pack", 161504)
local LINKEN = pin(1449, 0.447, 0.081, "Linken", 8737)
local COLLIE = pin(1449, 0.419, 0.027, "J.D. Collie", 9117)
local BLAZE = pin(1449, 0.494, 0.493, "Blazerunner", 9376)
local CHEST = pin(1449, 0.503, 0.500, "Ornate Chest", 164910)

-- Winterspring / Feralas
local DONOVA = pin(1452, 0.313, 0.452, "Donova Snowden", 9298)
local GREGAN = pin(1444, 0.451, 0.256, "Gregan Brewspewer", 7775)
local MIBLON = pin(1444, 0.446, 0.105, "Miblon Snarltooth", 9467)
local EVOROOT = pin(1444, 0.446, 0.102, "Evoroot", 164798)

-- Tanaris
local GRAVE = pin(1446, 0.538, 0.291, "Gadgetzan graveyard", nil)
local GAERIYAN = pin(1446, 0.539, 0.233, "Gaeriyan", 9299)
local STONE = pin(1446, 0.538, 0.291, "A Conspicuous Gravestone", 148504)
local CIRCLE = pin(1446, 0.704, 0.499, "Aquementas", 9453)

-- Felwood
local ERIDAN = pin(1448, 0.514, 0.815, "Eridan Bluewind", 9116)
local FELPAW = pin(1448, 0.526, 0.846, "Felpaw Wolf", 8959)
local IRONTREE = pin(1448, 0.479, 0.254, "Irontree Stomper", 7139)

publish({
    id = "linkens-sword",
    group = "Extra",
    name = "Linken's Sword of Mastery",
    blurb = "Level 47 · Sword of Mastery · Un'Goro",
    search = "Linken's Sword of Mastery Linken Linken's Sword Zelda sword Blazerunner Aquementas It's a Secret to Everybody It's Dangerous to Go Alone Linken's Boomerang Spirit of Aquementas Donova Snowden Videre Elixir Silver Totem of Aquementas Golden Flame",
    aliases = {
        "linken", "linken's sword", "linkens sword", "zelda sword",
        "blazerunner", "aquementas", "secret to everybody",
        "dangerous to go alone", "linken's boomerang", "linkens boomerang",
    },
    icon = "Interface\\Icons\\INV_Sword_39",
    item = 11902,
    itemFinishes = true,
    finishItems = { 11902, 11904 },
    level = 47,
    quests = {
        quest(3844, "It's a Secret to Everybody", 52, RAFT, PACK, {
            step("object", 1449, 0.631, 0.691, "A Small Pack",
                "Look around the pond for a clue. A Small Pack sits in the water just south of the raft.", 161504),
        }, {
            note = "Starts at level 47 from A Wrecked Raft in the southeast pond.",
        }),
        quest(3845, "It's a Secret to Everybody", 52, PACK, LINKEN, {
            step("use", 1449, 0.631, 0.691, "A Small Pack",
                "Open A Small Pack for the Large Compass, Curled Map Parchment, and Lion-headed Key, then take them to Linken at Marshal's Refuge.", 161504),
        }, {
            item = { id = 11107, name = "A Small Pack" },
            note = "A Small Pack holds the compass, map, and key. Turn them in to Linken.",
        }),
        quest(3908, "It's a Secret to Everybody", 52, LINKEN, DONOVA, nil, {
            item = { id = 11133, name = "Linken's Training Sword" },
            note = "Linken gives Linken's Training Sword. Take it to Donova Snowden in Winterspring.",
        }),
        quest(3909, "The Videre Elixir", 52, DONOVA, DONOVA, {
            step("use", 1444, 0.451, 0.256, "Gregan Brewspewer",
                "Find Gregan Brewspewer in northern Feralas and buy Bait from him.", 7775),
            step("use", 1444, 0.446, 0.105, "Miblon Snarltooth",
                "Place the Bait in front of Miblon Snarltooth so he leaves the Evoroot.", 9467),
            step("object", 1444, 0.446, 0.102, "Evoroot",
                "Loot Evoroot from the plants behind Miblon Snarltooth.", 164798),
            step("use", 1444, 0.451, 0.256, "Gregan Brewspewer",
                "Give Evoroot to Gregan Brewspewer for the Videre Elixir, then return to Donova Snowden.", 7775),
        }, {
            item = { id = 11243, name = "Videre Elixir" },
            note = "Donova sends you to Gregan Brewspewer. Bring the Videre Elixir back to her.",
        }),
        quest(3912, "Meet at the Grave", 52, DONOVA, GAERIYAN, {
            step("use", 1446, 0.538, 0.291, "Gadgetzan graveyard",
                "Drink the Videre Elixir at the graveyard outside Gadgetzan. It kills you; that is intended."),
            step("use", 1446, 0.539, 0.233, "Gaeriyan",
                "As a ghost, go north to Gaeriyan.", 9299),
        }, {
            item = { id = 11243, name = "Videre Elixir" },
            note = "Donova gives Linken's Tempered Sword. Drink the elixir at the graveyard, then speak with Gaeriyan as a ghost.",
        }),
        quest(3913, "A Grave Situation", 52, GAERIYAN, STONE, nil, {
            note = "Resurrect, then use A Conspicuous Gravestone. Keep Linken's Tempered Sword in your bags.",
        }),
        quest(3914, "Linken's Sword", 52, STONE, LINKEN, nil, {
            item = { id = 11162, name = "Linken's Superior Sword" },
            note = "The gravestone gives Linken's Superior Sword. Deliver it to Linken.",
        }),
        quest(3941, "A Gnome's Assistance", 52, LINKEN, COLLIE, nil, {
            note = "Linken sends you to J.D. Collie in the Marshal's Refuge cave.",
        }),
        quest(3942, "Linken's Memory", 54, COLLIE, ERIDAN, nil, {
            note = "J.D. Collie sends you to Eridan Bluewind in southern Felwood.",
        }),
        quest(4084, "Silver Heart", 54, ERIDAN, ERIDAN, {
            step("kill", 1448, 0.526, 0.846, "Felpaw Wolf",
                "Collect 11 Silvery Claws from Felpaw wolves and scavengers, Angerclaw bears, Death Howl, and Mongress.", 8959),
            step("kill", 1448, 0.479, 0.254, "Irontree Stomper",
                "Collect 1 Irontree Heart from Irontree Stompers and Wanderers.", 7139),
        }, {
            note = "Turn the claws and heart in to Eridan Bluewind.",
        }),
        quest(4005, "Aquementas", 54, ERIDAN, COLLIE, {
            step("use", 1446, 0.704, 0.499, "Book of Aquor",
                "Open Eridan's Supplies for the Book of Aquor. Use the book at the stone circle in Tanaris to summon Aquementas."),
            step("kill", 1446, 0.704, 0.499, "Aquementas",
                "Kill Aquementas (level 54) and loot the Silver Totem of Aquementas, then take it to J.D. Collie.", 9453),
        }, {
            item = { id = 11617, name = "Eridan's Supplies" },
            note = "Eridan gives Eridan's Supplies. Summon Aquementas in Tanaris and bring the totem to J.D. Collie.",
        }),
        quest(3961, "Linken's Adventure", 54, COLLIE, LINKEN, nil, {
            item = { id = 11522, name = "Silver Totem of Aquementas" },
            note = "Take the Silver Totem of Aquementas from J.D. Collie to Linken.",
        }),
        quest(3962, "It's Dangerous to Go Alone", 56, LINKEN, LINKEN, {
            step("kill", 1449, 0.494, 0.493, "Blazerunner",
                "Elite group fight at Fire Plume Ridge. Strong level 53+ players have soloed it. Equip the Silver Totem of Aquementas, use it to dispel Blazerunner's Aura, swap back to your weapon, and use the totem again if the aura returns. Fight with your back to a wall so his knockback does not throw you into the lava.", 9376),
            step("object", 1449, 0.503, 0.500, "Ornate Chest",
                "Loot Golden Flame from the Ornate Chest in the cave, then return to Linken. Choose Linken's Sword of Mastery or Spirit of Aquementas. Linken's Boomerang is awarded either way.", 164910),
        }, {
            item = { id = 11522, name = "Silver Totem of Aquementas" },
            note = "Choose Linken's Sword of Mastery or Spirit of Aquementas. Linken's Boomerang is awarded either way.",
        }),
    },
})
