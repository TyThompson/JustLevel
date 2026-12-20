-- Hydraxian Waterlords. Pick up both opening quests, finish the Silithus kills
-- and the Eastern Plaguelands bracers, then turn those in. The early turn-ins
-- pay no Waterlords standing. Dust Stormers and Desert Rumblers stop paying
-- one point short of Honored, so keep those kills going before the trip back.
-- Agent of Hydraxis waits on Honored. A Hero's Reward is the turn-in that
-- pays Waterlords standing.

local pin = JustLevelReps.Pin
local step = JustLevelReps.Step
local quest = JustLevelReps.Quest
local publish = JustLevelReps.Define

local A = 1447
local S = 1451
local E = 1423
local M = 1428
local DUKE = pin(A, 0.793, 0.737, "Duke Hydraxis", 13278)
local COFFER = pin(A, 0.792, 0.749, "Hydraxis' Coffer")
local BRM = pin(M, 0.264, 0.246, "Blackrock Mountain")
local OPEN = { 6804, 6805 }

publish({
    id = "hydraxian-waterlords",
    name = "Hydraxian Waterlords",
    blurb = "Level 55 · Azshara, Silithus, and Molten Core",
    search = "Hydraxian Waterlords reputation Azshara Duke Hydraxis Molten Core Emberseer",
    aliases = { "hydraxian", "hydraxian waterlords", "waterlords" },
    level = 55,
    factionId = 749,
    quests = {
        quest(6805, "Stormers and Rumblers", 57, DUKE, DUKE, {
            step("kill", S, 0.232, 0.246, "Dust Stormer", "Kill 15 Dust Stormers in northwest Silithus. Keep killing them until they stop paying Waterlords standing.", 11744),
            step("kill", S, 0.237, 0.138, "Desert Rumbler", "Kill 15 Desert Rumblers in northwest Silithus. Those kills also stop one point short of Honored.", 11746),
        }),
        quest(6804, "Poisoned Water", 56, DUKE, DUKE, {
            step("use", E, 0.443, 0.403, "Plaguelands lake", "Use the Aspect of Neptulon on the poisoned elementals at the northern lake, then take Discordant Bracers. The southern lake works too."),
            step("item", E, 0.541, 0.681, "Discordant Bracers", "Collect 12 Discordant Bracers and keep the Aspect of Neptulon for the turn-in."),
        }),
        quest(6821, "Eye of the Emberseer", 60, DUKE, DUKE, {
            step("item", BRM.map, BRM.x, BRM.y, "Pyroguard Emberseer", "Take the Eye of the Emberseer from Pyroguard Emberseer in Upper Blackrock Spire.", 9816),
        }, { after = OPEN }),
        quest(6822, "The Molten Core", 60, DUKE, DUKE, {
            step("kill", BRM.map, BRM.x, BRM.y, "Molten Giant", "Kill a Molten Giant inside Molten Core.", 11658),
            step("kill", BRM.map, BRM.x, BRM.y, "Firelord", "Kill a Firelord inside Molten Core.", 11668),
            step("kill", BRM.map, BRM.x, BRM.y, "Ancient Core Hound", "Kill an Ancient Core Hound inside Molten Core.", 11673),
            step("kill", BRM.map, BRM.x, BRM.y, "Lava Surger", "Kill a Lava Surger inside Molten Core.", 12101),
        }, { after = { 6821 } }),
        quest(6823, "Agent of Hydraxis", 60, DUKE, DUKE, {
            step("kill", S, 0.232, 0.246, "Silithus elementals", "Reach Honored. Dust Stormers and Desert Rumblers stop one point short, so finish with Huricanian in Silithus, Lord Incendius in Blackrock Depths, or Pyroguard Emberseer."),
            step("kill", S, 0.216, 0.241, "Huricanian", "Huricanian still pays Waterlords standing at the top of Friendly.", 14478),
        }, { after = { 6822 } }),
        quest(6824, "Hands of the Enemy", 60, DUKE, DUKE, {
            step("item", BRM.map, BRM.x, BRM.y, "Lucifron", "Take the Hand of Lucifron from Lucifron in Molten Core.", 12118),
            step("item", BRM.map, BRM.x, BRM.y, "Sulfuron Harbinger", "Take the Hand of Sulfuron from Sulfuron Harbinger.", 12098),
            step("item", BRM.map, BRM.x, BRM.y, "Gehennas", "Take the Hand of Gehennas from Gehennas.", 12259),
            step("item", BRM.map, BRM.x, BRM.y, "Shazzrah", "Take the Hand of Shazzrah from Shazzrah.", 12264),
        }, { after = { 6823 } }),
        quest(7486, "A Hero's Reward", 60, DUKE, COFFER, {
            step("object", COFFER.map, COFFER.x, COFFER.y, "Hydraxis' Coffer", "Open Hydraxis' Coffer and choose Tidal Loop or Ocean's Breeze. This turn-in pays 200 Waterlords standing."),
        }, { after = { 6824 } }),
    },
})
