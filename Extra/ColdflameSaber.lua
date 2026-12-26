-- Coldflame Saber. Secret Mage-only melee sword. Imbue Blade turns Blade of
-- Silverlaine into this weapon with Scroll of the Saber.
-- Item ids, classes, and Imbue Blade from Forever game files on thott.bot
-- (build 1.60.1.71619). Blade of Silverlaine from Baron Silverlaine is
-- community data on thott.bot, updated 2026-11-20. Scroll of the Saber has no
-- drop, vendor, or quest source in those files. Comprehend Scroll is the
-- Comprehension ability that deciphers untranslated world scrolls, first
-- available at level 6. Study makes Bundle of Scrolls; thott.bot community
-- contents updated 2026-12-14 do not list Scroll of the Saber. Skill-15
-- scroll names are community examples, not a published loot table.

local step = JustLevelAttune.Step
local quest = JustLevelAttune.Quest
local publish = JustLevelAttune.Define

publish({
    id = "coldflame-saber",
    group = "Extra",
    name = "Coldflame Saber",
    blurb = "Level 21 · Mage · Shadowfang Keep",
    search = "Coldflame Saber Coldflame Blade of Silverlaine Scroll of the Saber Comprehension Comprehend Scroll Study Imbue Blade melee mage Shadowfang Keep Baron Silverlaine",
    aliases = {
        "coldflame", "coldflame saber", "scroll of the saber",
        "blade of silverlaine",
    },
    icon = "Interface\\Icons\\INV_Sword_05",
    item = 276631,
    itemFinishes = true,
    classes = { "MAGE" },
    level = 21,
    quests = {
        quest(-277490, "Scroll of the Saber", 6, nil, nil, {
            step("use", nil, nil, nil, "Comprehend Scroll",
                "Comprehend Scroll is in the General tab of the spellbook from level 6. Raise Comprehension to 15, then use Comprehend Scroll on untranslated world scrolls such as Scroll: WUBBA WUBBA and Scroll: OMIT KESA until Scroll of the Saber appears. Study makes a Bundle of Scrolls once an hour. That bundle does not contain Scroll of the Saber."),
        }, {
            doneItem = 277490,
            note = "Scroll of the Saber is Mage-only and binds when picked up. Use it on Blade of Silverlaine.",
        }),
        quest(-273637, "Blade of Silverlaine", 21, nil, nil, {
            step("kill", 1421, 0.448, 0.678, "Baron Silverlaine",
                "Enter Shadowfang Keep in Silverpine Forest and kill Baron Silverlaine in the dining hall for Blade of Silverlaine. The blade requires level 21 and binds when picked up.", 3887),
        }, {
            doneItem = 273637,
            note = "Community drop from Baron Silverlaine. Keep the blade for Imbue Blade.",
        }),
        quest(-276631, "Coldflame Saber", 21, nil, nil, {
            step("use", 1421, 0.448, 0.678, "Blade of Silverlaine",
                "With Scroll of the Saber and Blade of Silverlaine in your bags, use the scroll on the blade. Imbue Blade creates Coldflame Saber. The scroll only works on a blade in your own bags."),
        }, {
            doneItem = 276631,
            item = { id = 277490, name = "Scroll of the Saber" },
            note = "Coldflame Saber requires level 21 and is Mage only. Equip: melee attacks deal 98 additional Fire damage against Frozen targets.",
        }),
    },
})
