-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "blackmaw",
    name = "Blackmaw Hold",
    aliases = { "blackmaw", "blackmaw hold" },
    minLevel = 55,
    maxLevel = 60,
    -- 1216 is the Azshara exterior. QuestieDB files the dungeon quests and
    -- the interior spawns under 16554. The others are rooms inside it.
    areas = { 16554, 1216, 17311, 17312 },
    outside = {
        -- Beneath Nordrassil unlocks Get to the Roots of It. The Timbermaw
        -- chain through Blackmaw Counter-Offensive unlocks Blackmaw
        -- Reclamation. Legashi Horns and Blackmaw Pouches are repeatable.
        92345, 92346, 86746, 86752, 86791, 86777, 86792,
        86797, 86798, 87346, 86814,
    },
    entrances = {
        { map = 1447, x = 0.3858, y = 0.3322, where = "the furbolg gates in Azshara" },
    },
})
