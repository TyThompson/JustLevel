local SEBELIA = { map = 2482, x = 0.709, y = 0.515, where = "Sebelia" }
local VIZZIE = { map = 1452, x = 0.614, y = 0.388, where = "Innkeeper Vizzie" }
local YETI = { map = 1452, x = 0.660, y = 0.410, where = "Ice Thistle Yeti" }

-- Mending Communications, Unfrozen Deliveries, and Top of the Post.
JustLevelGuides.Post = JustLevelGuides.Chain("post", 93269, {
    { got = 93197, "post-sebelia", 93197, "Mending Communications",
        "Accept it from innkeeper Sebelia at the Summit of Eternity", "pickup", SEBELIA, 58, 3100 },
    { got = 93406, "post-vizzie", 93197, "Mending Communications",
        "Deliver the mail to Innkeeper Vizzie in Everlook and take Unfrozen Deliveries",
        "turnin", VIZZIE, 58, 3100 },
    { done = 93406, "post-yeti", 93406, "Unfrozen Deliveries",
        "Kill Ice Thistle Yetis for 4 Lost Letters", "kill", YETI, 56, 4350 },
    { got = 93269, "post-letters", 93406, "Unfrozen Deliveries",
        "Bring the letters to Innkeeper Vizzie and take Top of the Post", "turnin", VIZZIE, 56, 4350 },
    { done = 93269, "post-satchel", 93269, "Top of the Post",
        "Deliver the letters to Sebelia and take the Hyjal Postal Satchel", "turnin", SEBELIA, 58, 625 },
})

JustLevelGuides.DefineExtra({
    id = "post",
    name = "Hyjal Postal Satchel",
    -- Req 56. Quest levels 56–58; Hyjal (~54+) and Winterspring yetis.
    blurb = "Level 56–58 · 18-slot bag · Top of the Post",
    icon = "Interface\\Icons\\INV_Misc_Bag_18",
    item = 260307,
    slots = 18,
    level = 56,
    anchor = { 93197 },
    doneNote = "Hyjal Postal Satchel chain is finished.",
    early = JustLevelGuides.LevelNote(56),
    quests = { 93197, 93406, 93269 },
})
