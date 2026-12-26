-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
-- Krol'dok Moulding drops from Tunk inside, so that pickup waits until after the door.
-- Key Ingredients stays outside: gather 4 Thick Leather and 12 Iron Bars before entering again.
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
        -- Alliance: Saving Sunnyglade, Farholde Keep, then Twilight's Shroud.
        -- Curios of Curiosity waits on that chain plus Twilight Mementos and
        -- Lingering Essence. Key Ingredients follows Krol'dok Moulding.
        -- Eye of Mugg and Tome of Twilight stay dungeon pickups.
        94877, 94879, 94881, 94907, 94886, 94888, 94889, 94890,
        94983, 94997, 94998, 94981,
        -- Horde: Krom'rosh through Bolder'ok and Twilight's Shroud. A Token of
        -- Vengeance waits on Bring Me His Head. Eye of Mugg and Tome of
        -- Twilight wait on It Is Time, Brother.... Key Ingredients follows
        -- the Horde Krol'dok Moulding.
        93786, 93787, 94483, 94672, 94680, 94727, 95417, 95601, 95602,
        95427, 95418, 95420, 95424, 95425, 95428, 94744, 94745, 94748,
        94768, 95278, 94974,
    },
    -- Forever Key Ingredients: 4 Thick Leather (4304) and 12 Iron Bars (3575).
    -- Alliance 94981 and Horde 94974. Counts come from the character's bags.
    prep = {
        {
            quest = 94981,
            after = 94980,
            faction = "Alliance",
            npcId = 259250,
            map = 2548,
            x = 0.645,
            y = 0.820,
            where = "Alphonse Dumas",
            items = {
                { id = 4304, need = 4, name = "Thick Leather" },
                { id = 3575, need = 12, name = "Iron Bars" },
            },
        },
        {
            quest = 94974,
            after = 94973,
            faction = "Horde",
            npcId = 256657,
            map = 2548,
            x = 0.599,
            y = 0.460,
            where = "Kreza Darkthorn",
            items = {
                { id = 4304, need = 4, name = "Thick Leather" },
                { id = 3575, need = 12, name = "Iron Bars" },
            },
        },
    },
    entrances = {
        { map = 2548, x = 0.3745, y = 0.373, where = "the Riverglades" },
    },
})
