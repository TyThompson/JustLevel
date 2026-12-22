-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "kroldok",
    name = "Krol'dok Stronghold",
    aliases = { "kroldok", "krol'dok", "krol dok", "stronghold" },
    minLevel = 40,
    -- Bring Me His Head is quest level 46 and unlocks the dungeon quests.
    maxLevel = 46,
    -- 17780 is the Riverglades stronghold area. QuestieDB files the dungeon
    -- quests and the interior spawns under 16842.
    areas = { 17780, 16842 },
    outside = {
        -- Alliance: Farholde Keep, then Twilight's Shroud. Eye of Mugg and
        -- Twilight Mementos wait on Bring Me His Head. Tome of Twilight waits
        -- on A Small Favor. Saving Sunnyglade is not on either chain.
        94879, 94881, 94907, 94886, 94888, 94889, 94890,
        -- Horde: Krom'rosh through Bolder'ok and Twilight's Shroud. A Token of
        -- Vengeance waits on Bring Me His Head. Eye of Mugg and Tome of
        -- Twilight wait on It Is Time, Brother....
        93786, 93787, 94483, 94672, 94680, 94727, 95417, 95601, 95602,
        95427, 95418, 95420, 95424, 95425, 95428, 94744, 94745, 94748,
        94768, 95278,
    },
    entrances = {
        { map = 2548, x = 0.3745, y = 0.373, where = "the Riverglades" },
    },
})
