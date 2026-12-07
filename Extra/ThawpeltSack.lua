local ULDAMAN = { map = 1418, x = 0.650, y = 0.430, where = "Uldaman back door" }
local MAGELLAS = { map = 1455, x = 0.699, y = 0.186, where = "High Explorer Magellas" }
local DINITA = { map = 1455, x = 0.339, y = 0.591, where = "Dinita Stonemantle" }
local TRUTHSEEKER = { map = 1456, x = 0.344, y = 0.469, where = "Sage Truthseeker" }
local BENA = { map = 1456, x = 0.466, y = 0.332, where = "Bena Winterhoof" }

-- The Platinum Discs, through the turn-in that awards the Thawpelt Sack.
function JustLevelGuides.Discs(faction, done, logged)
    faction = JustLevelGuides.SideOf(faction)
    done = done or {}
    logged = logged or {}
    local follow = (faction == "Horde") and 2280 or 2279
    local voucher = (faction == "Horde") and 2440 or 2439
    if done[voucher] then
        return {}
    end
    local steps = {}
    local function add(step)
        steps[#steps + 1] = step
    end
    local function got(questId)
        return done[questId] or logged[questId]
    end
    if not got(follow) then
        add(JustLevelGuides.Place("discs", "discs-touch", 2278, "The Platinum Discs",
            "Uldaman's back door. In the Map Chamber, touch the Discs of Norgannon, hear the Stone Watcher, then touch them again",
            "object", ULDAMAN, 47, 8200))
    end
    if not got(voucher) then
        if faction == "Horde" then
            add(JustLevelGuides.Place("discs", "discs-sage", 2280, "The Platinum Discs",
                "Bring the miniature discs to Sage Truthseeker", "turnin", TRUTHSEEKER, 47, 5250))
        else
            add(JustLevelGuides.Place("discs", "discs-magellas", 2279, "The Platinum Discs",
                "Bring the miniature discs to High Explorer Magellas", "turnin", MAGELLAS, 47, 5250))
        end
    end
    if not done[voucher] then
        if faction == "Horde" then
            add(JustLevelGuides.Place("discs", "discs-bena", 2440, "The Platinum Discs",
                "Turn the voucher in to Bena Winterhoof and take the Thawpelt Sack", "turnin", BENA, 47, 420))
        else
            add(JustLevelGuides.Place("discs", "discs-dinita", 2439, "The Platinum Discs",
                "Turn the voucher in to Dinita Stonemantle and take the Thawpelt Sack", "turnin", DINITA, 47, 420))
        end
    end
    return steps
end

JustLevelGuides.DefineExtra({
    id = "discs",
    name = "Thawpelt Sack",
    blurb = "14-slot bag. The Platinum Discs",
    icon = "Interface\\Icons\\INV_Misc_Bag_17",
    item = 9587,
    slots = 14,
    anchor = { 2278 },
    doneNote = "Thawpelt Sack chain is finished.",
    early = JustLevelGuides.LevelNote(40),
    quests = { 2278, 2279, 2280, 2439, 2440 },
})
