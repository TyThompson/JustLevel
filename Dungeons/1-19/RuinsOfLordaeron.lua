-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "ruins-of-lordaeron",
    name = "Ruins of Lordaeron",
    aliases = { "ruins", "lordaeron" },
    minLevel = 15,
    maxLevel = 20,
    -- 153 is Ruins of Lordaeron. 16611 is the dungeon area the interior
    -- quests are filed under. The others are rooms inside it.
    areas = { 153, 16611, 16612, 16614, 16615 },
    outside = {
        -- Horde: A Recipe For Death unlocks The New Plague. Rear Guard
        -- Patrol unlocks The Wrath of Rath'mael. Those dungeon quests stay
        -- dungeon pickups. Light's Justice, A Frightened Request, Crest of
        -- Lordaeron, Bloodied Insignia, and Unending Torment start with no
        -- outdoor chain, or from an item inside.
        447, 450, 451, 356, 99156,
    },
    entrances = {
        { map = 1458, x = 0.7241, y = 0.1137, where = "the ruins above the Undercity" },
    },
})
