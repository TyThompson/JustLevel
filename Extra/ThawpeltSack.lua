local ULDAMAN = { map = 1418, x = 0.650, y = 0.430, where = "Uldaman back door" }
local MAGELLAS = { map = 1455, x = 0.699, y = 0.186, where = "High Explorer Magellas" }
local DINITA = { map = 1455, x = 0.339, y = 0.591, where = "Dinita Stonemantle" }
local TRUTHSEEKER = { map = 1456, x = 0.344, y = 0.469, where = "Sage Truthseeker" }
local BENA = { map = 1456, x = 0.466, y = 0.332, where = "Bena Winterhoof" }

-- The Platinum Discs, through the turn-in that awards the Thawpelt Sack.
local TOUCH = "Uldaman's back door. In the Map Chamber, touch the Discs of Norgannon, "
    .. "hear the Stone Watcher, then touch them again"

JustLevelGuides.Discs = JustLevelGuides.Chain("discs", { Alliance = 2439, Horde = 2440 }, {
    { side = "Alliance", got = 2279, "discs-touch", 2278, "The Platinum Discs", TOUCH, "object", ULDAMAN, 47, 8200 },
    { side = "Horde", got = 2280, "discs-touch", 2278, "The Platinum Discs", TOUCH, "object", ULDAMAN, 47, 8200 },
    { side = "Alliance", got = 2439, "discs-magellas", 2279, "The Platinum Discs",
        "Bring the miniature discs to High Explorer Magellas", "turnin", MAGELLAS, 47, 5250 },
    { side = "Horde", got = 2440, "discs-sage", 2280, "The Platinum Discs",
        "Bring the miniature discs to Sage Truthseeker", "turnin", TRUTHSEEKER, 47, 5250 },
    { side = "Alliance", done = 2439, "discs-dinita", 2439, "The Platinum Discs",
        "Turn the voucher in to Dinita Stonemantle and take the Thawpelt Sack", "turnin", DINITA, 47, 420 },
    { side = "Horde", done = 2440, "discs-bena", 2440, "The Platinum Discs",
        "Turn the voucher in to Bena Winterhoof and take the Thawpelt Sack", "turnin", BENA, 47, 420 },
})

JustLevelGuides.DefineExtra({
    id = "discs",
    name = "Thawpelt Sack",
    -- Req 40. Quest level 47 inside Uldaman (~40–47 zone / dungeon band).
    blurb = "Level 40–47 · 14-slot bag · The Platinum Discs",
    icon = "Interface\\Icons\\INV_Misc_Bag_17",
    item = 9587,
    slots = 14,
    level = 40,
    anchor = { 2278 },
    doneNote = "Thawpelt Sack chain is finished.",
    early = JustLevelGuides.LevelNote(40),
    quests = { 2278, 2279, 2280, 2439, 2440 },
})
