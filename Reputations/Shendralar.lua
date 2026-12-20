-- Shen'dralar. Elven Legends comes before the libram turn-ins. Class books,
-- Quel'Serrar, and the thorium volumes pay reputation once the book is in hand.

local pin = JustLevelReps.Pin
local step = JustLevelReps.Step
local quest = JustLevelReps.Quest
local publish = JustLevelReps.Define

local F = 1444
local DUST = 1445
local LIBRARY = pin(F, 0.592, 0.451, "the Athenaeum in Dire Maul")
local RUNETHORN = pin(F, 0.316, 0.435, "Scholar Runethorn", 14374, "Alliance")
local KOROLUSK = pin(F, 0.744, 0.440, "Sage Korolusk", 14373, "Horde")
local function book(id, name, class, ends)
    return quest(id, name, 60, LIBRARY, ends, {
        step("talk", F, 0.592, 0.451, ends.where, "Return the class book to " .. ends.where .. " in the Athenaeum."),
    }, { class = class, optional = true })
end

publish({
    id = "shendralar",
    name = "Shen'dralar",
    blurb = "Level 54 · Dire Maul Athenaeum",
    search = "Shen'dralar reputation Dire Maul Athenaeum Elven Legends libram Quel'Serrar",
    aliases = { "shendralar", "shen'dralar", "athenaeum" },
    level = 54,
    factionId = 809,
    quests = {
        quest(7482, "Elven Legends", 60, RUNETHORN, RUNETHORN, {
            step("object", F, 0.592, 0.451, "Skeletal Remains of Telmius Dreamseeker", "Search Dire Maul for Telmius Dreamseeker, then report to Scholar Runethorn."),
        }, { faction = "Alliance" }),
        quest(7481, "Elven Legends", 60, KOROLUSK, KOROLUSK, {
            step("object", F, 0.592, 0.451, "Skeletal Remains of Telmius Dreamseeker", "Search Dire Maul for Telmius Dreamseeker, then report to Sage Korolusk."),
        }, { faction = "Horde" }),
        book(7498, "Garona: A Study on Stealth and Treachery", "ROGUE", pin(F, 0.592, 0.451, "Lorekeeper Kildrath", 14383)),
        book(7499, "Codex of Defense", "WARRIOR", pin(F, 0.592, 0.451, "Lorekeeper Kildrath", 14383)),
        book(7500, "The Arcanist's Cookbook", "MAGE", pin(F, 0.592, 0.451, "Lorekeeper Kildrath", 14383)),
        book(7501, "The Light and How To Swing It", "PALADIN", pin(F, 0.592, 0.451, "Lorekeeper Mykos", 14382)),
        book(7502, "Harnessing Shadows", "WARLOCK", pin(F, 0.592, 0.451, "Lorekeeper Mykos", 14382)),
        book(7503, "The Greatest Race of Hunters", "HUNTER", pin(F, 0.592, 0.451, "Lorekeeper Mykos", 14382)),
        book(7504, "Holy Bologna: What the Light Won't Tell You", "PRIEST", pin(F, 0.592, 0.451, "Lorekeeper Javon", 14381)),
        book(7505, "Frost Shock and You", "SHAMAN", pin(F, 0.592, 0.451, "Lorekeeper Javon", 14381)),
        book(7506, "The Emerald Dream...", "DRUID", pin(F, 0.592, 0.451, "Lorekeeper Javon", 14381)),
        quest(7507, "Nostro's Compendium", 60, LIBRARY, pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), {
            step("talk", F, 0.592, 0.451, "Lorekeeper Lydros", "Return Nostro's Compendium of Dragon Slaying to Lorekeeper Lydros.", 14368),
        }, { classes = { "WARRIOR", "PALADIN" }, optional = true }),
        quest(7508, "The Forging of Quel'Serrar", 60, LIBRARY, pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), {
            step("talk", F, 0.592, 0.451, "Lorekeeper Lydros", "Give the Dull and Flat Elven Blade to Lorekeeper Lydros.", 14368),
        }, { classes = { "WARRIOR", "PALADIN" }, after = { 7507 }, optional = true }),
        quest(7509, "The Forging of Quel'Serrar", 60, pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), {
            step("kill", DUST, 0.526, 0.768, "Onyxia", "Heat the blade in Onyxia's fire, drive it into her corpse, then return to Lydros."),
        }, { classes = { "WARRIOR", "PALADIN" }, after = { 7508 }, optional = true }),
        quest(7649, "Enchanted Thorium Platemail: Volume I", 60, LIBRARY, pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), {
            step("talk", F, 0.592, 0.451, "Lorekeeper Lydros", "Return the bound volume to Lorekeeper Lydros.", 14368),
        }, { profession = "Blacksmithing", optional = true }),
        quest(7650, "Enchanted Thorium Platemail: Volume II", 60, LIBRARY, pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), {
            step("talk", F, 0.592, 0.451, "Lorekeeper Lydros", "Return the bound volume to Lorekeeper Lydros.", 14368),
        }, { profession = "Blacksmithing", optional = true }),
        quest(7651, "Enchanted Thorium Platemail: Volume III", 60, LIBRARY, pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), {
            step("talk", F, 0.592, 0.451, "Lorekeeper Lydros", "Return the bound volume to Lorekeeper Lydros.", 14368),
        }, { profession = "Blacksmithing", optional = true }),
        quest(7483, "Libram of Rapidity", 60, pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), {
            step("talk", F, 0.592, 0.451, "Lorekeeper Lydros", "Turn in a Libram of Rapidity and the listed reagents.", 14368),
        }, { after = { 7482, 7481 }, afterAny = true, repeatable = true }),
        quest(7484, "Libram of Focus", 60, pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), {
            step("talk", F, 0.592, 0.451, "Lorekeeper Lydros", "Turn in a Libram of Focus and the listed reagents.", 14368),
        }, { after = { 7482, 7481 }, afterAny = true, repeatable = true }),
        quest(7485, "Libram of Protection", 60, pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), {
            step("talk", F, 0.592, 0.451, "Lorekeeper Lydros", "Turn in a Libram of Protection and the listed reagents.", 14368),
        }, { after = { 7482, 7481 }, afterAny = true, repeatable = true }),
        quest(98685, "Libram of Binding", 60, pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), pin(F, 0.592, 0.451, "Lorekeeper Lydros", 14368), {
            step("talk", F, 0.592, 0.451, "Lorekeeper Lydros", "Turn in a Libram of Binding to Lorekeeper Lydros.", 14368),
        }, { after = { 7482, 7481 }, afterAny = true, repeatable = true }),
    },
})
