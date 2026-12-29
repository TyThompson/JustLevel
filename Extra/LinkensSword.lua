-- Linken's Sword of Mastery. The 13-quest Linken chain in Un'Goro Crater,
-- Winterspring, Feralas, Tanaris, and Felwood. Starts at level 47 from A
-- Wrecked Raft. It's Dangerous to Go Alone awards Linken's Sword of Mastery
-- or Spirit of Aquementas, plus Linken's Boomerang.

local pin = JustLevelAttune.Pin
local step = JustLevelAttune.Step
local quest = JustLevelAttune.Quest
local publish = JustLevelAttune.Define

-- Keeps the written instructions on the card after the quest is accepted.
local function how(kind, map, x, y, where, detail, npcId, item)
    local row = step(kind, map, x, y, where, detail, npcId)
    row.instruction = true
    row.item = item
    if not npcId then
        row.target = false
    end
    return row
end

-- Un'Goro Crater
local RAFT = pin(1449, 0.630, 0.686, "A Wrecked Raft", 161505)
local PACK = pin(1449, 0.631, 0.691, "A Small Pack", 161504)
local LINKEN = pin(1449, 0.447, 0.081, "Linken", 8737)
local COLLIE = pin(1449, 0.419, 0.027, "J.D. Collie", 9117)

-- Winterspring / Tanaris / Felwood
local DONOVA = pin(1452, 0.313, 0.452, "Donova Snowden", 9298)
local GAERIYAN = pin(1446, 0.539, 0.233, "Gaeriyan", 9299)
local STONE = pin(1446, 0.538, 0.291, "A Conspicuous Gravestone", 148504)
local ERIDAN = pin(1448, 0.514, 0.815, "Eridan Bluewind", 9116)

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
        quest(3844, "It's a Secret to Everybody", 52, RAFT, PACK, nil, {
            note = "Look around the pond for a clue. A Small Pack sits in the water just south of the raft.",
        }),
        quest(3845, "It's a Secret to Everybody", 52, PACK, LINKEN, {
            how("use", 1449, 0.631, 0.691, "A Small Pack",
                "Open A Small Pack for the Large Compass, Curled Map Parchment, and Lion-headed Key, then take them to Linken at Marshal's Refuge.",
                nil, { id = 11107, name = "A Small Pack" }),
        }),
        quest(3908, "It's a Secret to Everybody", 52, LINKEN, DONOVA, nil, {
            note = "Linken gives Linken's Training Sword. Take it to Donova Snowden in Winterspring.",
        }),
        quest(3909, "The Videre Elixir", 52, DONOVA, DONOVA, {
            how("use", 1444, 0.451, 0.256, "Gregan Brewspewer",
                "Find Gregan Brewspewer in northern Feralas and buy Bait from him.", 7775,
                { id = 11141, name = "Bait" }),
            how("use", 1444, 0.446, 0.105, "Miblon Snarltooth",
                "Place the Bait in front of Miblon Snarltooth so he leaves the Evoroot.", 9467,
                { id = 11141, name = "Bait" }),
            how("object", 1444, 0.446, 0.102, "Evoroot",
                "Loot Evoroot from the plants behind Miblon Snarltooth.", 164798),
            how("use", 1444, 0.451, 0.256, "Gregan Brewspewer",
                "Give Evoroot to Gregan Brewspewer for the Videre Elixir, then return to Donova Snowden. Keep the spare elixirs for the next quest.", 7775),
        }),
        quest(3912, "Meet at the Grave", 52, DONOVA, GAERIYAN, {
            how("use", 1446, 0.538, 0.291, "Gadgetzan graveyard",
                "Drink the Videre Elixir at the graveyard outside Gadgetzan. It kills you; that is intended. Keep Linken's Tempered Sword in your bags.",
                nil, { id = 11243, name = "Videre Elixir" }),
        }, {
            turninNote = "Stay a ghost and go north to Gaeriyan. Turn this in and accept A Grave Situation before you resurrect.",
        }),
        quest(3913, "A Grave Situation", 52, GAERIYAN, STONE, nil, {
            note = "Resurrect, then use A Conspicuous Gravestone. Keep Linken's Tempered Sword in your bags.",
        }),
        quest(3914, "Linken's Sword", 52, STONE, LINKEN, nil, {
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
        }),
        quest(4005, "Aquementas", 54, ERIDAN, COLLIE, {
            how("use", 1446, 0.704, 0.499, "Aquementas",
                "Take everything out of Eridan's Supplies: the Book of Aquor, Silvery Claws, and Irontree Heart. Use the book inside the stone circle near Lost Rigger Cove in Tanaris to summon Aquementas.",
                9453, { id = 11169, name = "Book of Aquor" }),
            how("kill", 1446, 0.704, 0.499, "Aquementas",
                "Stay inside the circle until Aquementas turns hostile. The Silver Totem of Aquementas appears in your bags. Fight off Aquementas (level 54, immune to Frost), then take the totem to J.D. Collie.", 9453),
        }),
        quest(3961, "Linken's Adventure", 54, COLLIE, LINKEN, nil, {
            note = "Take the Silver Totem of Aquementas from J.D. Collie to Linken.",
        }),
        quest(3962, "It's Dangerous to Go Alone", 56, LINKEN, LINKEN, {
            how("kill", 1449, 0.494, 0.493, "Blazerunner",
                "Elite group fight at Fire Plume Ridge. Strong level 53+ players have soloed it. Equip the Silver Totem of Aquementas in your off-hand, use it to dispel Blazerunner's Aura, swap back to your weapon, and use the totem again if the aura returns. Fight with your back to a wall so his knockback does not throw you into the lava.", 9376,
                { id = 11522, name = "Silver Totem of Aquementas" }),
            how("object", 1449, 0.503, 0.500, "Ornate Chest",
                "Loot Golden Flame from the Ornate Chest in the cave, then return to Linken.", 164910),
        }, {
            turninNote = "Turn in to Linken. Choose Linken's Sword of Mastery or Spirit of Aquementas. Linken's Boomerang is awarded either way.",
        }),
    },
})
