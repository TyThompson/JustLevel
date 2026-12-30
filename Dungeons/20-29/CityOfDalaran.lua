-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "dalaran",
    name = "City of Dalaran",
    aliases = { "dalaran", "city of dalaran" },
    minLevel = 28,
    -- Dalaran Patrols is quest level 35 and unlocks Blood in the Streets
    -- and the Horde Heart of Disruption.
    maxLevel = 35,
    areas = { 16544 },
    outside = {
        -- Alliance: An Alarming Request unlocks Starving Arcane and Heart of
        -- Disruption. Horde: Prison Break In and Key to the City, then
        -- Dalaran Patrols and Blood in the Streets. The dungeon quests stay
        -- dungeon pickups. Friend of the Kirin Tor and Shrewd Negotiations
        -- are outdoor turn-ins after Heart of Disruption.
        92432, 544, 93680, 545, 92434,
    },
    -- Blood in the Streets needs Dalaran Patrols turned in. The guide lists
    -- it early, but sends the player there only after the patrol turn-in.
    after = {
        [92434] = { 544, 93680, 545 },
    },
    entrances = {
        { map = 1416, x = 0.0846, y = 0.5921, where = "the Dalaran sewer gate" },
    },
})
