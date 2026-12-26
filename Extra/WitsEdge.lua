-- Wit's Edge. Secret Mage-only melee sword. Imbue Blade turns Witchblade into
-- this weapon with Scroll of Wit.
-- Item ids, classes, and Imbue Blade from Forever game files on thott.bot
-- (build 1.60.1.71619). Witchblade from Darkmaster Gandling is community data
-- on thott.bot, updated 2026-12-20. Scroll of Wit has no drop, vendor, or
-- quest source in those files. Comprehend Scroll deciphers untranslated world
-- scrolls. Study makes Bundle of Scrolls; thott.bot community contents
-- updated 2026-12-14 do not list Scroll of Wit. Scroll: DOST OREM is a
-- community skill-175 example. Scholomance needs the Skeleton Key.

local step = JustLevelAttune.Step
local quest = JustLevelAttune.Quest
local publish = JustLevelAttune.Define

publish({
    id = "wits-edge",
    group = "Extra",
    name = "Wit's Edge",
    blurb = "Level 57 · Mage · Scholomance",
    search = "Wit's Edge Wits Edge Witchblade Scroll of Wit Comprehension Comprehend Scroll Study Imbue Blade melee mage Scholomance Darkmaster Gandling",
    aliases = {
        "wits edge", "wit's edge", "scroll of wit",
        "witchblade",
    },
    icon = "Interface\\Icons\\INV_Sword_11",
    item = 276632,
    itemFinishes = true,
    classes = { "MAGE" },
    level = 57,
    quests = {
        quest(-277504, "Scroll of Wit", 35, nil, nil, {
            step("use", nil, nil, nil, "Comprehend Scroll",
                "Raise Comprehension to 175, then use Comprehend Scroll on untranslated world scrolls such as Scroll: DOST OREM until Scroll of Wit appears. Study makes a Bundle of Scrolls once an hour. That bundle does not contain Scroll of Wit."),
        }, {
            doneItem = 277504,
            note = "Scroll of Wit is Mage-only and binds when picked up. Use it on Witchblade.",
        }),
        quest(-13964, "Witchblade", 57, nil, nil, {
            step("kill", 1422, 0.697, 0.732, "Darkmaster Gandling",
                "Enter Scholomance in Western Plaguelands with the Skeleton Key and kill Darkmaster Gandling for Witchblade. The dagger requires level 57 and binds when picked up.", 1853),
        }, {
            doneItem = 13964,
            note = "Community drop from Darkmaster Gandling. Keep Witchblade for Imbue Blade.",
        }),
        quest(-276632, "Wit's Edge", 57, nil, nil, {
            step("use", 1422, 0.697, 0.732, "Witchblade",
                "With Scroll of Wit and Witchblade in your bags, use the scroll on the dagger. Imbue Blade creates Wit's Edge. The scroll only works on a Witchblade in your own bags."),
        }, {
            doneItem = 276632,
            item = { id = 277504, name = "Scroll of Wit" },
            note = "Wit's Edge requires level 57 and is Mage only. Equip: melee attacks have a 15% chance to grant Clearcasting.",
        }),
    },
})
