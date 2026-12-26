-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "alcaz",
    name = "Alcaz Prison",
    aliases = { "alcaz", "alcaz prison" },
    minLevel = 48,
    maxLevel = 53,
    areas = { 16620 },
    outside = {
        -- Alliance: Our Man in Theramore, Watch Yer Back, and The Return of
        -- the King? unlock The Secret Prison and A Bit of Wet Work.
        -- Horde: The Missing Kor'kron, The Elite of the Elite, and Right
        -- Place, Wrong Time unlock No Orc Left Behind, A Little Payback, and
        -- Blood Red Bandanas. Those dungeon quests stay dungeon pickups.
        -- Somber News, Shaw Needs To Know, Thrall Needs to Know, and More
        -- Valuable Than Gold are outdoor turn-ins after the run.
        95194, 95196, 95198, 95283, 95284, 95285,
    },
    entrances = {
        { map = 1445, x = 0.7527, y = 0.1409, where = "Alcaz Island" },
    },
})
