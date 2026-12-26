-- Quel'Shalla, the Perfect Darkness. Secret warglaive transmog from Sonya's
-- Darkened Glaive. Item, spell, and NPC ids from Forever game files on
-- thott.bot, checked 2026-12-26. Quest ids and Maerion's pin from Wowhead
-- Forever and Warcraft Hub. Walkthrough from Wowhead, Zockify, and WoWSoD Pro.
-- Map 2482 is Mount Hyjal; 1444 is Feralas; 1452 is Winterspring.

local pin = JustLevelAttune.Pin
local step = JustLevelAttune.Step
local quest = JustLevelAttune.Quest
local publish = JustLevelAttune.Define

local H = 2482
local F = 1444
local W = 1452

local MAERION = pin(H, 0.633, 0.259, "Maerion Thaelemaches", 267097)
local LYDROS = pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368)

publish({
    id = "quel-shalla",
    group = "Transmogs",
    name = "Quel'Shalla, the Perfect Darkness",
    blurb = "Level 60 · Warglaive · Barrow Deeps",
    search = "Quel'Shalla the Perfect Darkness Sonya's Darkened Glaive glaive Umbrinoth Maerion Thaelemaches Lorekeeper Lydros Barrow Deeps Brooch of the Wardens Maiev transmog The Darkened Glaive",
    aliases = {
        "quel'shalla", "quelshalla", "perfect darkness",
        "glaive", "darkened glaive", "sonya's darkened glaive",
        "umbrinoth", "maiev", "transmog", "the darkened glaive",
    },
    icon = "Interface\\Icons\\INV_Sword_1H_RaidBarrowC60_D_01",
    item = 276786,
    itemFinishes = true,
    level = 60,
    quests = {
        -- No start or end pin. ClassChain turns a pinned synthetic row into
        -- "Accept it from" and "Turn it in to", and neither step is a quest.
        quest(-269027, "Sonya's Darkened Glaive", 60, nil, nil, {
            step("kill", H, 0.701, 0.620, "Sonya Darkhallow",
                "Enter Barrow Deeps from Mount Hyjal at 70.1, 62.0, or from Winterspring south of Lake Kel'Theril. One raider with the Brooch of the Wardens from The Watchers opens the locked door to Vord'anaar Prison. Defeat Sonya Darkhallow.", 259912),
            step("object", H, 0.701, 0.620, "Cache of the Warden",
                "Loot Sonya's Darkened Glaive from the Cache of the Warden. Do not disenchant it. The drop is not guaranteed."),
            step("kill", W, 0.499, 0.473, "Sonya Darkhallow",
                "The Winterspring entrance is the other outdoor door into Barrow Deeps.", 259912),
        }, {
            closedBy = { 97269, 96769, 97272, 97273 },
            note = "Sonya's Darkened Glaive is item 269027. Keep it. The later steps need it equipped.",
        }),
        quest(-267097, "Maerion Thaelemaches", 60, nil, nil, {
            step("talk", H, 0.633, 0.259, "Maerion Thaelemaches",
                "Equip Sonya's Darkened Glaive and speak with Maerion Thaelemaches at Dae'gun in Mount Hyjal, 63.3, 25.9. He sends you to a scholar who knows kaldorei artifacts.", 267097),
        }, {
            closedBy = { 97269, 96769, 97272, 97273 },
            note = "Maerion only talks about the glaive while it is equipped.",
        }),
        quest(97269, "The Darkened Glaive", 60, LYDROS, LYDROS, {
            step("talk", F, 0.592, 0.451, "Lorekeeper Lydros",
                "Enter Dire Maul North. The Crescent Key opens the library door. Find Lorekeeper Lydros in the Athenaeum.", 14368),
            step("use", F, 0.592, 0.451, "Lorekeeper Lydros",
                "Hold Sonya's Darkened Glaive aloft for Lydros' Inspection. The channel lasts 10 seconds. Lydros names the blade Quel'Shalla.", 14368),
        }, {
            after = { -267097 },
            note = "Accept The Darkened Glaive from Lorekeeper Lydros. Lydros' Inspection is spell 1318110.",
        }),
        quest(96769, "The Darkened Glaive", 60, LYDROS, MAERION, {
            step("talk", H, 0.633, 0.259, "Maerion Thaelemaches",
                "Return to Maerion Thaelemaches at Dae'gun, 63.3, 25.9, and tell him what Lydros learned.", 267097),
        }, {
            after = { 97269 },
        }),
        quest(97272, "The Darkened Glaive", 60, MAERION, MAERION, {
            step("talk", H, 0.633, 0.259, "Maerion Thaelemaches",
                "Stay with Maerion Thaelemaches and hear the story of the glaive. He sends you back into Barrow Deeps to confront the Pit Lord who corrupted the blade.", 267097),
        }, {
            after = { 96769 },
        }),
        quest(97273, "The Darkened Glaive", 60, MAERION, MAERION, {
            step("kill", H, 0.701, 0.620, "Sonya Darkhallow",
                "Enter Barrow Deeps and defeat Sonya Darkhallow again. Keep Sonya's Darkened Glaive equipped.", 259912),
            step("use", H, 0.701, 0.620, "Sonya Darkhallow",
                "Cast a Resurrection spell on Sonya's corpse. Speak to her after she revives. She opens the hidden passage to Umbrinoth, the secret ninth boss.", 259912),
            step("kill", H, 0.701, 0.620, "Umbrinoth",
                "Keep Sonya's Darkened Glaive equipped. Quel'Shalla Hungers means the source of the corruption is near. Fight Umbrinoth and his minions: Fel Imps from Nether Tear and Infernals from Mark of Chaos. The glaive absorbs demonic energy until you gain Pit Lord Siphoned. Then defeat Umbrinoth and turn in for Quel'Shalla, the Perfect Darkness.", 259913),
        }, {
            after = { 97272 },
            note = "Accept the raid quest from Maerion before the pull. Quel'Shalla Hungers is spell 1317810. Pit Lord Siphoned is spell 1317826. Turn in The Darkened Glaive for Quel'Shalla, the Perfect Darkness.",
        }),
    },
})
