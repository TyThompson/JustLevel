-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "zf",
    name = "Zul'Farrak",
    aliases = { "zulfarrak", "zul'farrak", "zul farrak" },
    minLevel = 44,
    maxLevel = 54,
    areas = { 1176, 978 },
    outside = {
        -- Horde: Venom Bottles, Undamaged Venom Sac, and Consult Master
        -- Gadrin unlock The Spider God. The Brassbolts Brothers, Tran'rek,
        -- and Tabetha's Task are optional before Gahz'rilla, Scarab Shells,
        -- and Tiara of the Deep.
        3520, 2988, 2989, 2990, 2933, 2934, 2935,
    },
    entrances = {
        { map = 1446, x = 0.387, y = 0.201, where = "the gates of Zul'Farrak" },
    },
})
