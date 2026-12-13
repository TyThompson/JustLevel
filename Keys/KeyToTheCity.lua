-- Key to the City. Opens Stratholme's service entrance (undead / baron side).

local step = JustLevelKeys.Step
local drop = JustLevelKeys.Drop
local publish = JustLevelKeys.Define

publish({
    id = "key-to-the-city",
    name = "Key to the City",
    blurb = "Level 58 · Stratholme",
    search = "Key to the City Magistrate Barthilas Stratholme service entrance",
    aliases = { "strat key", "stratholme key", "key to the city", "barthilas" },
    icon = "Interface\\Icons\\INV_Misc_Key_13",
    item = 12382,
    level = 58,
    quests = {
        drop(12382, "Key to the City", 58, {
            step("kill", 1423, 0.2652, 0.1036, "Magistrate Barthilas",
                "Enter Stratholme's living side. Kill Magistrate Barthilas for the Key to the City, then use the service entrance on the undead side.", 10435),
        }),
    },
})
