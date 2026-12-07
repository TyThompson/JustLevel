local SEBELIA = { map = 2482, x = 0.709, y = 0.515, where = "Sebelia" }
local VIZZIE = { map = 1452, x = 0.614, y = 0.388, where = "Innkeeper Vizzie" }
local YETI = { map = 1452, x = 0.660, y = 0.410, where = "Ice Thistle Yeti" }

-- Mending Communications, Unfrozen Deliveries, and Top of the Post.
function JustLevelGuides.Post(faction, done, logged)
    done = done or {}
    logged = logged or {}
    if done[93269] then
        return {}
    end
    local steps = {}
    local function add(step)
        steps[#steps + 1] = step
    end
    local function got(questId)
        return done[questId] or logged[questId]
    end
    if not got(93197) then
        add(JustLevelGuides.Place("post", "post-sebelia", 93197, "Mending Communications",
            "Accept it from innkeeper Sebelia at the Summit of Eternity", "pickup", SEBELIA, 58, 3100))
    end
    if not got(93406) then
        add(JustLevelGuides.Place("post", "post-vizzie", 93197, "Mending Communications",
            "Deliver the mail to Innkeeper Vizzie in Everlook and take Unfrozen Deliveries",
            "turnin", VIZZIE, 58, 3100))
    end
    if not done[93406] then
        add(JustLevelGuides.Place("post", "post-yeti", 93406, "Unfrozen Deliveries",
            "Kill Ice Thistle Yetis for 4 Lost Letters", "kill", YETI, 56, 4350))
    end
    if not got(93269) then
        add(JustLevelGuides.Place("post", "post-letters", 93406, "Unfrozen Deliveries",
            "Bring the letters to Innkeeper Vizzie and take Top of the Post", "turnin", VIZZIE, 56, 4350))
    end
    if not done[93269] then
        add(JustLevelGuides.Place("post", "post-satchel", 93269, "Top of the Post",
            "Deliver the letters to Sebelia and take the Hyjal Postal Satchel", "turnin", SEBELIA, 58, 625))
    end
    return steps
end

JustLevelGuides.DefineExtra({
    id = "post",
    name = "Hyjal Postal Satchel",
    blurb = "18-slot bag. Top of the Post",
    icon = "Interface\\Icons\\INV_Misc_Bag_18",
    item = 260307,
    slots = 18,
    anchor = { 93197 },
    doneNote = "Hyjal Postal Satchel chain is finished.",
    early = JustLevelGuides.LevelNote(56),
    quests = { 93197, 93406, 93269 },
})
