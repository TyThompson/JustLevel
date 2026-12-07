local ARDALAN = { map = 1419, x = 0.676, y = 0.193, where = "Ambassador Ardalan" }
local HERO = { map = 1435, x = 0.343, y = 0.661, where = "Fallen Hero of the Horde" }
local RUAG = { map = 1435, x = 0.478, y = 0.549, where = "Dispatch Commander Ruag" }
local BENGOR = { map = 1435, x = 0.450, y = 0.574, where = "Bengor" }
local TALKER = { map = 1435, x = 0.639, y = 0.807, where = "Swamp Talker" }
local STONE_FIELD = { map = 1419, x = 0.500, y = 0.400, where = "Blasted Lands" }
local KIRITH = { map = 1419, x = 0.606, y = 0.324, where = "Spirit of Kirith" }
local LORAMUS = { map = 1447, x = 0.608, y = 0.664, where = "Loramus Thalipedes" }
local ARKKOROC = { map = 1447, x = 0.771, y = 0.428, where = "Lord Arkkoroc" }
local HETAERA = { map = 1447, x = 0.567, y = 0.448, where = "Hetaera" }
local AZSHARITE = { map = 1447, x = 0.520, y = 0.800, where = "Crystallized azsharite" }
local GALVAN = { map = 1434, x = 0.506, y = 0.205, where = "Galvan the Ancient" }
local GROL = { map = 1419, x = 0.426, y = 0.130, where = "Grol the Destroyer" }
local SEVINE = { map = 1419, x = 0.408, y = 0.300, where = "Lady Sevine" }
local ALLISTARJ = { map = 1419, x = 0.667, y = 0.292, where = "Archmage Allistarj" }
local RAZELIKH = { map = 1419, x = 0.470, y = 0.230, where = "Razelikh the Defiler" }

-- You Are Rakh'likh, Demon. The sack is the reward at the end of the chain.
function JustLevelGuides.Demon(faction, done, logged)
    faction = JustLevelGuides.SideOf(faction)
    done = done or {}
    logged = logged or {}
    if done[3628] then
        return {}
    end
    local steps = {}
    local function add(key, questId, title, detail, kind, where, level, xp)
        steps[#steps + 1] = JustLevelGuides.Place("demon", key, questId, title, detail, kind, where, level, xp)
    end
    local function got(questId)
        return done[questId] or logged[questId]
    end

    if faction == "Horde" then
        if not got(2621) then
            add("demon-grace", 2784, "Fall From Grace",
                "Speak with the Fallen Hero and take The Disgraced One", "pickup", HERO, 50, 470)
        end
        if not got(2622) then
            add("demon-ruag", 2621, "The Disgraced One",
                "Ask Dispatch Commander Ruag about the orders", "turnin", RUAG, 50, 1200)
        end
        if not got(2623) then
            add("demon-bengor", 2622, "The Missing Orders",
                "Speak with Bengor in Stonard", "turnin", BENGOR, 50, 1200)
        end
        if not done[2623] then
            add("demon-talker", 2623, "The Swamp Talker",
                "Take the orders from Swamp Talker in the eastern cave", "kill", TALKER, 55, 5650)
        end
        if not got(2681) then
            add("demon-orders", 2623, "The Swamp Talker",
                "Bring the orders to the Fallen Hero and take The Stones That Bind Us", "turnin", HERO, 55, 5650)
        end
    else
        if not got(2783) then
            add("demon-ardalan", 2783, "Petty Squabbles",
                "Accept it from Ambassador Ardalan", "pickup", ARDALAN, 57, 4500)
        end
        if not got(2681) then
            add("demon-tale", 2801, "A Tale of Sorrow",
                "Speak with the Fallen Hero and take The Stones That Bind Us", "turnin", HERO, 57, 600)
        end
    end

    if not done[2681] then
        add("demon-stones", 2681, "The Stones That Bind Us",
            "Break the stones and free 9 of Razelikh, 3 of Grol, 3 of Allistarj, and 3 of Sevine",
            "kill", STONE_FIELD, 57, 7550)
    end
    if not got(2721) then
        add("demon-heroes", 2701, "Heroes of Old",
            "Return to the Fallen Hero and speak with Corporal Thund Splithoof, then take Kirith",
            "turnin", HERO, 57, 6000)
    end
    if not got(2743) then
        add("demon-kirith", 2721, "Kirith",
            "Find the Spirit of Kirith in the cave", "turnin", KIRITH, 58, 6200)
    end
    if not got(2744) then
        add("demon-cover", 2743, "The Cover of Darkness",
            "Tell the Fallen Hero, then take The Demon Hunter", "turnin", HERO, 60, 370)
    end
    if not got(3509) then
        add("demon-loramus", 3141, "Loramus",
            "Speak with Loramus Thalipedes until he sends you to Lord Arkkoroc", "turnin", LORAMUS, 57, 600)
    end
    if not got(3510) then
        add("demon-arkkoroc", 3509, "The Name of the Beast",
            "Speak with Lord Arkkoroc", "turnin", ARKKOROC, 58, 6200)
    end
    if not done[3510] then
        add("demon-hetaera", 3510, "The Name of the Beast",
            "Kill Hetaera and bring back all three heads", "kill", HETAERA, 58, 6200)
    end
    if not got(3511) then
        add("demon-heads", 3510, "The Name of the Beast",
            "Give the heads to Lord Arkkoroc", "turnin", ARKKOROC, 58, 6200)
    end
    if not got(3602) then
        add("demon-name", 3511, "The Name of the Beast",
            "Bring the name back to Loramus and take Azsharite", "turnin", LORAMUS, 58, 3100)
    end
    if not done[3602] then
        add("demon-crystal", 3602, "Azsharite",
            "Gather 20 crystallized azsharite on the southern shore", "item", AZSHARITE, 58, 7750)
    end
    if not got(3621) then
        add("demon-crystal-back", 3602, "Azsharite",
            "Bring the azsharite to Loramus", "turnin", LORAMUS, 58, 7750)
    end
    if not got(3626) then
        add("demon-galvan", 3625, "Enchanted Azsharite Fel Weaponry",
            "Have Galvan the Ancient make a felbane weapon you can use in melee", "turnin", GALVAN, 58, 625)
    end
    if not got(3627) then
        add("demon-return", 3626, "Return to the Blasted Lands",
            "Bring the weapon back to the Fallen Hero", "turnin", HERO, 58, 1550)
    end
    if not done[3627] then
        add("demon-grol", 3627, "Uniting the Shattered Amulet",
            "Use the felbane weapon and kill Grol the Destroyer", "kill", GROL, 60, 925)
        add("demon-sevine", 3627, "Uniting the Shattered Amulet",
            "Use the felbane weapon and kill Lady Sevine", "kill", SEVINE, 60, 925)
        add("demon-allistarj", 3627, "Uniting the Shattered Amulet",
            "Use the felbane weapon and kill Archmage Allistarj", "kill", ALLISTARJ, 60, 925)
    end
    if not got(3628) then
        add("demon-amulet", 3627, "Uniting the Shattered Amulet",
            "Bring the three amulet pieces to the Fallen Hero", "turnin", HERO, 60, 925)
    end
    if not done[3628] then
        add("demon-razelikh", 3628, "You Are Rakh'likh, Demon",
            "Kill Razelikh the Defiler at his altar. The felbane weapon weakens him", "kill", RAZELIKH, 60, 1100)
        add("demon-sack", 3628, "You Are Rakh'likh, Demon",
            "Turn in the horn and take the Demon Hide Sack", "turnin", HERO, 60, 1100)
    end
    return steps
end

JustLevelGuides.DefineExtra({
    id = "demon",
    name = "Demon Hide Sack",
    blurb = "16-slot bag. You Are Rakh'likh, Demon",
    icon = "Interface\\Icons\\INV_Misc_Bag_13",
    item = 10959,
    slots = 16,
    anchor = { 2783, 2784 },
    doneNote = "Demon Hide Sack chain is finished.",
    early = function(faction, level)
        local need = (faction == "Horde") and 45 or 50
        if level < need then
            return "The chain starts at level " .. need .. "."
        end
    end,
    quests = {
        2783, 2784, 2621, 2622, 2623, 2801, 2681, 2702, 2701, 2721,
        2743, 2744, 3141, 3508, 3509, 3510, 3511, 3602, 3621, 3625,
        3626, 3627, 3628,
    },
})
