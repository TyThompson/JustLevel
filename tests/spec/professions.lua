-- Profession trainer and book steps.

local hop = JustLevelProfessions.LandSeconds

local stormwind = { map = 1453, x = 0.555, y = 0.854 }
local goldshire = { map = 1429, x = 0.443, y = 0.660 }
local ironforge = { map = 1455, x = 0.516, y = 0.424 }

local function skill(name, rank, maxRank)
    return { name = name, rank = rank, maxRank = maxRank }
end

local function findStep(list, profession)
    for i = 1, #list do
        if list[i].profession == profession then
            return list[i]
        end
    end
    return nil
end

local alchemy = JustLevelProfessions.Steps({ skill("Alchemy", 60, 75) }, "Alliance", 20, stormwind, hop)
check("journeyman alchemy trains in Stormwind", alchemy[1].npcName == "Lilyssia Nightbreeze" and alchemy[1].kind == "train")
check("journeyman bracket is 75 - 150", alchemy[1].detail:find("75 - 150 Alchemy", 1, true) ~= nil)
check("train sentence names the trainer", alchemy[1].detail:find("Train with Lilyssia Nightbreeze here in Stormwind to go from 75 - 150 Alchemy", 1, true) == 1)

local expertTailoring = JustLevelProfessions.Steps({ skill("Tailoring", 130, 150) }, "Alliance", 20, stormwind, hop)
check("expert tailoring in Stormwind is Georgio Bolero", expertTailoring[1].npcName == "Georgio Bolero" and expertTailoring[1].map == 1453)
check("expert tailoring bracket is 150 - 225", expertTailoring[1].detail:find("150 - 225 Tailoring", 1, true) ~= nil)
check("expert tailoring names Georgio", expertTailoring[1].detail:find("Train with Georgio Bolero here in Stormwind to go from 150 - 225 Tailoring", 1, true) == 1)

local earlyCook = JustLevelProfessions.Steps({ skill("Cooking", 100, 150) }, "Alliance", 20, goldshire, hop)
check("cooking under 125 stays off the list", #earlyCook == 0)

local cookBook = JustLevelProfessions.Steps({ skill("Cooking", 130, 150) }, "Alliance", 20, goldshire, hop)
check("expert cooking is the Ashenvale book", cookBook[1].npcName == "Shandrina" and cookBook[1].map == 1440 and cookBook[1].kind == "buy")
check("book sentence is the next bracket", cookBook[1].detail:find("Buy Expert Cookbook from Shandrina here in Silverwind Refuge for 1 gold to go from 150 - 225 Cooking", 1, true) == 1)
check("expert cookbook vendor price is 1 gold", JustLevelProfessions.VendorPrice("Expert Cookbook") == "1 gold")
check("a book with no vendor price stays unpriced", JustLevelProfessions.VendorPrice("Mystery Cookbook") == nil)

local hordeCook = JustLevelProfessions.Steps({ skill("Cooking", 130, 150) }, "Horde", 30, { map = 1454, x = 0.5, y = 0.5 }, hop)
check("horde expert cooking is Wulan", hordeCook[1].npcName == "Wulan" and hordeCook[1].map == 1443)
check("horde cookbook names the vendor price", hordeCook[1].detail:find("Buy Expert Cookbook from Wulan here in Shadowprey Village for 1 gold to go from 150 - 225 Cooking", 1, true) == 1)

local goldshireCook = JustLevelProfessions.Steps({ skill("Cooking", 60, 75) }, "Alliance", 12, goldshire, hop)
check("journeyman cooking uses the Goldshire trainer", goldshireCook[1].npcName == "Tomas")

local artisanCook = JustLevelProfessions.Steps({ skill("Cooking", 225, 225) }, "Alliance", 40, goldshire, hop)
check("clamlette starts with accept at Dirge", artisanCook[1].npcName == "Dirge Quikcleave" and artisanCook[1].kind == "pickup" and artisanCook[1].map == 1446)
check("clamlette accept names the quest", artisanCook[1].questId == 6610 and artisanCook[1].title == "Clamlette Surprise"
    and artisanCook[1].detail:find("Talk to Dirge Quikcleave here in Gadgetzan to accept Clamlette Surprise", 1, true) == 1)
check("clamlette quest card follows accept", #artisanCook == 2 and artisanCook[2].kind == "talk" and artisanCook[2].questId == 6610
    and artisanCook[2].title == "Clamlette Surprise"
    and artisanCook[2].detail:find("Complete Clamlette Surprise with Dirge Quikcleave here in Gadgetzan to go from 225 - 300 Cooking", 1, true) == 1)
check("artisan cooking is not the cookbook", artisanCook[2].detail:find("Cookbook", 1, true) == nil)

local earlyArtisanCook = JustLevelProfessions.Steps({ skill("Cooking", 225, 225) }, "Alliance", 34, goldshire, hop)
check("clamlette waits for level 35", #earlyArtisanCook == 0)

local earlyArtisanSkill = JustLevelProfessions.Steps({ skill("Cooking", 224, 225) }, "Alliance", 40, goldshire, hop)
check("clamlette waits for cooking 225", #earlyArtisanSkill == 0)

local lowArtisan = JustLevelProfessions.Steps({ skill("Blacksmithing", 200, 225) }, "Alliance", 20, ironforge, hop)
check("artisan blacksmithing is Brikk", lowArtisan[1].npcName == "Brikk Keencraft" and lowArtisan[1].map == 1434)
check("level gate stays on the row", lowArtisan[1].detail:find("Requires level 35", 1, true) ~= nil)

local expertSmith = JustLevelProfessions.Steps({ skill("Blacksmithing", 130, 150) }, "Alliance", 25, ironforge, hop)
check("expert blacksmithing stays in Ironforge", expertSmith[1].npcName == "Bengus Deepforge")

-- Artisan-only pins must not steal Expert (same class as Alchemy Horde Expert).
local orgrimmar = { map = 1454, x = 0.5, y = 0.5 }
local undercity = { map = 1458, x = 0.5, y = 0.5 }
local bootyBay = { map = 1434, x = 0.28, y = 0.76 }
local gadgetzan = { map = 1446, x = 0.52, y = 0.28 }
local theramore = { map = 1445, x = 0.66, y = 0.49 }
local campMojache = { map = 1444, x = 0.75, y = 0.43 }

local hordeExpertSmith = JustLevelProfessions.Steps({ skill("Blacksmithing", 130, 150) }, "Horde", 25, bootyBay, hop)
check("booty bay horde expert blacksmithing is Saru not Brikk", hordeExpertSmith[1].npcName == "Saru Steelfury")

local hordeExpertEng = JustLevelProfessions.Steps({ skill("Engineering", 130, 150) }, "Horde", 25, gadgetzan, hop)
check("gadgetzan horde expert engineering is Roxxik not Buzzek", hordeExpertEng[1].npcName == "Roxxik")

local allianceExpertEng = JustLevelProfessions.Steps({ skill("Engineering", 130, 150) }, "Alliance", 25, gadgetzan, hop)
check("gadgetzan alliance expert engineering is Springspindle not Buzzek", allianceExpertEng[1].npcName == "Springspindle Fizzlegear")

local hordeExpertLW = JustLevelProfessions.Steps({ skill("Leatherworking", 130, 150) }, "Horde", 25, orgrimmar, hop)
check("orgrimmar horde expert leatherworking is Una not Hahrana", hordeExpertLW[1].npcName == "Una")

local allianceExpertLW = JustLevelProfessions.Steps({ skill("Leatherworking", 130, 150) }, "Alliance", 25, undercity, hop)
check("ek alliance expert leatherworking is Telonis not Drakk", allianceExpertLW[1].npcName == "Telonis")

local hordeExpertTailor = JustLevelProfessions.Steps({ skill("Tailoring", 130, 150) }, "Horde", 25, orgrimmar, hop)
check("orgrimmar horde expert tailoring is Josef not Daryl", hordeExpertTailor[1].npcName == "Josef Gregorian")

local allianceExpertTailor = JustLevelProfessions.Steps({ skill("Tailoring", 130, 150) }, "Alliance", 25, theramore, hop)
check("theramore alliance expert tailoring is Georgio or Charles not Timothy", allianceExpertTailor[1].npcName == "Georgio Bolero" or allianceExpertTailor[1].npcName == "Charles Worth")

local hordeExpertEnchant = JustLevelProfessions.Steps({ skill("Enchanting", 130, 150) }, "Horde", 25, undercity, hop)
check("undercity horde expert enchanting is Hgarth not Annora", hordeExpertEnchant[1].npcName == "Hgarth")

local artisanLW = JustLevelProfessions.Steps({ skill("Leatherworking", 200, 225) }, "Horde", 40, campMojache, hop)
check("artisan leatherworking still uses Hahrana", artisanLW[1].npcName == "Hahrana Ironhide")

local fishing = JustLevelProfessions.Steps({ skill("Fishing", 130, 150) }, "Horde", 25, { map = 1413, x = 0.5, y = 0.5 }, hop)
check("fishing book is Old Man Heming", fishing[1].npcName == "Old Man Heming" and fishing[1].kind == "buy")
check("fishing book names the bracket", fishing[1].detail:find("Buy Expert Fishing - The Bass and You from Old Man Heming here in Booty Bay for 1 gold to go from 150 - 225 Fishing", 1, true) == 1)
check("fishing book vendor price is 1 gold", JustLevelProfessions.VendorPrice("Expert Fishing - The Bass and You") == "1 gold")

local artisanFish = JustLevelProfessions.Steps({ skill("Fishing", 225, 225) }, "Alliance", 35, goldshire, hop)
check("angler starts with accept at Nat Pagle", artisanFish[1].npcName == "Nat Pagle" and artisanFish[1].kind == "pickup"
    and artisanFish[1].questId == 6607 and artisanFish[1].title == "Nat Pagle, Angler Extreme"
    and artisanFish[1].detail:find("Talk to Nat Pagle here in Dustwallow Marsh to accept Nat Pagle, Angler Extreme", 1, true) == 1)
check("angler quest card lists each fish and its location", #artisanFish == 2 and artisanFish[2].questId == 6607
    and artisanFish[2].questObjectives and #artisanFish[2].questObjectives == 4
    and artisanFish[2].questObjectives[1].detail == "0/1 Feralas Ahi - Verdantis River in Feralas; small lake south of Dire Maul"
    and artisanFish[2].questObjectives[2].detail == "0/1 Mist Reed Mahi Mahi - Misty Reed Strand in Swamp of Sorrows"
    and artisanFish[2].questObjectives[3].detail == "0/1 Sar'theris Striker - Sar'theris Strand in Desolace"
    and artisanFish[2].questObjectives[4].detail == "0/1 Savage Coast Blue Sailfin - Savage Coast in Stranglethorn Vale")
check("angler waits for fishing 225 and level 35", #JustLevelProfessions.Steps({ skill("Fishing", 224, 225) }, "Alliance", 40, goldshire, hop) == 0
    and #JustLevelProfessions.Steps({ skill("Fishing", 225, 225) }, "Alliance", 34, goldshire, hop) == 0)

local savageLine = "Savage Coast Blue Sailfin - Savage Coast in Stranglethorn Vale"
check("a fish line names that fish and its location", JustLevelProfessions.AnglerLine(4) == savageLine)
check("clicking Savage Coast uses that fish waypoint", (function()
    local linked = JustLevelProfessions.LinkAnglerLocations(savageLine)
    local step = JustLevelProfessions.AnglerNavigateStep(JustLevelProfessions.AnglerLinkIndex("jlspot:4"))
    local stop = JustLevelFilter.RouteStop(step, false, true)
    return linked:find("|Hjlspot:4|hSavage Coast in Stranglethorn Vale|h", 1, true) ~= nil
        and step.map == 1434 and step.x == 0.320 and step.y == 0.315
        and step.title == savageLine and step.detail == savageLine
        and stop and stop.title == savageLine
        and stop.title ~= "Nat Pagle, Angler Extreme"
end)())
check("each fish location has its own waypoint name", JustLevelProfessions.AnglerNavigateStep(1).title
    == "Feralas Ahi - Verdantis River in Feralas; small lake south of Dire Maul"
    and JustLevelProfessions.AnglerNavigateStep(2).map == 1435
    and JustLevelProfessions.AnglerNavigateStep(3).map == 1443
    and JustLevelProfessions.AnglerNavigateStep(4).title == savageLine)

local previousFishLog = C_QuestLog
C_QuestLog = {
    IsOnQuest = function(id)
        return id == 6607
    end,
}
local heldFish = JustLevelProfessions.Guide("Fishing", skill("Fishing", 225, 225), "Alliance", 35, goldshire, hop)
check("accepted angler drops the pickup and walks to the first missing fish", #heldFish == 1
    and heldFish[1].questId == 6607 and heldFish[1].kind == "item"
    and heldFish[1].map == 1444
    and heldFish[1].detail == "Feralas Ahi - Verdantis River in Feralas; small lake south of Dire Maul"
    and heldFish[1].questObjectives and #heldFish[1].questObjectives == 4)
C_QuestLog = previousFishLog

local enchant = JustLevelProfessions.Steps({ skill("Enchanting", 210, 225) }, "Horde", 40, { map = 1454, x = 0.5, y = 0.4 }, hop)
check("artisan enchanting points at the Uldaman entrance", enchant[1].npcName == "Annora" and enchant[1].map == 1418)
check("annora is inside the dungeon", enchant[1].detail:find("Train with Annora inside Uldaman to go from 225 - 300 Enchanting", 1, true) == 1)

local both = JustLevelProfessions.Steps({
    skill("Alchemy", 60, 75),
    skill("Cooking", 140, 150),
    skill("Defense", 1, 400),
}, "Alliance", 25, stormwind, hop)
check("closest profession is first", both[1].profession == "Alchemy" and both[2].profession == "Cooking")
check("weapon skills are ignored", #both == 2)

local done, doneNote = JustLevelProfessions.Steps({ skill("Mining", 300, 300) }, "Alliance", 60, stormwind, hop)
check("a finished profession is quiet", #done == 0 and doneNote == "Every profession is already at 300.")

local none, noneNote = JustLevelProfessions.Steps({}, "Horde", 10, stormwind, hop)
check("no professions has its own note", #none == 0 and noneNote == "No professions to train.")

local waiting, waitingNote = JustLevelProfessions.Steps({ skill("First Aid", 80, 150) }, "Horde", 20, { map = 1454, x = 0.34, y = 0.84 }, hop)
check("first aid under 125 waits", #waiting == 0 and waitingNote == "No profession is ready for the next rank.")

local aid = JustLevelProfessions.Steps({ skill("First Aid", 130, 150) }, "Horde", 20, { map = 1454, x = 0.34, y = 0.84 }, hop)
check("horde first aid book is Balai", aid[1].npcName == "Balai Lok'Wein" and aid[1].detail:find("Buy Expert First Aid - Under Wraps from Balai Lok'Wein here in Brackenwall Village for 1 gold to go from 150 - 225 First Aid", 1, true) == 1)
check("first aid book vendor price is 1 gold", JustLevelProfessions.VendorPrice("Expert First Aid - Under Wraps") == "1 gold")
local allianceAid = JustLevelProfessions.Steps({ skill("First Aid", 130, 150) }, "Alliance", 20, stormwind, hop)
check("alliance first aid book names the vendor price", allianceAid[1].npcName == "Deneb Walker" and allianceAid[1].detail:find("Buy Expert First Aid - Under Wraps from Deneb Walker here in Stromgarde Keep for 1 gold to go from 150 - 225 First Aid", 1, true) == 1)
check("train sentence stays without a vendor price", alchemy[1].detail:find("gold", 1, true) == nil)

local aidArtisan = JustLevelProfessions.Steps({ skill("First Aid", 225, 225) }, "Alliance", 36, stormwind, hop)
check("alliance triage is the Theramore doctor", aidArtisan[1].npcName == "Doctor Gustaf VanHowzen")

local function checkOneProfession()
    local senjin = { map = 1411, x = 0.554, y = 0.751 }
    local dolanaar = { map = 1438, x = 0.577, y = 0.606 }

    local goldshireAlchemy = JustLevelProfessions.Steps({ skill("Alchemy", 60, 75) }, "Alliance", 20, goldshire, hop)
    check("goldshire alchemy prefers Stormwind over Darnassus", goldshireAlchemy[1].npcName == "Lilyssia Nightbreeze" and goldshireAlchemy[1].map == 1453)

    local senjinHerb = JustLevelProfessions.Guide("Herbalism", skill("Herbalism", 40, 75), "Horde", 20, senjin, hop)
    check("sen'jin herbalism uses the local trainer", senjinHerb[1].npcName == "Mishiki" and senjinHerb[1].map == 1411)

    local dolanaarHerb = JustLevelProfessions.Guide("Herbalism", skill("Herbalism", 40, 75), "Alliance", 20, dolanaar, hop)
    check("dolanaar herbalism uses the local trainer", dolanaarHerb[1].npcName == "Malorne Bladeleaf" and dolanaarHerb[1].map == 1438)

    local allianceRanks = JustLevelProfessions.Guide("Alchemy", skill("Alchemy", 60, 75), "Alliance", 20, goldshire, hop)
    check("alliance alchemy never picks a horde trainer", allianceRanks[1].npcName == "Lilyssia Nightbreeze")
    for i = 1, #allianceRanks do
        local npc = allianceRanks[i].npcName
        check("alliance alchemy rank stays alliance or both", npc ~= "Yelmak" and npc ~= "Rogvar" and npc ~= "Doctor Herbert Halsey" and npc ~= "Bena Winterhoof")
    end

    local learn = JustLevelProfessions.Guide("Alchemy", nil, "Alliance", 20, stormwind, hop)
    check("an unlearned profession points at the nearest trainer", learn[1].npcName == "Lilyssia Nightbreeze" and learn[1].guide == "prof-alchemy")
    check("the learn sentence names the profession", learn[1].detail == "Train with Lilyssia Nightbreeze here in Stormwind to learn Alchemy")
    check("an unlearned profession lists every rank", #learn == 4 and learn[4].title == "Alchemy 225 - 300" and learn[4].npcName == "Kylanna Windwhisper")
    check("the ranks after learning say when they open", learn[2].detail:find("Opens at 50", 1, true) ~= nil and learn[3].npcName == "Linzy Blackbolt")

    local one, oneNote = JustLevelProfessions.Guide("Alchemy", skill("Alchemy", 60, 75), "Alliance", 20, stormwind, hop)
    check("one profession trains on its own", one[1].npcName == "Lilyssia Nightbreeze" and one[1].guide == "prof-alchemy" and oneNote == nil)
    check("alchemy lists the ranks through 300", #one == 3 and one[1].detail:find("Opens at", 1, true) == nil)
    check("alchemy expert is the closest EK trainer", one[2].npcName == "Linzy Blackbolt" and one[2].map == 1416 and one[2].detail:find("Opens at 125", 1, true) ~= nil)
    check("alchemy artisan is Kylanna and needs level 35", one[3].npcName == "Kylanna Windwhisper" and one[3].detail:find("Opens at 200. Requires level 35", 1, true) ~= nil)

    local darnassusAlchemy = JustLevelProfessions.Guide("Alchemy", skill("Alchemy", 130, 150), "Alliance", 25, dolanaar, hop)
    check("kalimdor alchemy expert stays in Darnassus", darnassusAlchemy[1].npcName == "Ainethil" and darnassusAlchemy[1].map == 1457)

    local orgrimmar = { map = 1454, x = 0.564, y = 0.338 }
    local undercity = { map = 1458, x = 0.5, y = 0.5 }
    local hordeExpert = JustLevelProfessions.Guide("Alchemy", skill("Alchemy", 130, 150), "Horde", 25, orgrimmar, hop)
    check("horde alchemy expert is Doctor Herbert Halsey", hordeExpert[1].npcName == "Doctor Herbert Halsey" and hordeExpert[1].map == 1458)
    check("horde alchemy expert names the Apothecarium", hordeExpert[1].detail:find("Train with Doctor Herbert Halsey here in the Apothecarium to go from 150 - 225 Alchemy", 1, true) == 1)
    check("horde alchemy expert is not an artisan trainer", hordeExpert[1].npcName ~= "Master Mycologist Shurome" and hordeExpert[1].npcName ~= "Rogvar")
    check("horde alchemy artisan stays on Shurome from Orgrimmar", hordeExpert[2].npcName == "Master Mycologist Shurome" and hordeExpert[2].title == "Alchemy 225 - 300")

    local hordeUcExpert = JustLevelProfessions.Steps({ skill("Alchemy", 130, 150) }, "Horde", 25, undercity, hop)
    check("undercity horde alchemy expert is Halsey", hordeUcExpert[1].npcName == "Doctor Herbert Halsey" and hordeUcExpert[1].map == 1458)

    local hordeRanks = JustLevelProfessions.Guide("Alchemy", skill("Alchemy", 60, 75), "Horde", 20, orgrimmar, hop)
    for i = 1, #hordeRanks do
        local npc = hordeRanks[i].npcName
        check("horde alchemy rank stays horde or both", npc ~= "Lilyssia Nightbreeze" and npc ~= "Linzy Blackbolt" and npc ~= "Ainethil" and npc ~= "Kylanna Windwhisper")
    end
    check("horde alchemy expert from Orgrimmar is Halsey", hordeRanks[2].npcName == "Doctor Herbert Halsey")
    check("horde alchemy expert preview opens at 125", hordeRanks[2].detail:find("Opens at 125", 1, true) ~= nil)

    local waitingOne, waitingText = JustLevelProfessions.Guide("First Aid", skill("First Aid", 80, 150), "Horde", 20, { map = 1454, x = 0.34, y = 0.84 }, hop)
    check("one profession says when the next rank opens", waitingText == "First Aid is 80 / 150. The next rank opens at 125.")
    check("a closed rank still shows the book", waitingOne[1].npcName == "Balai Lok'Wein" and waitingOne[1].kind == "buy")
    check("the closed rank names the next bracket", waitingOne[1].detail:find("Buy Expert First Aid - Under Wraps from Balai Lok'Wein here in Brackenwall Village for 1 gold to go from 150 - 225 First Aid. Opens at 125", 1, true) == 1)
    check("first aid continues to the artisan quest", #waitingOne == 2 and waitingOne[2].npcName == "Doctor Gregory Victor" and waitingOne[2].detail:find("Opens at 225. Requires level 35", 1, true) ~= nil)

    local earlyEnchant, enchantText = JustLevelProfessions.Guide("Enchanting", skill("Enchanting", 189, 225), "Alliance", 40, stormwind, hop)
    check("enchanting names the skill the next rank needs", enchantText == "Enchanting is 189 / 225. The next rank opens at 200.")
    check("enchanting previews Annora before 200", #earlyEnchant == 1 and earlyEnchant[1].npcName == "Annora" and earlyEnchant[1].map == 1418)
    check("the preview says Annora is inside Uldaman", earlyEnchant[1].detail:find("Train with Annora inside Uldaman to go from 225 - 300 Enchanting. Opens at 200", 1, true) == 1)

    local earlyCookGuide, cookText = JustLevelProfessions.Guide("Cooking", skill("Cooking", 100, 150), "Alliance", 20, goldshire, hop)
    check("cooking says the book opens at 125", cookText == "Cooking is 100 / 150. The next rank opens at 125.")
    check("cooking previews the Ashenvale book", earlyCookGuide[1].npcName == "Shandrina" and earlyCookGuide[1].kind == "buy")
    check("the cooking preview names the cookbook price", earlyCookGuide[1].detail:find("for 1 gold", 1, true) ~= nil)
    check("clamlette stays off until skill and level", #earlyCookGuide == 1)

    local readyCookGuide = JustLevelProfessions.Guide("Cooking", skill("Cooking", 225, 225), "Alliance", 35, goldshire, hop)
    check("clamlette appears at 225 cooking and level 35", #readyCookGuide == 2
        and readyCookGuide[1].kind == "pickup" and readyCookGuide[1].questId == 6610
        and readyCookGuide[1].title == "Clamlette Surprise" and readyCookGuide[1].npcName == "Dirge Quikcleave"
        and readyCookGuide[1].detail:find("accept Clamlette Surprise", 1, true) ~= nil
        and readyCookGuide[2].kind == "talk" and readyCookGuide[2].questId == 6610
        and readyCookGuide[2].title == "Clamlette Surprise"
        and readyCookGuide[2].detail:find("Complete Clamlette Surprise", 1, true) ~= nil)

    local previousLog = C_QuestLog
    C_QuestLog = {
        IsOnQuest = function(id)
            return id == 6610
        end,
    }
    local heldCookGuide = JustLevelProfessions.Guide("Cooking", skill("Cooking", 225, 225), "Alliance", 35, goldshire, hop)
    check("accepted clamlette drops the pickup and keeps the quest card", #heldCookGuide == 1
        and heldCookGuide[1].kind == "talk" and heldCookGuide[1].questId == 6610
        and heldCookGuide[1].key:find("-quest", 1, true) ~= nil)
    C_QuestLog = previousLog

    local levelCookGuide, levelCookText = JustLevelProfessions.Guide("Cooking", skill("Cooking", 225, 225), "Alliance", 34, goldshire, hop)
    check("clamlette guide waits for level 35", #levelCookGuide == 0 and levelCookText == "Cooking is 225 / 225. Requires level 35.")
    check("cooking under the artisan gate names the skill to reach", JustLevelProfessions.WaitingHeader("Cooking", skill("Cooking", 224, 225), 40) == "Reach 225 Cooking")
    check("cooking at the artisan skill waits on level", JustLevelProfessions.WaitingHeader("Cooking", skill("Cooking", 225, 225), 34) == "Reach level 35")
    check("cooking ready for clamlette has no waiting header", JustLevelProfessions.WaitingHeader("Cooking", skill("Cooking", 225, 225), 35) == nil)

    local earlySmith, smithText = JustLevelProfessions.Guide("Blacksmithing", skill("Blacksmithing", 180, 225), "Alliance", 20, ironforge, hop)
    check("blacksmithing keeps the level on the skill line", smithText == "Blacksmithing is 180 / 225. The next rank opens at 200. Requires level 35.")
    check("blacksmithing previews Brikk before 200", #earlySmith == 1 and earlySmith[1].npcName == "Brikk Keencraft" and earlySmith[1].detail:find("Opens at 200. Requires level 35", 1, true) ~= nil)

    local earlyHerb, herbText = JustLevelProfessions.Guide("Herbalism", skill("Herbalism", 40, 75), "Alliance", 20, stormwind, hop)
    check("herbalism says journeyman opens at 50", herbText == "Herbalism is 40 / 75. The next rank opens at 50.")
    check("herbalism previews the nearest trainer", earlyHerb[1].npcName == "Tannysa" and earlyHerb[1].kind == "train")
    check("herbalism lists the same trainer through 300", #earlyHerb == 3 and earlyHerb[2].npcName == "Tannysa" and earlyHerb[3].npcName == "Tannysa" and earlyHerb[3].title == "Herbalism 225 - 300")

    local capped, cappedText = JustLevelProfessions.Guide("Mining", skill("Mining", 300, 300), "Alliance", 60, stormwind, hop)
    check("one finished profession is at 300", #capped == 0 and cappedText == "Mining is already at 300.")
end
checkOneProfession()

-- In-game C_Map world yards used to lose to same-map fraction*600, so Stormwind
-- Cooking / First Aid / Skinning walked to Goldshire. Local needed-rank trainers win.
local function worldCookCheck()
    local previousMap, previousVector = C_Map, CreateVector2D
    local bounds = {
        [1453] = { left = 1380.9714, right = 36.70063, top = -8278.851, bottom = -9175.205 },
        [1429] = { left = 1535.4166, right = -1935.4166, top = -7939.583, bottom = -10254.166 },
        [1455] = { left = -713.5914, right = -1504.2164, top = -4569.241, bottom = -5096.8457 },
        [1454] = { left = -3680.601, right = -5083.2056, top = 2273.8772, bottom = 1338.4606 },
        [1411] = { left = -1962.4999, right = -7249.9995, top = 1808.3333, bottom = -1716.6666 },
        [1458] = { left = 873.1926, right = -86.1824, top = 1877.9453, bottom = 1237.8412 },
        [1420] = { left = 3033.3333, right = -1485.4166, top = 3837.4998, bottom = 824.99994 },
        [1440] = { left = 1699.9999, right = -4066.6665, top = 4672.9165, bottom = 829.1666 },
    }
    local kalimdor = { [1454] = true, [1411] = true, [1440] = true }
    local function worldOf(map, x, y)
        local box = bounds[map]
        if not box then
            return nil
        end
        return box.top + (box.bottom - box.top) * x, box.left + (box.right - box.left) * y
    end
    C_Map = {
        GetWorldPosFromMapPos = function(map, vec)
            local wx, wy = worldOf(map, vec.x or vec[1] or 0.5, vec.y or vec[2] or 0.5)
            if not wx then
                return nil
            end
            return kalimdor[map] and 1 or 0, { x = wx, y = wy }
        end,
    }
    CreateVector2D = function(x, y)
        return { x = x, y = y }
    end

    local function at(map, x, y)
        local wx, wy = worldOf(map, x, y)
        return { map = map, x = x, y = y, wx = wx, wy = wy, continent = kalimdor[map] and 1 or 0 }
    end

    local trade = at(1453, 0.555, 0.854)
    local cook = JustLevelProfessions.Guide("Cooking", skill("Cooking", 60, 75), "Alliance", 20, trade, hop)
    check("stormwind cooking with world yards stays on Ryback", cook[1].npcName == "Stephen Ryback" and cook[1].map == 1453)
    check("stormwind cooking does not send the player to Goldshire", cook[1].npcName ~= "Tomas")
    local learnCook = JustLevelProfessions.Guide("Cooking", nil, "Alliance", 20, trade, hop)
    check("unlearned stormwind cooking learns from Ryback", learnCook[1].npcName == "Stephen Ryback")
    local aid = JustLevelProfessions.Guide("First Aid", skill("First Aid", 10, 75), "Alliance", 20, trade, hop)
    check("stormwind first aid stays on Shaina Fuller", aid[1].npcName == "Shaina Fuller" and aid[1].map == 1453)
    local skin = JustLevelProfessions.Guide("Skinning", skill("Skinning", 10, 75), "Alliance", 20, trade, hop)
    check("stormwind skinning stays on Maris Granger", skin[1].npcName == "Maris Granger" and skin[1].map == 1453)
    local goldshireHere = at(1429, 0.443, 0.660)
    local goldCook = JustLevelProfessions.Guide("Cooking", skill("Cooking", 60, 75), "Alliance", 12, goldshireHere, hop)
    check("goldshire cooking still uses Tomas", goldCook[1].npcName == "Tomas" and goldCook[1].map == 1429)
    local expertCook = JustLevelProfessions.Guide("Cooking", skill("Cooking", 130, 150), "Alliance", 25, trade, hop)
    check("stormwind expert cooking still buys the Ashenvale book", expertCook[1].npcName == "Shandrina" and expertCook[1].kind == "buy")
    local artisanCookWorld = JustLevelProfessions.Guide("Cooking", skill("Cooking", 225, 225), "Alliance", 40, trade, hop)
    check("stormwind artisan cooking still starts at Dirge", artisanCookWorld[1].npcName == "Dirge Quikcleave")

    local org = at(1454, 0.55, 0.55)
    local hordeCookWorld = JustLevelProfessions.Guide("Cooking", skill("Cooking", 10, 75), "Horde", 20, org, hop)
    check("orgrimmar cooking stays on Zamja", hordeCookWorld[1].npcName == "Zamja" and hordeCookWorld[1].map == 1454)
    local hordeExpertWorld = JustLevelProfessions.Guide("Alchemy", skill("Alchemy", 130, 150), "Horde", 25, org, hop)
    check("orgrimmar horde alchemy expert stays Halsey with world yards", hordeExpertWorld[1].npcName == "Doctor Herbert Halsey")
    local hordeArtisanWorld = JustLevelProfessions.Guide("Alchemy", skill("Alchemy", 200, 225), "Horde", 40, org, hop)
    check("orgrimmar horde alchemy artisan stays Shurome", hordeArtisanWorld[1].npcName == "Master Mycologist Shurome")

    C_Map = previousMap
    CreateVector2D = previousVector
end
worldCookCheck()

function sameList(a, b)
    if #a ~= #b then
        return false
    end
    for i = 1, #a do
        if a[i] ~= b[i] then
            return false
        end
    end
    return true
end
