-- Spectral Magister's Commission. Ghost Katana transmog from Vindael's sword
-- chain in Shen'dralas. Quest ids, NPCs, items, and pins from QuestieDB Forever
-- (generated base, corrections, and traces) and Forever community data on
-- thott.bot, checked 2026-12-26. Map 2652 is Shen'dralas; 1443 is Desolace.

local pin = JustLevelAttune.Pin
local step = JustLevelAttune.Step
local quest = JustLevelAttune.Quest
local publish = JustLevelAttune.Define

local S = 2652
local D = 1443

local WEST = pin(S, 0.437, 0.347, "western Shen'dralar Pylon")
local EAST = pin(S, 0.736, 0.231, "eastern Shen'dralar Pylon")
local TEMPLE = pin(S, 0.474, 0.773, "temple Shen'dralar Pylon")
local MORDENT = pin(S, 0.352, 0.466, "Mordent Evenshade", 253471)
local FRAGMENT = pin(D, 0.680, 0.787, "Pylon Fragment")
local SHARD = pin(D, 0.362, 0.856, "Pylon Shard")
local SIEVE = pin(S, 0.460, 0.781, "Mana Sieve")
local RIFT = pin(S, 0.462, 0.399, "Unstable Mana Rift", 264149)
local KIRANDIS = pin(S, 0.474, 0.765, "Magister Kirandis", 254656)
local VINDAEL = pin(S, 0.420, 0.790, "Vindael", 254717)
local SWORD = pin(S, 0.421, 0.788, "Unfinished Masterwork Sword")
local JUMP = pin(S, 0.414, 0.786, "temple cliff")
local ORE = pin(S, 0.549, 0.776, "Spectral Iron Deposit")
local ORE_WEST = pin(S, 0.300, 0.540, "Spectral Iron Deposit")
local ORE_SLOPE = pin(S, 0.417, 0.753, "Spectral Iron Deposit")
local BEAR = pin(S, 0.551, 0.772, "Bear", 263681)
local PROWLER = pin(S, 0.459, 0.552, "Prowler", 255207)
local SCREECHER = pin(S, 0.457, 0.601, "Blind Screecher", 255174)

publish({
    id = "spectral-magisters-commission",
    group = "Transmogs",
    name = "Spectral Magister's Commission",
    blurb = "Level 35 · Ghost Katana · Shen'dralas",
    search = "Spectral Magister's Commission Ghost Katana Shen'dralas Vindael Strange Pylons Phantasmal Blade Spectral Iron Ore Tempered Expectations",
    aliases = {
        "ghost katana", "spectral magister", "spectral sword",
        "vindael", "strange pylons", "phantasmal blade",
    },
    icon = "Interface\\Icons\\INV_Sword_41",
    item = 272180,
    itemFinishes = true,
    level = 35,
    quests = {
        quest(92914, "Strange Pylons", 43, WEST, MORDENT, {
            step("object", S, 0.437, 0.347, "western Shen'dralar Pylon",
                "Find the western Shen'dralar Pylon in the Valley of Bones if you started at the eastern pylon."),
            step("object", S, 0.736, 0.231, "eastern Shen'dralar Pylon",
                "Find the eastern Shen'dralar Pylon at Bristleback Retreat."),
            step("explore", S, 0.474, 0.773, "temple Shen'dralar Pylon",
                "Enter the Shen'dralar temple and find the pylon inside. Temple pylon found credits at 47.4, 77.3."),
        }, {
            note = "Click the western Shen'dralar Pylon in the Valley of Bones to accept Strange Pylons. The eastern pylon also starts it. Turn it in to Mordent Evenshade on Evenshade's Overlook.",
        }),
        quest(96010, "Fragments of the Pylons", 41, MORDENT, MORDENT, {
            step("object", D, 0.680, 0.787, "Pylon Fragment",
                "Loot the Pylon Fragment at Magram Village in Desolace. Magram Guardians watch it."),
            step("object", D, 0.362, 0.856, "Pylon Shard",
                "Loot the Pylon Shard at Gelkis Village in Desolace. Gelkis Guardians watch it."),
        }, {
            after = { 92914 },
        }),
        quest(96018, "Powering the Pylons", 43, MORDENT, MORDENT, {
            step("object", S, 0.460, 0.781, "Mana Sieve",
                "Loot the Mana Sieve inside the Shen'dralar temple. Keep it in your bags."),
            step("use", S, 0.462, 0.399, "Unstable Mana Rift",
                "With the Mana Sieve in your bags, stand near Unstable Mana Rifts and gather Coalesced Mana Crystals. Each pylon repair uses 4.", 264149),
            step("object", S, 0.437, 0.347, "western Shen'dralar Pylon",
                "Use the Pile of Pylon Parts on the western Shen'dralar Pylon. Repair a damaged pylon spends 4 Coalesced Mana Crystals."),
            step("object", S, 0.736, 0.231, "eastern Shen'dralar Pylon",
                "Use the Pile of Pylon Parts on the eastern Shen'dralar Pylon the same way."),
        }, {
            after = { 96010 },
            note = "Accepting Powering the Pylons gives you the Pile of Pylon Parts.",
        }),
        quest(93016, "A Brief History Lesson", 43, MORDENT, MORDENT, {
            step("talk", S, 0.352, 0.466, "Mordent Evenshade",
                "Speak with Mordent Evenshade about the crystals you repaired, then turn the lesson in to him.", 253471),
        }, {
            after = { 96018 },
        }),
        quest(93394, "Meeting the Magister", 43, MORDENT, KIRANDIS, {
            step("talk", S, 0.474, 0.765, "Magister Kirandis",
                "Find Magister Kirandis inside the temple of Shen'dralas and turn in Meeting the Magister.", 254656),
        }, {
            after = { 93016 },
        }),
        quest(93450, "Phantasmal Problems", 42, VINDAEL, VINDAEL, {
            step("object", S, 0.421, 0.788, "Unfinished Masterwork Sword",
                "Click the Unfinished Masterwork Sword on the anvil beside Vindael. Check your bags for Unfinished Masterwork Sword before you leave."),
            step("use", S, 0.414, 0.786, "temple cliff",
                "With Unfinished Masterwork Sword in your bags, jump down from the temple cliff. Die, then Release Spirit. The sword becomes Phantasmal Blade. Resurrect and return to Vindael."),
        }, {
            after = { 93394 },
        }),
        quest(93546, "Spectral Iron Ore", 42, VINDAEL, VINDAEL, {
            step("object", S, 0.549, 0.776, "Spectral Iron Deposit",
                "Keep Vindael's Spectral Pickaxe in your bags. It reveals the deposits. Gather 10 Spectral Iron Ore from Spectral Iron Deposits around Shen'dralas. Miners can track Spectral Iron Ore."),
            step("object", S, 0.300, 0.540, "Spectral Iron Deposit",
                "Another Spectral Iron Deposit spawn. Keep searching if this pin is empty."),
            step("object", S, 0.417, 0.753, "Spectral Iron Deposit",
                "Another Spectral Iron Deposit spawn near the temple."),
        }, {
            after = { 93450 },
            note = "Accepting Spectral Iron Ore gives you Vindael's Spectral Pickaxe. Keep it in your bags so the deposits show.",
        }),
        quest(96060, "Tempered Expectations", 42, VINDAEL, VINDAEL, {
            step("kill", S, 0.551, 0.772, "Bear",
                "Bring a Bear to low health, then use the Phantasmal Blade for the killing blow. The blade executes severely wounded wildlife in Shen'dralas.", 263681),
            step("kill", S, 0.459, 0.552, "Prowler",
                "Prowlers also count. Bring one to low health, then use the Phantasmal Blade.", 255207),
            step("kill", S, 0.457, 0.601, "Blind Screecher",
                "Blind Screechers also count. Execute 8 wildlife with the blade, then return to Vindael and choose Spectral Magister's Commission. The other rewards are Phantasmal Shiv and Greatsword of Great Pasts.", 255174),
        }, {
            after = { 93546 },
            note = "Accepting Tempered Expectations gives you the Phantasmal Blade. On turn-in, choose Spectral Magister's Commission. The other rewards are Phantasmal Shiv and Greatsword of Great Pasts.",
        }),
    },
})
