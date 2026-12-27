-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "bfd",
    name = "Blackfathom Deeps",
    aliases = { "blackfathom", "blackfathom deeps" },
    minLevel = 24,
    maxLevel = 32,
    areas = { 719, 10020, 10021 },
    outside = {
        -- Alliance: The Powers Below unlocks Knowledge in the Deeps.
        -- The Corruption Abroad is optional before Researching the Corruption.
        -- Horde: Trouble in the Deeps is optional before The Essence of Aku'Mai.
        -- Researching the Corruption, Knowledge in the Deeps, In Search of
        -- Thaelrid, and The Essence of Aku'Mai stay dungeon pickups.
        968,
        -- Warlock: the large fragment is in Shadowfang Keep. The small fragments are here.
        1740,
    },
    entrances = {
        { map = 1440, x = 0.145, y = 0.142, where = "the Zoram Strand" },
    },
})
