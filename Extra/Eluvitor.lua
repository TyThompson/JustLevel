-- Eluvi'tor the Dawn Waker. Secret one-hand sword for classes that can wield swords.
-- Steps and IDs from https://warcraft-secrets.com/guides/eluvitor-the-dawn-waker
-- (cross-checked with thott.bot Forever files and Wowhead Forever).

local pin = JustLevelAttune.Pin
local step = JustLevelAttune.Step
local quest = JustLevelAttune.Quest
local publish = JustLevelAttune.Define

local A = "A"
local H = "H"

-- Zephras Isle
local AILEE = pin(2521, 0.428, 0.234, "Ailee Farheart", 251362)
local RORIAN = pin(2521, 0.420, 0.235, "Rorian the Dayseeker", 251361)
local HILT = pin(2521, 0.582, 0.240, "Ancient Hilt", nil)
local EALAANE = pin(2521, 0.660, 0.743, "Ealaane Nimbuswalker", 259012)
local ALTAIRUS = pin(2521, 0.582, 0.246, "Altairus", 251461)

-- Darkshore / Ashenvale
local MARINOUS = pin(1439, 0.591, 0.228, "Baron Marinous", 270294, A)
local ONU = pin(1439, 0.436, 0.764, "Onu", 3616, A)
local JENEU = pin(1440, 0.116, 0.342, "Je'neu Sancrea", 12736, H)
local SPIRIT = pin(1440, 0.156, 0.193, "Highborne Spirit", nil)

-- Synthesis
local MORDENT = pin(2652, 0.350, 0.464, "Mordent Evenshade", 253471)
local VAULT = pin(1444, 0.585, 0.716, "Shen'dralar Vault", nil)
local ABYSSAL = pin(1447, 0.660, 0.541, "Abyssal Chest", nil)
local TEARS = pin(1452, 0.540, 0.420, "Anguished Highborne", 7524)
local SHRINE = pin(2482, 0.727, 0.372, "Shrine of Coalescence", nil)

-- Dire Maul libram
local KOROLUSK = pin(1444, 0.744, 0.440, "Sage Korolusk", 14373, H)
local RUNETHORN = pin(1444, 0.316, 0.435, "Scholar Runethorn", 14374, A)
local LYDROS = pin(1444, 0.592, 0.451, "Lorekeeper Lydros", 14368)

publish({
    id = "eluvitor",
    group = "Extra",
    name = "Eluvi'tor",
    blurb = "Level 55 · Dawn Waker · Warrior, Paladin, Rogue, Hunter",
    search = "Eluvi'tor Eluvitor Dawn Waker Eluvi'ana Ancient Hilt Zephras Altairus",
    aliases = {
        "eluvitor", "eluvi'tor", "dawn waker", "dawn-waker", "eluvi'ana",
        "ancient hilt", "shendorei wisp",
    },
    icon = "Interface\\Icons\\trade_archaeology_engravedscimitarpommel",
    item = 284042,
    itemFinishes = true,
    classes = { "WARRIOR", "PALADIN", "ROGUE", "HUNTER" },
    level = 55,
    source = "https://warcraft-secrets.com/guides/eluvitor-the-dawn-waker",
    quests = {
        quest(92460, "Ancient Heirloom", 1, AILEE, RORIAN, {
            step("object", 2521, 0.417, 0.234, "Ancient Heirloom",
                "Skyborne Coming of Age awards the ring. Without that pack, loot it from the top floor of the Thendal treehouse."),
        }, {
            doneItem = 264908,
            note = "Source: warcraft-secrets.com Eluvi'tor guide. Equip the ring for later steps.",
        }),
        quest(93161, "The Ancient Hilt", 1, HILT, EALAANE, {
            step("object", 2521, 0.582, 0.240, "Ancient Hilt",
                "At the Ruins of Ban'aethal, use a Night Watchman's Torch while Altairus sleeps, then loot the Ancient Hilt."),
        }, {
            doneItem = 282315,
            note = "Turn the hilt in to Ealaane Nimbuswalker. Keep the returned Ancient Hilt.",
        }),
        quest(97029, "Eluvi'ana", 1, EALAANE, EALAANE, {
            step("object", 2521, 0.476, 0.719, "Ancient Sword",
                "Find the Ancient Skyborne Blade on Zephras (mountain, lake, floating island, or riverbank spawns), then return to Ealaane."),
            step("object", 2521, 0.505, 0.444, "Ancient Sword",
                "Another confirmed spawn: lake bottom."),
            step("object", 2521, 0.599, 0.822, "Ancient Sword",
                "Another confirmed spawn: floating island under the bridge."),
            step("object", 2521, 0.663, 0.432, "Ancient Sword",
                "Another confirmed spawn: riverbank before the waterfall."),
            step("object", 2521, 0.489, 0.727, "Ancient Sword",
                "Another confirmed spawn: mountainside."),
        }, {
            doneItem = 276188,
            note = "Deliver the Ancient Skyborne Blade for Eluvi'ana. Keep the blade for Altairus.",
        }),
        quest(98028, "Befouled Water Globe", 21, MARINOUS, ONU, {
            step("kill", 1439, 0.591, 0.228, "Baron Marinous",
                "Farm 20 Mathystra Amulet Fragments from Stormscale naga, combine the amulet, then kill Baron Marinous for the Clouded Water Globe."),
        }, {
            faction = "Alliance",
            doneItem = 282337,
            note = "Turn in to Onu, then speak again for the Befouled Water Globe.",
        }),
        quest(6922, "Befouled Water Globe", 30, nil, JENEU, {
            step("kill", 1440, 0.141, 0.143, "Baron Aquanis",
                "Kill Baron Aquanis in Blackfathom Deeps for the Strange Water Globe."),
        }, {
            faction = "Horde",
            doneItem = 282337,
            item = { id = 16782, name = "Strange Water Globe" },
            note = "Turn in to Je'neu Sancrea, then speak again for the Befouled Water Globe.",
        }),
        quest(-282404, "Narassin's Tome", 22, SPIRIT, SPIRIT, {
            step("talk", 1440, 0.156, 0.193, "Highborne Spirit",
                "Equip the Ancient Heirloom and carry the Befouled Water Globe, then speak with the Highborne Spirit at Zoram Strand."),
            step("kill", 1439, 0.560, 0.263, "Athrikus Narassin",
                "Kill Athrikus Narassin atop the Tower of Althalaxx for the Azsharan Key."),
            step("object", 1439, 0.561, 0.265, "Narassin's Strongbox",
                "Open the lockbox behind him for Narassin's Tome, then return to the Highborne Spirit."),
        }, {
            doneItem = 282404,
            note = "Needs Ancient Heirloom equipped and Befouled Water Globe in bags.",
        }),
        quest(98642, "Mordent Evenshade", 50, MORDENT, MORDENT, nil, {
            doneItem = nil,
            note = "With Ancient Heirloom, Ancient Hilt, Eluvi'ana, Befouled Water Globe, and Narassin's Tome in bags, speak with Mordent Evenshade in Shen'dralas (gossip: I have something that might be of interest to you).",
        }),
        quest(-282548, "Star of Elune", 50, VAULT, VAULT, {
            step("object", 1444, 0.585, 0.716, "Shen'dralar Vault",
                "Equip the Ancient Heirloom. Four players flip the Ancient Switches within 10 seconds, then loot the Star of Elune from the vault (level 50+ recommended)."),
        }, {
            doneItem = 282548,
        }),
        quest(-282547, "Abyssal Mote", 50, ABYSSAL, ABYSSAL, {
            step("object", 1447, 0.660, 0.541, "Abyssal Chest",
                "Finish The Name of the Beast (3511), ask Lord Arkkoroc for the mote, then loot the underwater Abyssal Chest (bring water breathing)."),
        }, {
            doneItem = 282547,
        }),
        quest(-282431, "Tears of Anguish", 50, TEARS, TEARS, {
            step("kill", 1452, 0.540, 0.420, "Anguished Highborne",
                "Collect 20 Tears of Anguish from Anguished and Suffering Highborne at Lake Kel'Theril."),
        }, {
            doneItem = 282431,
            doneCount = 20,
        }),
        quest(-282699, "Shrine of Coalescence", 50, SHRINE, SHRINE, {
            step("use", 2482, 0.727, 0.372, "Shrine of Coalescence",
                "Bring Befouled Water Globe, Star of Elune, Abyssal Mote, and 20 Tears of Anguish. Use the globe at the shrine for the Cleansed Water Globe."),
        }, {
            doneItem = 282699,
            item = { id = 282337, name = "Befouled Water Globe" },
        }),
        quest(7482, "Elven Legends", 54, RUNETHORN, RUNETHORN, {
            step("object", 1444, 0.592, 0.451, "Skeletal Remains of Telmius Dreamseeker",
                "In the Dire Maul library (Crescent Key helps), find Telmius Dreamseeker's remains, then turn in outside."),
        }, {
            faction = "Alliance",
            note = "Required before Lorekeeper Lydros offers Libram of Binding.",
        }),
        quest(7481, "Elven Legends", 54, KOROLUSK, KOROLUSK, {
            step("object", 1444, 0.592, 0.451, "Skeletal Remains of Telmius Dreamseeker",
                "In the Dire Maul library (Crescent Key helps), find Telmius Dreamseeker's remains, then turn in outside."),
        }, {
            faction = "Horde",
            note = "Required before Lorekeeper Lydros offers Libram of Binding.",
        }),
        quest(98685, "Libram of Binding", 60, LYDROS, LYDROS, nil, {
            doneItem = 282707,
            note = "Bring 1 Libram of Binding, 1 Pristine Black Diamond, 2 Large Brilliant Shards, and 1 Arcane Crystal to Lorekeeper Lydros for the Arcanum of Binding. Use it on the Ancient Hilt before Altairus.",
        }),
        quest(-284042, "Altairus", 55, ALTAIRUS, ALTAIRUS, {
            step("use", 2521, 0.582, 0.246, "Altairus",
                "Use the Arcanum of Binding on the Ancient Hilt, place it before Altairus, let his breath hit it, then channel Eluvi'ana and Quel'Serrar (a friend can bring Quel'Serrar) and loot Eluvi'tor."),
        }, {
            doneItem = 284042,
            note = "Group step. Only players who finished the prior steps can loot. Rewards Eluvi'tor and the Shen'dorei Wisp. Source: warcraft-secrets.com/guides/eluvitor-the-dawn-waker",
        }),
    },
})
