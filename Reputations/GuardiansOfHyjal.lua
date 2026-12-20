-- Guardians of Hyjal. Finish the unlock chain and its three branches, then the
-- quests that pay reputation. Raid quests start with Jereman after Bandalar.

local pin = JustLevelReps.Pin
local step = JustLevelReps.Step
local quest = JustLevelReps.Quest
local publish = JustLevelReps.Define

local H = 2482
local M = 1450

local VELICIAN = pin(H, 0.367, 0.783, "Velician", 278305)
local CROW = pin(H, 0.483, 0.857, "Curious Crow", 257753)
local KETHARAS = pin(H, 0.733, 0.819, "Ketharas", 256222)
local DENDRITE = pin(M, 0.562, 0.306, "Dendrite Starblaze", 11802)
local OROKAI = pin(M, 0.415, 0.436, "Orokai", 216289)
local OMNURON = pin(H, 0.543, 0.640, "Skylord Omnuron", 254131)
local JEREMAN = pin(H, 0.411, 0.452, "Jereman", 267158)
local RENALARD = pin(H, 0.600, 0.494, "Renalard", 259695)
local MARROSIS = pin(H, 0.271, 0.500, "Marrosis", 267113)
local TIALA = pin(H, 0.688, 0.506, "Tiala Whitemane", 40833)
local RAID = pin(H, 0.686, 0.441, "Jereman inside Hyjal Summit", 278025)

publish({
    id = "guardians-of-hyjal",
    name = "Guardians of Hyjal",
    blurb = "Level 54 · Summit of Eternity",
    search = "Guardians of Hyjal reputation Hyjal Summit Tiala Whitemane Ketharas Jereman",
    aliases = { "hyjal", "guardians", "guardians of hyjal" },
    level = 54,
    factionId = 2765,
    quests = {
        quest(96321, "The Dying God", 58, VELICIAN, CROW, {
            step("talk", H, 0.483, 0.857, "Curious Crow", "Take the Faintly Glowing Staff to the Curious Crow.", 257753),
        }),
        quest(96131, "An Oldstone But An Old Friend", 58, CROW, KETHARAS, {
            step("talk", H, 0.733, 0.819, "Ketharas", "Take the Faintly Glowing Branch to Ketharas.", 256222),
        }, { after = { 96321 } }),
        quest(92612, "Aid from Moonglade", 58, KETHARAS, DENDRITE, {
            step("talk", M, 0.562, 0.306, "Dendrite Starblaze", "Ask Dendrite Starblaze in Nighthaven for help.", 11802),
        }, { after = { 96131 } }),
        quest(96209, "The Ancient, Orokai", 58, DENDRITE, OROKAI, {
            step("talk", M, 0.415, 0.436, "Orokai", "Find Orokai in Moonglade.", 216289),
        }, { after = { 92612 } }),
        quest(95006, "Stolen Power", 58, OROKAI, DENDRITE, {
            step("explore", M, 0.411, 0.433, "Orokai", "Speak with Orokai and watch what he learned from the branch.", 216289),
        }, { after = { 96209 } }),
        quest(93773, "The Pact", 58, DENDRITE, KETHARAS, {
            step("talk", H, 0.733, 0.819, "Ketharas", "Report back to Ketharas on Mount Hyjal.", 256222),
        }, { after = { 95006 } }),
        quest(96930, "The Capricious Corvid", 58, KETHARAS, CROW, {
            step("talk", H, 0.483, 0.857, "Curious Crow", "Return to the Curious Crow.", 257753),
        }, { after = { 93773 } }),
        quest(96931, "Heading Up the Mountain", 58, CROW, JEREMAN, {
            step("object", H, 0.411, 0.452, "Crow Effigy", "Touch the Crow Effigy on the bridge and speak with Jereman."),
        }, { after = { 96930 } }),
        quest(96964, "A Clever Creature", 59, JEREMAN, RENALARD, {
            step("talk", H, 0.600, 0.494, "Renalard", "Speak with the Wild God Renalard.", 259695),
        }, { after = { 96931 } }),
        quest(92335, "Ashes of the Legion Ascent", 59, RENALARD, KETHARAS, {
            step("object", H, 0.493, 0.344, "Azgalor's Remains", "Take a pinch of Azgalor's Ashes from the ruins of Dae'gun."),
        }, { after = { 96964 } }),
        quest(96939, "The Balance of Life and Death", 58, JEREMAN, MARROSIS, {
            step("talk", H, 0.271, 0.500, "Marrosis", "Speak with the Wild God Marrosis.", 267113),
        }, { after = { 96931 } }),
        quest(92317, "Stolen Life", 58, MARROSIS, KETHARAS, {
            step("item", H, 0.244, 0.546, "Scourge ruins", "Take a Drop of Stolen Life from the Scourge in the western ruins."),
        }, { after = { 96939 } }),
        quest(92171, "Taking to New Heights", 58, KETHARAS, OMNURON, {
            step("talk", H, 0.543, 0.640, "Skylord Omnuron", "Find Skylord Omnuron at the Shrine of Aviana.", 254131),
        }, { after = { 93773 } }),
        quest(92500, "A Bit of the Sky", 58, OMNURON, KETHARAS, {
            step("object", H, 0.477, 0.594, "The Jewel of the Horizon", "Take the Jewel of the Horizon from the Wormwing nests."),
        }, { after = { 92171 } }),
        quest(90647, "The Staff of the Mountain", 57, KETHARAS, TIALA, {
            step("talk", H, 0.688, 0.506, "Tiala Whitemane", "Bring the Staff of the Mountain to Tiala Whitemane.", 40833),
        }, { after = { 92317, 92335, 92500 } }),
        quest(92169, "Paying Back the Pact", 59, TIALA, TIALA, {
            step("kill", H, 0.700, 0.480, "Blackthorne Pact", "Use the Staff of the Mountain on the Blackthorne Pact, then kill them."),
        }, { after = { 90647 } }),
        quest(93521, "Challenger of the Gods", 60, pin(H, 0.769, 0.354, "Bookshelf"), TIALA, {
            step("object", H, 0.769, 0.354, "Bookshelf", "Take Ve'han's Research Notes from the bookshelf and bring them to Tiala."),
        }, { after = { 92169 } }),
        quest(92833, "Ve'han's Fall", 60, TIALA, TIALA, {
            step("kill", H, 0.761, 0.340, "Ve'han Talongrasp", "Strip Ve'han Talongrasp of his stolen power, then destroy him.", 267182),
        }, { after = { 92169 } }),
        quest(99670, "Return to Jereman", 60, TIALA, JEREMAN, {
            step("talk", H, 0.411, 0.452, "Jereman", "Return to Jereman at the Cradle of Tranquility.", 267158),
        }, { after = { 92833 } }),
        quest(93848, "Work Well Done", 60, TIALA, KETHARAS, {
            step("talk", H, 0.733, 0.819, "Ketharas", "Tell Ketharas what happened at the Summit of Eternity.", 256222),
        }, { after = { 92833 } }),
        quest(93314, "The Gods of the Summit", 60, RAID, RAID, {
            step("explore", H, 0.686, 0.441, "Hyjal Summit", "After Bandalar falls, speak with Jereman and explore the Verdant Labyrinth, the Undergrove, and the Southern Peaks."),
        }),
        quest(99600, "The Darkness Below", 60, RAID, RAID, {
            step("explore", H, 0.686, 0.441, "Hyjal Summit", "Search the depths below Hyjal for the Wild King."),
        }, { after = { 93314 } }),
        quest(99602, "The Wild King Must Die", 60, RAID, RAID, {
            step("kill", H, 0.686, 0.441, "The Wild King", "Kill the Wild King inside Hyjal Summit.", 250079),
        }, { after = { 99600 } }),
    },
})
