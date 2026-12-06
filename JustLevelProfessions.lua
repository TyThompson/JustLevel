-- Where to raise a profession's skill cap on WoW Forever.
-- One stop per profession: the nearest trainer, book vendor, or rank quest.
-- Each profession is its own guide. Learned ones sit in Professions. The rest sit in Inactive.
-- Coordinates are uiMapID and 0-1, the same shape Shortest Path expects.
-- Trainer ranks and pins follow the Warcraft Tavern Forever trainer list.
-- Expert Cooking, Fishing, and First Aid are books. Artisan for those three is a quest.

JustLevelProfessions = JustLevelProfessions or {}

local MAP = {
    Elwynn = 1429,
    DunMorogh = 1426,
    Teldrassil = 1438,
    Durotar = 1411,
    Mulgore = 1412,
    Tirisfal = 1420,
    Redridge = 1433,
    Duskwood = 1431,
    LochModan = 1432,
    Wetlands = 1437,
    Darkshore = 1439,
    Ashenvale = 1440,
    Barrens = 1413,
    Silverpine = 1421,
    Stonetalon = 1442,
    Desolace = 1443,
    Feralas = 1444,
    Tanaris = 1446,
    Felwood = 1448,
    Moonglade = 1450,
    Dustwallow = 1445,
    Stranglethorn = 1434,
    Swamp = 1435,
    Badlands = 1418,
    Hinterlands = 1425,
    Hillsbrad = 1424,
    Arathi = 1417,
    Alterac = 1416,
    Stormwind = 1453,
    Ironforge = 1455,
    Darnassus = 1457,
    Orgrimmar = 1454,
    ThunderBluff = 1456,
    Undercity = 1458,
    Hyjal = 2482,
    Zephras = 2521,
    Riverglades = 2548,
}

local A, H, B = "Alliance", "Horde", "Both"

-- up: this trainer can open every bracket through that cap.
-- only: a book or a quest opens that one bracket and nothing under it.
local function pin(name, map, x, y, place, faction, up, only, kind, book, inside)
    return {
        name = name,
        map = MAP[map],
        x = x,
        y = y,
        place = place,
        faction = faction,
        up = up,
        only = only,
        kind = kind or "train",
        book = book,
        inside = inside,
    }
end

local SOURCES = {
    Alchemy = {
        pin("Alchemist Narett", "Dustwallow", 0.640, 0.476, "Theramore", A, 150),
        pin("Jaxin Chong", "Stranglethorn", 0.280, 0.780, "Booty Bay", B, 150),
        pin("Kylanna", "Ashenvale", 0.508, 0.671, "Silverwind Refuge", A, 150),
        pin("Lilyssia Nightbreeze", "Stormwind", 0.555, 0.854, "Stormwind", A, 150),
        pin("Tally Berryfizz", "Ironforge", 0.672, 0.542, "Ironforge", A, 150),
        pin("Ainethil", "Darnassus", 0.555, 0.231, "Darnassus", A, 225),
        pin("Linzy Blackbolt", "Alterac", 0.187, 0.624, "Dalaran", A, 225),
        pin("Patricia Egan", "Alterac", 0.187, 0.624, "Dalaran", A, 225),
        pin("Sylvanna Forestmoon", "Darnassus", 0.561, 0.243, "Darnassus", A, 225),
        pin("Kylanna Windwhisper", "Feralas", 0.326, 0.437, "Feathermoon Stronghold", A, 300),
        pin("Master Mycologist Shurome", "Felwood", 0.515, 0.819, "Emerald Sanctuary", B, 300),
        pin("Bena Winterhoof", "ThunderBluff", 0.466, 0.332, "Thunder Bluff", H, 150),
        pin("Doctor Marsh", "Undercity", 0.516, 0.754, "Undercity", H, 150),
        pin("Serge Hinott", "Hillsbrad", 0.615, 0.192, "Tarren Mill", H, 150),
        pin("Yelmak", "Orgrimmar", 0.564, 0.338, "Orgrimmar", H, 150),
        pin("Doctor Herbert Halsey", "Undercity", 0.483, 0.723, "Undercity", H, 225),
        pin("Rogvar", "Swamp", 0.483, 0.555, "Stonard", H, 300),
    },
    Blacksmithing = {
        pin("Clarise Gnarltree", "Duskwood", 0.740, 0.481, "Darkshire", A, 150),
        pin("Daeann Steelwind", "Zephras", 0.654, 0.800, "Valanaar", B, 150),
        pin("Rotgath Stonebeard", "Ironforge", 0.512, 0.432, "Ironforge", A, 150),
        pin("Therum Deepforge", "Stormwind", 0.634, 0.370, "Stormwind", A, 150),
        pin("Alard Schmied", "Alterac", 0.197, 0.632, "Dalaran", A, 225),
        pin("Bengus Deepforge", "Ironforge", 0.516, 0.424, "Ironforge", A, 225),
        pin("Brikk Keencraft", "Stranglethorn", 0.290, 0.755, "Booty Bay", B, 300),
        pin("Angus Hammerhand", "Tirisfal", 0.212, 0.458, "Bandarion Keep", H, 150),
        pin("James Van Brunt", "Undercity", 0.616, 0.302, "Undercity", H, 150),
        pin("Karn Stonehoof", "ThunderBluff", 0.397, 0.555, "Thunder Bluff", H, 150),
        pin("Snarl", "Orgrimmar", 0.798, 0.234, "Orgrimmar", H, 150),
        pin("Traugh", "Barrens", 0.512, 0.288, "the Crossroads", H, 150),
        pin("Saru Steelfury", "Orgrimmar", 0.824, 0.235, "Orgrimmar", H, 225),
    },
    Enchanting = {
        pin("Gimble Thistlefuzz", "Ironforge", 0.602, 0.456, "Ironforge", A, 150),
        pin("Lucan Cordell", "Stormwind", 0.529, 0.743, "Stormwind", A, 150),
        pin("Taladan", "Darnassus", 0.586, 0.136, "Darnassus", A, 150),
        pin("Xylinnia Starshine", "Feralas", 0.316, 0.442, "Feathermoon Stronghold", A, 150),
        pin("Kitta Firewind", "Elwynn", 0.649, 0.707, "the Tower of Azora", A, 225),
        pin("Melanie Sable", "Riverglades", 0.662, 0.833, "Farholde Keep", A, 225),
        pin("Vanessa Sellers", "Alterac", 0.168, 0.624, "Dalaran", A, 225),
        -- Annora stands inside Uldaman. The pin is the Badlands entrance.
        pin("Annora", "Badlands", 0.446, 0.121, "Uldaman", B, 300, nil, "train", nil, true),
        pin("Godan", "Orgrimmar", 0.536, 0.383, "Orgrimmar", H, 150),
        pin("Lavinia Crowe", "Undercity", 0.625, 0.613, "Undercity", H, 150),
        pin("Teg Dawnstrider", "ThunderBluff", 0.452, 0.385, "Thunder Bluff", H, 150),
        pin("Hgarth", "Stonetalon", 0.492, 0.572, "Sun Rock Retreat", H, 225),
    },
    Engineering = {
        pin("Finbus Geargrind", "Duskwood", 0.775, 0.486, "Darkshire", A, 150),
        pin("Lilliam Sparkspindle", "Stormwind", 0.620, 0.306, "Stormwind", A, 150),
        pin("Trixie Quikswitch", "Ironforge", 0.682, 0.442, "Ironforge", A, 150),
        pin("Springspindle Fizzlegear", "Ironforge", 0.688, 0.452, "Ironforge", A, 225),
        pin("Buzzek Bracketswing", "Tanaris", 0.522, 0.276, "Gadgetzan", B, 300),
        pin("Kaylaena Springwhisper", "Hyjal", 0.602, 0.614, "Mount Hyjal", B, 300),
        pin("Franklin Lloyd", "Undercity", 0.765, 0.750, "Undercity", H, 150),
        pin("Nogg", "Orgrimmar", 0.758, 0.252, "Orgrimmar", H, 150),
        pin("Roxxik", "Orgrimmar", 0.760, 0.250, "Orgrimmar", H, 225),
    },
    Herbalism = {
        pin("Alma Jainrose", "Redridge", 0.168, 0.468, "Lakeshire", A, 300),
        pin("Brant Jasperbloom", "Dustwallow", 0.641, 0.475, "Theramore", A, 300),
        pin("Cylania Rootstalker", "Ashenvale", 0.506, 0.670, "Silverwind Refuge", A, 300),
        pin("Edward Egan", "Alterac", 0.184, 0.634, "Dalaran", A, 300),
        pin("Firodren Mooncaller", "Darnassus", 0.479, 0.686, "Darnassus", A, 300),
        pin("Flora Silverwind", "Stranglethorn", 0.276, 0.778, "Booty Bay", B, 300),
        pin("Halassa Fernbreeze", "Zephras", 0.431, 0.435, "Shen'dar Village", B, 300),
        pin("Herbalist Pomeroy", "Elwynn", 0.399, 0.483, "Elwynn Forest", A, 300),
        pin("Kali Healtouch", "LochModan", 0.366, 0.484, "Thelsamar", A, 300),
        pin("Malorne Bladeleaf", "Teldrassil", 0.577, 0.606, "Dolanaar", A, 300),
        pin("Malvor", "Moonglade", 0.456, 0.468, "Nighthaven", B, 300),
        pin("Reyna Stonebranch", "Ironforge", 0.556, 0.580, "Ironforge", A, 300),
        pin("Shylamiir", "Stormwind", 0.314, 0.629, "Stormwind", A, 300),
        pin("Syriel Nightrain", "Zephras", 0.579, 0.755, "Valanaar", B, 300),
        pin("Tannysa", "Stormwind", 0.545, 0.839, "Stormwind", A, 300),
        pin("Telurinon Moonshadow", "Wetlands", 0.080, 0.559, "Menethil Harbor", A, 300),
        pin("Angrun", "Stranglethorn", 0.322, 0.276, "Grom'gol", H, 300),
        pin("Aranae Venomblood", "Hillsbrad", 0.618, 0.197, "Tarren Mill", H, 300),
        pin("Faruza", "Tirisfal", 0.599, 0.521, "Brill", H, 300),
        pin("Jandi", "Orgrimmar", 0.556, 0.400, "Orgrimmar", H, 300),
        pin("Komin Winterhoof", "ThunderBluff", 0.497, 0.396, "Thunder Bluff", H, 300),
        pin("Martha Alliestar", "Undercity", 0.548, 0.501, "Undercity", H, 300),
        pin("Mishiki", "Durotar", 0.554, 0.751, "Sen'jin Village", H, 300),
        pin("Ruw", "Feralas", 0.760, 0.434, "Camp Mojache", H, 300),
    },
    Leatherworking = {
        pin("Aayndia Floralwind", "Ashenvale", 0.359, 0.521, "Astranaar", A, 150),
        pin("Emerii Tallgust", "Zephras", 0.638, 0.807, "Valanaar", B, 150),
        pin("Faldron", "Darnassus", 0.644, 0.216, "Darnassus", A, 150),
        pin("Fimble Finespindle", "Ironforge", 0.398, 0.335, "Ironforge", A, 150),
        pin("Simon Tanner", "Stormwind", 0.719, 0.627, "Stormwind", A, 150),
        pin("Telonis", "Darnassus", 0.646, 0.215, "Darnassus", A, 225),
        pin("Drakk Stonehand", "Hinterlands", 0.134, 0.434, "Aerie Peak", A, 300),
        pin("Arthur Moore", "Undercity", 0.706, 0.585, "Undercity", H, 150),
        pin("Brawn", "Stranglethorn", 0.314, 0.288, "Grom'gol", H, 150),
        pin("Karolek", "Orgrimmar", 0.626, 0.448, "Orgrimmar", H, 150),
        pin("Krulmoo Fullmoon", "Barrens", 0.449, 0.595, "Camp Taurajo", H, 150),
        pin("Narv Hidecrafter", "Desolace", 0.552, 0.563, "Ghost Walker Post", H, 150),
        pin("Tarn", "ThunderBluff", 0.425, 0.430, "Thunder Bluff", H, 150),
        pin("Una", "ThunderBluff", 0.417, 0.427, "Thunder Bluff", H, 225),
        pin("Hahrana Ironhide", "Feralas", 0.744, 0.431, "Camp Mojache", H, 300),
    },
    Mining = {
        pin("Brock Stoneseeker", "LochModan", 0.372, 0.469, "Thelsamar", A, 300),
        pin("Dank Drizzlecut", "DunMorogh", 0.691, 0.555, "Gol'Bolar Quarry", A, 300),
        pin("Gelman Stonehand", "Stormwind", 0.591, 0.377, "Stormwind", A, 300),
        pin("Geofram Bouldertoe", "Ironforge", 0.503, 0.280, "Ironforge", A, 300),
        pin("Grungle", "Riverglades", 0.777, 0.519, "Powderfuse Port", B, 300),
        pin("Halavuul Cragwind", "Zephras", 0.654, 0.804, "Valanaar", B, 300),
        pin("Kurdram Stonehammer", "Darkshore", 0.382, 0.410, "Auberdine", A, 300),
        pin("Matt Johnson", "Duskwood", 0.740, 0.496, "Darkshire", A, 300),
        pin("Messana Crestwind", "Zephras", 0.447, 0.445, "Shen'dar Village", B, 300),
        pin("Pikkle", "Tanaris", 0.510, 0.280, "Gadgetzan", B, 300),
        pin("Yarr Hammerstone", "DunMorogh", 0.500, 0.504, "Kharanos", A, 300),
        pin("Brek Stonehoof", "ThunderBluff", 0.345, 0.575, "Thunder Bluff", H, 300),
        pin("Brom Killian", "Undercity", 0.559, 0.360, "Undercity", H, 300),
        pin("Johan Focht", "Silverpine", 0.433, 0.406, "the Sepulcher", H, 300),
        pin("Krunn", "Durotar", 0.518, 0.407, "Razor Hill", H, 300),
        pin("Makaru", "Orgrimmar", 0.730, 0.270, "Orgrimmar", H, 300),
    },
    Skinning = {
        pin("Balthus Stoneflayer", "Ironforge", 0.396, 0.328, "Ironforge", A, 300),
        pin("Eladriel", "Darnassus", 0.642, 0.217, "Darnassus", A, 300),
        pin("Helene Peltskinner", "Elwynn", 0.463, 0.622, "Goldshire", A, 300),
        pin("Ishlee Breezewhisper", "Zephras", 0.596, 0.759, "Valanaar", B, 300),
        pin("Jayla", "Ashenvale", 0.501, 0.672, "Silverwind Refuge", A, 300),
        pin("Maris Granger", "Stormwind", 0.723, 0.623, "Stormwind", A, 300),
        pin("Mendalass Tattermend", "Zephras", 0.432, 0.434, "Shen'dar Village", B, 300),
        pin("Radnaal Maneweaver", "Teldrassil", 0.421, 0.500, "Teldrassil", A, 300),
        pin("Wilma Ranthal", "Redridge", 0.836, 0.711, "Redridge Mountains", A, 300),
        pin("Dranh", "Barrens", 0.451, 0.590, "Camp Taurajo", H, 300),
        pin("Killian Hagey", "Undercity", 0.710, 0.595, "Undercity", H, 300),
        pin("Kulleg Stonehorn", "Feralas", 0.744, 0.430, "Camp Mojache", H, 300),
        pin("Malux", "Desolace", 0.232, 0.698, "Shadowprey Village", H, 300),
        pin("Mooranta", "ThunderBluff", 0.447, 0.433, "Thunder Bluff", H, 300),
        pin("Rand Rhobart", "Tirisfal", 0.656, 0.601, "Tirisfal Glades", H, 300),
        pin("Thuwd", "Orgrimmar", 0.631, 0.453, "Orgrimmar", H, 300),
        pin("Yonn Deepcut", "Mulgore", 0.450, 0.614, "Bloodhoof Village", H, 300),
    },
    Tailoring = {
        pin("Grarnik Goodstitch", "Stranglethorn", 0.286, 0.768, "Booty Bay", B, 150),
        pin("Jormund Stonebrow", "Ironforge", 0.440, 0.304, "Ironforge", A, 150),
        pin("Me'lynn", "Darnassus", 0.626, 0.226, "Darnassus", A, 150),
        pin("Othesia Evengale", "Zephras", 0.644, 0.811, "Valanaar", B, 150),
        pin("Sellandus", "Stormwind", 0.523, 0.834, "Stormwind", A, 150),
        pin("Taleen Shimmerthread", "Zephras", 0.448, 0.443, "Shen'dar Village", B, 150),
        pin("Charles Worth", "Alterac", 0.179, 0.607, "Dalaran", A, 225),
        pin("Georgio Bolero", "Stormwind", 0.533, 0.817, "Stormwind", A, 225),
        pin("Lawrence Schneider", "Stormwind", 0.535, 0.818, "Stormwind", A, 225),
        pin("Timothy Worthington", "Dustwallow", 0.662, 0.516, "Theramore", A, 300),
        pin("Magar", "Orgrimmar", 0.637, 0.500, "Orgrimmar", H, 150),
        pin("Mahani", "Barrens", 0.448, 0.595, "Camp Taurajo", H, 150),
        pin("Rhiannon Davis", "Undercity", 0.704, 0.296, "Undercity", H, 150),
        pin("Tepa", "ThunderBluff", 0.439, 0.448, "Thunder Bluff", H, 150),
        pin("Josef Gregorian", "Undercity", 0.708, 0.306, "Undercity", H, 225),
        pin("Daryl Stack", "Hillsbrad", 0.636, 0.208, "Tarren Mill", H, 300),
    },
    Cooking = {
        pin("Alegorn", "Darnassus", 0.489, 0.213, "Darnassus", A, 150),
        pin("Cook Ghilm", "DunMorogh", 0.684, 0.545, "Gol'Bolar Quarry", A, 150),
        pin("Crystal Boughman", "Redridge", 0.177, 0.436, "Lakeshire", A, 150),
        pin("Daryl Riknussun", "Ironforge", 0.604, 0.381, "Ironforge", A, 150),
        pin("Gremlock Pilsnor", "DunMorogh", 0.476, 0.524, "Kharanos", A, 150),
        pin("Hnaz Blunderflame", "Hyjal", 0.156, 0.502, "Elderwild", A, 150),
        pin("Katherine Lee", "Alterac", 0.125, 0.657, "Dalaran", A, 150),
        pin("Nyalah Brightfire", "Zephras", 0.606, 0.727, "Valanaar", B, 150),
        pin("Stephen Ryback", "Stormwind", 0.783, 0.531, "Stormwind", A, 150),
        pin("Tomas", "Elwynn", 0.443, 0.660, "Goldshire", A, 150),
        pin("Zarrin", "Teldrassil", 0.571, 0.612, "Dolanaar", A, 150),
        pin("Zerril Softbreeze", "Zephras", 0.438, 0.439, "Shen'dar Village", B, 150),
        pin("Aska Mistrunner", "ThunderBluff", 0.510, 0.523, "Thunder Bluff", H, 150),
        pin("Cook Torka", "Durotar", 0.511, 0.425, "Razor Hill", H, 150),
        pin("Duhng", "Barrens", 0.552, 0.318, "the Crossroads", H, 150),
        pin("Eunice Burch", "Undercity", 0.626, 0.448, "Undercity", H, 150),
        pin("Gorg", "Riverglades", 0.588, 0.445, "Rog'mar", H, 150),
        pin("Mudduk", "Stranglethorn", 0.314, 0.280, "Grom'gol", H, 150),
        pin("Ortak Lomgok", "Hyjal", 0.132, 0.528, "Elderwild", H, 150),
        pin("Pyall Silentstride", "Mulgore", 0.451, 0.615, "Bloodhoof Village", H, 150),
        pin("William Pickman", "Tirisfal", 0.618, 0.515, "Brill", H, 150),
        pin("Zamja", "Orgrimmar", 0.574, 0.538, "Orgrimmar", H, 150),
        pin("Shandrina", "Ashenvale", 0.495, 0.670, "Silverwind Refuge", A, nil, 225, "buy", "Expert Cookbook"),
        pin("Wulan", "Desolace", 0.261, 0.697, "Shadowprey Village", H, nil, 225, "buy", "Expert Cookbook"),
        pin("Dirge Quikcleave", "Tanaris", 0.526, 0.279, "Gadgetzan", B, nil, 300, "talk"),
    },
    Fishing = {
        pin("Androl Oakhand", "Teldrassil", 0.558, 0.935, "Rut'theran Village", A, 150),
        pin("Arnold Leland", "Stormwind", 0.551, 0.696, "Stormwind", A, 150),
        pin("Astaia", "Darnassus", 0.475, 0.565, "Darnassus", A, 150),
        pin("Baelann Swiftcurrent", "Zephras", 0.632, 0.757, "Valanaar", B, 150),
        pin("Brannock", "Feralas", 0.322, 0.414, "Feathermoon Stronghold", A, 150),
        pin("Donald Rabonne", "Hillsbrad", 0.503, 0.643, "Southshore", A, 150),
        pin("Fenn Fairweather", "Zephras", 0.450, 0.484, "Shen'dar Village", B, 150),
        pin("Grimnur Stonebrand", "Ironforge", 0.485, 0.062, "Ironforge", A, 150),
        pin("Harold Riggs", "Wetlands", 0.082, 0.583, "Menethil Harbor", A, 150),
        pin("Hunter Moore", "Hillsbrad", 0.540, 0.806, "Hillsbrad Foothills", A, 150),
        pin("Krix", "Riverglades", 0.793, 0.547, "Powderfuse Port", B, 150),
        pin("Lee Brown", "Elwynn", 0.476, 0.623, "Goldshire", A, 150),
        pin("Matthew Hooper", "Redridge", 0.215, 0.510, "Lakeshire", A, 150),
        pin("Myizz Luckycatch", "Stranglethorn", 0.275, 0.772, "Booty Bay", B, 150),
        pin("Paxton Ganter", "DunMorogh", 0.356, 0.404, "Iceflow Lake", A, 150),
        pin("Warg Deepwater", "LochModan", 0.405, 0.394, "Loch Modan", A, 150),
        pin("Armand Cromwell", "Undercity", 0.810, 0.295, "Undercity", H, 150),
        pin("Clyde Kellen", "Tirisfal", 0.671, 0.510, "Brightwater Lake", H, 150),
        pin("Kah Mistrunner", "ThunderBluff", 0.564, 0.476, "Thunder Bluff", H, 150),
        pin("Katoom the Angler", "Hinterlands", 0.805, 0.815, "Revantusk Village", H, 150),
        pin("Kil'Hiwana", "Ashenvale", 0.107, 0.335, "Zoram'gar", H, 150),
        pin("Lau'Tiki", "Durotar", 0.532, 0.815, "Sen'jin Village", H, 150),
        pin("Lui'Mala", "Desolace", 0.227, 0.727, "Shadowprey Village", H, 150),
        pin("Lumak", "Orgrimmar", 0.697, 0.293, "Orgrimmar", H, 150),
        pin("Uthan Stillwater", "Mulgore", 0.442, 0.639, "Bloodhoof Village", H, 150),
        pin("Old Man Heming", "Stranglethorn", 0.275, 0.770, "Booty Bay", B, nil, 225, "buy", "Expert Fishing - The Bass and You"),
        pin("Nat Pagle", "Dustwallow", 0.585, 0.598, "Dustwallow Marsh", B, nil, 300, "talk"),
    },
    ["First Aid"] = {
        pin("Angelique Butler", "Alterac", 0.171, 0.610, "Dalaran", A, 150),
        pin("Byancie", "Teldrassil", 0.554, 0.569, "Dolanaar", A, 150),
        pin("Dannelor", "Darnassus", 0.515, 0.137, "Darnassus", A, 150),
        pin("Fremal Doohickey", "Wetlands", 0.108, 0.611, "Menethil Harbor", A, 150),
        pin("Melasa Fairmend", "Zephras", 0.631, 0.726, "Valanaar", B, 150),
        pin("Michelle Belle", "Elwynn", 0.434, 0.657, "Goldshire", A, 150),
        pin("Naleeia Tattermend", "Zephras", 0.431, 0.463, "Shen'dar Village", B, 150),
        pin("Nissa Firestone", "Ironforge", 0.548, 0.586, "Ironforge", A, 150),
        pin("Shaina Fuller", "Stormwind", 0.529, 0.449, "Stormwind", A, 150),
        pin("Thamner Pol", "DunMorogh", 0.472, 0.526, "Kharanos", A, 150),
        pin("Arnok", "Orgrimmar", 0.340, 0.843, "Orgrimmar", H, 150),
        pin("Mary Edras", "Undercity", 0.735, 0.555, "Undercity", H, 150),
        pin("Nurse Neela", "Tirisfal", 0.618, 0.528, "Brill", H, 150),
        pin("Pand Stonebinder", "ThunderBluff", 0.292, 0.217, "Thunder Bluff", H, 150),
        pin("Rawrk", "Durotar", 0.540, 0.420, "Razor Hill", H, 150),
        pin("Vira Younghoof", "Mulgore", 0.462, 0.648, "Bloodhoof Village", H, 150),
        pin("Deneb Walker", "Arathi", 0.270, 0.588, "Stromgarde Keep", A, nil, 225, "buy", "Expert First Aid - Under Wraps"),
        pin("Balai Lok'Wein", "Dustwallow", 0.365, 0.305, "Brackenwall Village", H, nil, 225, "buy", "Expert First Aid - Under Wraps"),
        pin("Doctor Gustaf VanHowzen", "Dustwallow", 0.675, 0.488, "Theramore", A, nil, 300, "talk"),
        pin("Doctor Gregory Victor", "Arathi", 0.735, 0.369, "Hammerfall", H, nil, 300, "talk"),
    },
}

-- Previous cap, new cap. Primary professions train Artisan at 200.
-- Cooking, Fishing, and First Aid reach the Expert book and the Artisan quest on their own gates.
local DEFAULT_GATE = {
    [150] = { skill = 50, level = 10 },
    [225] = { skill = 125, level = 20 },
    [300] = { skill = 200, level = 35 },
}

local PROF_GATE = {
    Cooking = {
        [150] = { skill = 50, level = 10 },
        [225] = { skill = 125 },
        [300] = { skill = 225, level = 35 },
    },
    Fishing = {
        [150] = { skill = 50, level = 10 },
        [225] = { skill = 125, level = 20 },
        [300] = { skill = 225, level = 35 },
    },
    ["First Aid"] = {
        [150] = { skill = 50, level = 10 },
        [225] = { skill = 125 },
        [300] = { skill = 225, level = 35 },
    },
}

local function gateFor(profession, cap)
    local gates = PROF_GATE[profession] or DEFAULT_GATE
    return gates[cap]
end

local function bracketCap(maxRank)
    maxRank = tonumber(maxRank) or 0
    if maxRank >= 300 then
        return nil
    end
    if maxRank >= 225 then
        return 300
    end
    if maxRank >= 150 then
        return 225
    end
    if maxRank >= 75 then
        return 150
    end
    return nil
end

local function bracketFloor(cap)
    if cap == 150 then return 75 end
    if cap == 225 then return 150 end
    if cap == 300 then return 225 end
    return 0
end

function JustLevelProfessions.Known(name)
    return SOURCES[name] ~= nil
end

local function serves(source, faction)
    return source.faction == "Both" or source.faction == faction
end

local function teaches(source, cap)
    if source.only then
        return source.only == cap
    end
    return source.up ~= nil and source.up >= cap
end

local function hopSeconds(travel, from, to)
    local hop = travel(from, to)
    if type(hop) ~= "number" or hop < 0 then
        return 2400
    end
    return hop
end

local function defaultTravel(from, to)
    if not from or not to or not from.map or not to.map or not from.x or not to.x then
        return 2400
    end
    if from.map == to.map then
        local dx = from.x - to.x
        local dy = (from.y or 0) - (to.y or 0)
        return math.sqrt(dx * dx + dy * dy) * 600
    end
    return 1500
end

local function nearer(hop, name, bestHop, bestName)
    if not bestHop then
        return true
    end
    if hop < bestHop - 1e-9 then
        return true
    end
    if math.abs(hop - bestHop) <= 1e-9 and name < bestName then
        return true
    end
    return false
end

local function sentence(source, profession, floor, cap, playerLevel, needLevel)
    local range = floor .. " - " .. cap
    local where
    if source.inside then
        where = "inside " .. source.place
    else
        where = "here in " .. source.place
    end
    local line
    if source.kind == "buy" then
        line = string.format("Buy %s from %s %s to go from %s %s", source.book, source.name, where, range, profession)
    elseif source.kind == "talk" then
        line = string.format("Talk to %s %s to go from %s %s", source.name, where, range, profession)
    else
        line = string.format("Train with %s %s to go from %s %s", source.name, where, range, profession)
    end
    if needLevel and playerLevel < needLevel then
        line = line .. ". Requires level " .. needLevel
    end
    return line
end

local function makeStep(profession, source, floor, cap, playerLevel, needLevel, hop)
    local detail = sentence(source, profession, floor, cap, playerLevel, needLevel)
    return {
        key = "prof-" .. profession .. "-" .. cap,
        title = profession .. " " .. floor .. " - " .. cap,
        detail = detail,
        routeTitle = source.name,
        kind = source.kind,
        map = source.map,
        x = source.x,
        y = source.y,
        where = source.place,
        profession = profession,
        npcName = source.name,
        targets = { { name = source.name } },
        stopKind = "talk",
        hold = true,
        guide = JustLevelGuides.ProfessionId(profession),
        workSeconds = 20,
        xp = 0,
        hopSeconds = hop,
    }
end

-- skills: { name, rank, maxRank } for each profession the character has.
-- faction is "Horde" or anything else (treated as Alliance).
-- Returns the nearest next-rank stop for each profession that can train it now,
-- closest first, and a note when the list is empty.
function JustLevelProfessions.Steps(skills, faction, playerLevel, origin, travel)
    faction = (faction == "Horde") and "Horde" or "Alliance"
    playerLevel = tonumber(playerLevel) or 1
    if playerLevel < 1 then
        playerLevel = 1
    end
    travel = travel or defaultTravel
    origin = origin or {}

    local steps = {}
    local known, capped = 0, 0
    local seen = {}

    for i = 1, #(skills or {}) do
        local skill = skills[i]
        local name = skill and skill.name
        if name and SOURCES[name] and not seen[name] then
            seen[name] = true
            known = known + 1
            local rank = tonumber(skill.rank) or 0
            local maxRank = tonumber(skill.maxRank) or 0
            local cap = bracketCap(maxRank)
            local gate = cap and gateFor(name, cap)
            if not cap then
                capped = capped + 1
            elseif not gate or rank < gate.skill then
                -- Still working the current bracket.
            else
                local best, bestHop
                local list = SOURCES[name]
                for s = 1, #list do
                    local source = list[s]
                    if serves(source, faction) and teaches(source, cap) and source.map then
                        local hop = hopSeconds(travel, origin, source)
                        if nearer(hop, source.name, bestHop, best and best.name) then
                            best, bestHop = source, hop
                        end
                    end
                end
                if best then
                    steps[#steps + 1] = makeStep(name, best, bracketFloor(cap), cap, playerLevel, gate.level, bestHop)
                end
            end
        end
    end

    table.sort(steps, function(a, b)
        if a.hopSeconds ~= b.hopSeconds then
            return a.hopSeconds < b.hopSeconds
        end
        return a.title < b.title
    end)

    local note
    if #steps == 0 then
        if known == 0 then
            note = "No professions to train."
        elseif capped == known then
            note = "Every profession is already at 300."
        else
            note = "No profession is ready for the next rank."
        end
    end
    return steps, note
end

local function headerInactive(name)
    if type(name) ~= "string" then
        return false
    end
    return string.find(string.lower(name), "inactive", 1, true) ~= nil
end

local function rememberSkill(found, name, rank, maxRank, active)
    if type(name) ~= "string" or not SOURCES[name] then
        return
    end
    rank = tonumber(rank) or 0
    maxRank = tonumber(maxRank) or 0
    if maxRank <= 0 and rank <= 0 then
        return
    end
    if maxRank <= 0 then
        maxRank = rank
    end
    local current = found[name]
    if not current or maxRank > current.maxRank or (maxRank == current.maxRank and rank > current.rank) then
        found[name] = {
            name = name,
            rank = rank,
            maxRank = maxRank,
            active = active ~= false,
        }
        return
    end
    if active ~= false then
        current.active = true
    end
end

-- A collapsed header hides its skills from GetSkillLineInfo, including an Inactive header.
local function expandSkillHeaders()
    if not (ExpandSkillHeader and GetNumSkillLines and GetSkillLineInfo) then
        return
    end
    local guard = 0
    local index = 1
    while index <= GetNumSkillLines() and guard < 80 do
        guard = guard + 1
        local _, isHeader, isExpanded = GetSkillLineInfo(index)
        if isHeader and not isExpanded then
            ExpandSkillHeader(index)
        else
            index = index + 1
        end
    end
end

function JustLevelProfessions.Scan()
    local found = {}
    expandSkillHeaders()
    if GetNumSkillLines and GetSkillLineInfo then
        local inactive = false
        for i = 1, GetNumSkillLines() do
            local name, isHeader, _, rank, _, _, maxRank = GetSkillLineInfo(i)
            local info
            if C_SkillInfo and C_SkillInfo.GetSkillLineInfo then
                info = C_SkillInfo.GetSkillLineInfo(i)
            end
            if type(info) == "table" and info.isHeader then
                inactive = headerInactive(info.name)
            elseif isHeader then
                inactive = headerInactive(name)
            else
                local active = not inactive
                if type(info) == "table" and info.isActive == false then
                    active = false
                end
                local skillName, skillRank, skillMax = name, rank, maxRank
                if type(info) == "table" and info.name then
                    skillName = info.name
                    skillRank = info.rank or rank
                    skillMax = info.maxRank or maxRank
                end
                rememberSkill(found, skillName, skillRank, skillMax, active)
            end
        end
    end
    if GetProfessions and GetProfessionInfo then
        local first, second, archaeology, fishing, cooking = GetProfessions()
        local indexes = { first, second, archaeology, fishing, cooking }
        for i = 1, #indexes do
            local index = indexes[i]
            if index then
                local name, _, rank, maxRank = GetProfessionInfo(index)
                rememberSkill(found, name, rank, maxRank, true)
            end
        end
    end
    local skills = {}
    for _, skill in pairs(found) do
        skills[#skills + 1] = skill
    end
    table.sort(skills, function(a, b)
        return a.name < b.name
    end)
    return skills
end

function JustLevelProfessions.Index(skills)
    local map = {}
    for i = 1, #(skills or {}) do
        local skill = skills[i]
        if skill and skill.name then
            map[skill.name] = skill
        end
    end
    return map
end

local function learnSentence(source, profession)
    local where
    if source.inside then
        where = "inside " .. source.place
    else
        where = "here in " .. source.place
    end
    return string.format("Train with %s %s to learn %s", source.name, where, profession)
end

local function learnSteps(name, faction, playerLevel, origin, travel)
    faction = (faction == "Horde") and "Horde" or "Alliance"
    travel = travel or defaultTravel
    origin = origin or {}
    local best, bestHop
    local list = SOURCES[name]
    for s = 1, #list do
        local source = list[s]
        if serves(source, faction) and teaches(source, 75) and source.map then
            local hop = hopSeconds(travel, origin, source)
            if nearer(hop, source.name, bestHop, best and best.name) then
                best, bestHop = source, hop
            end
        end
    end
    if not best then
        return {}, "No trainer found for " .. name .. "."
    end
    local step = makeStep(name, best, 1, 75, playerLevel, nil, bestHop)
    step.title = name
    step.detail = learnSentence(best, name)
    step.key = "prof-" .. name .. "-learn"
    return { step }, nil
end

-- One profession's next stop. A missing skill is the trainer who teaches it.
-- skill is { name, rank, maxRank } or nil when the character does not have it.
function JustLevelProfessions.Guide(name, skill, faction, playerLevel, origin, travel)
    if not SOURCES[name] then
        return {}, nil
    end
    local rank = skill and tonumber(skill.rank) or 0
    local maxRank = skill and tonumber(skill.maxRank) or 0
    if maxRank <= 0 then
        return learnSteps(name, faction, playerLevel, origin, travel)
    end
    local steps, _ = JustLevelProfessions.Steps({
        { name = name, rank = rank, maxRank = maxRank },
    }, faction, playerLevel, origin, travel)
    if #steps > 0 then
        return steps, nil
    end
    if maxRank >= 300 then
        return steps, name .. " is already at 300."
    end
    local cap = bracketCap(maxRank)
    local gate = cap and gateFor(name, cap)
    if gate and gate.skill and rank < gate.skill then
        local line = string.format("%s is %d / %d. The next rank opens at %d.", name, rank, maxRank, gate.skill)
        if gate.level and (tonumber(playerLevel) or 1) < gate.level then
            line = line .. " Requires level " .. gate.level .. "."
        end
        return steps, line
    end
    return steps, name .. " is " .. rank .. " / " .. maxRank .. "."
end

local listed = {}
for i = 1, #JustLevelGuides.LIST do
    local guide = JustLevelGuides.LIST[i]
    if guide.profession then
        if listed[guide.profession] then
            error("JustLevel lists " .. guide.profession .. " twice")
        end
        listed[guide.profession] = true
        if guide.name ~= guide.profession then
            error("JustLevel profession guide name must be " .. guide.profession)
        end
        if not SOURCES[guide.profession] then
            error("JustLevel is missing trainers for " .. guide.profession)
        end
    end
end
for name in pairs(SOURCES) do
    if not listed[name] then
        error("JustLevel is missing a profession folder entry for " .. name)
    end
end
