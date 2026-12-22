-- Brotherhood of the Horse. Alliance only. Steps you can do now are nearest
-- first. Twilight's Shroud and Krol'dok come after the keep chains that unlock them.

local pin = JustLevelReps.Pin
local step = JustLevelReps.Step
local quest = JustLevelReps.Quest
local publish = JustLevelReps.Define

local R = 2548
local ALT = 1416
local SWAMP = 1435
local ARATHI = 1417
local KROL = pin(R, 0.375, 0.373, "Krol'dok Stronghold")

local DEMAR = pin(R, 0.667, 0.810, "Demar Brant", 257558)
local BENJY = pin(R, 0.549, 0.730, "Benjy Wheeler", 258317)
local CORNELIUS = pin(R, 0.595, 0.640, "Watcher Cornelius", 259352)
local ASHE = pin(R, 0.668, 0.811, "Ashe Amberhall", 257591)
local CLAIRE = pin(R, 0.477, 0.473, "Apprentice Claire", 256831)
local RIFTAN = pin(R, 0.307, 0.491, "Sergeant Riftan", 258023)
local ROWLAND = pin(R, 0.618, 0.831, "Sister Rowland", 262031)
local LOWLEY = pin(R, 0.655, 0.790, "Brother Lowley", 263613)
local TESSA = pin(R, 0.638, 0.822, "Tessa Dawnbright", 263089)
local GRAY = pin(R, 0.788, 0.542, "Gray Dawnbright", 263120)
local ZIZ = pin(R, 0.788, 0.540, "Innkeeper Zizplink", 255894)
local DALTON = pin(R, 0.396, 0.747, "Cedric Dalton", 259353)
local HALLIGAN = pin(R, 0.412, 0.629, "Halligan Turner", 256438)
local EMBER = pin(R, 0.662, 0.796, "Ember Bladewhisper", 260080)
local ELBRIM = pin(R, 0.528, 0.424, "Farmer Elbrim", 258697)
local DUNSTON = pin(R, 0.685, 0.128, "Dunston Willis", 259057)
local RYAN = pin(R, 0.261, 0.408, "Marshal Ryan", 257250)

publish({
    id = "brotherhood-of-the-horse",
    name = "Brotherhood of the Horse",
    blurb = "Level 36 · Alliance · Riverglades",
    search = "Brotherhood of the Horse reputation Riverglades Farholde Demar Brant Krol'dok",
    aliases = { "brotherhood", "brotherhood of the horse", "farholde" },
    level = 36,
    faction = "Alliance",
    factionId = 2826,
    quests = {
        quest(94613, "My Kingdom for a Horse", 38, DEMAR, BENJY, {
            step("talk", R, 0.549, 0.730, "Benjy Wheeler", "Ask at Wheeler's Grange about the missing horses.", 258317),
        }),
        quest(94614, "Freshwater Fiends", 38, BENJY, BENJY, {
            step("kill", R, 0.500, 0.760, "Mudfin murlocs", "Kill 8 Mudfin Oracles and 8 Mudfin Warriors along the river."),
        }),
        quest(94615, "Foal Play", 38, BENJY, BENJY, {
            step("object", R, 0.545, 0.781, "Track", "Search the stables at Wheeler's Grange for the missing horses."),
        }, { after = { 94613 } }),
        quest(94617, "Coyote Huntin'", 38, BENJY, BENJY, {
            step("kill", R, 0.548, 0.852, "Sootfur", "Kill Sootfur and bring the pelt to Benjy Wheeler.", 258522),
        }, { after = { 94615 } }),
        quest(94618, "Wheeler's Fleeing Steeds", 38, BENJY, pin(R, 0.537, 0.663, "Lost Horse", 259254), {
            step("talk", R, 0.537, 0.663, "Lost Horse", "Find a horse that fled the grange and give it feed.", 259254),
        }, { after = { 94615 } }),
        quest(94992, "Rescue Roundup", 38, pin(R, 0.537, 0.663, "Lost Horse", 259254), BENJY, {
            step("escort", R, 0.551, 0.730, "Wheeler's Grange", "Bring the lost horse back to Wheeler's Grange."),
        }, { after = { 94618 } }),
        quest(95983, "A Feast for Buzzards", 38, pin(R, 0.616, 0.588, "Picked Carcass", 263316), CORNELIUS, {
            step("talk", R, 0.595, 0.640, "Watcher Cornelius", "Take the Gnawed Skull to Watcher Cornelius.", 259352),
        }),
        quest(94924, "Hunting the Hunters", 39, CORNELIUS, CORNELIUS, {
            step("kill", R, 0.600, 0.550, "Rog'mar Poacher", "Kill 12 Rog'mar Poachers."),
        }),
        quest(94925, "A Fur Trade", 39, CORNELIUS, CORNELIUS, {
            step("item", R, 0.590, 0.540, "Wildplains lions", "Bring 8 Prized Lion Hides to Watcher Cornelius."),
        }),
        quest(94928, "A Few Furs for Friz", 39, CORNELIUS, pin(R, 0.771, 0.529, "Friz Frazzlespark", 255897), {
            step("talk", R, 0.771, 0.529, "Friz Frazzlespark", "Deliver the lion hides to Friz at Powderfuse Port.", 255897),
        }, { after = { 94925 } }),
        quest(95064, "Preventative Measures", 39, CORNELIUS, CORNELIUS, {
            step("kill", R, 0.600, 0.370, "Rog'mar Trainee", "Kill 12 Rog'mar Trainees north of Rog'mar."),
        }, { after = { 94924 } }),
        quest(95426, "Rog'mar Supplies", 39, CORNELIUS, CORNELIUS, {
            step("object", R, 0.600, 0.360, "Rog'mar Supply Crate", "Recover 8 Horde supply crates from the training camps."),
        }, { after = { 94924 } }),
        quest(95066, "The Rog'mar Situation", 39, CORNELIUS, DEMAR, {
            step("talk", R, 0.667, 0.810, "Demar Brant", "Deliver the Rog'mar report to Demar Brant.", 257558),
        }, { after = { 95064, 95426 } }),
        quest(95984, "Song of the Strider", 39, CORNELIUS, CORNELIUS, {
            step("item", R, 0.660, 0.500, "Roving Tallstrider", "Bring an Intact Tallstrider Beak to Watcher Cornelius."),
        }, { after = { 95983 } }),
        quest(95986, "King of the Wild Plains", 41, CORNELIUS, CORNELIUS, {
            step("kill", R, 0.594, 0.539, "Ombassa", "Call Ombassa with the Tallstrider Call and take the hide.", 263315),
        }, { after = { 95984 } }),
        quest(96125, "In Need of Relief", 43, CORNELIUS, DUNSTON, {
            step("talk", R, 0.685, 0.128, "Dunston Willis", "Find Dunston Willis among the ogres in Bolder'ok.", 259057),
        }, { after = { 94924, 94925 } }),
        quest(96126, "An Ogre's Captive", 44, DUNSTON, DUNSTON, {
            step("kill", R, 0.670, 0.190, "Gronok the Butcher", "Kill Gronok the Butcher and take the key.", 263749),
        }, { after = { 96125 } }),
        quest(94927, "Dunston Checks Out", 44, DUNSTON, CORNELIUS, {
            step("escort", R, 0.670, 0.297, "Bolder'ok", "Help Dunston leave Bolder'ok, then report to Watcher Cornelius."),
        }, { after = { 96126 } }),
        quest(94877, "Saving Sunnyglade", 40, DEMAR, DEMAR, {
            step("kill", R, 0.480, 0.480, "Sunnyglade", "Kill 8 Twilight Raiders, Shadowmancers, and Neophytes."),
        }),
        quest(94879, "Scraps of Knowledge", 40, ASHE, ASHE, {
            step("object", R, 0.460, 0.490, "Twilight Page", "Collect 5 Twilight Pages in Sunnyglade."),
        }),
        quest(94881, "Curious Trinkets", 38, ASHE, ASHE, {
            step("item", R, 0.470, 0.490, "Sunnyglade cultists", "Collect 25 Twilight Charms from Shadowmancers and Neophytes."),
        }),
        quest(94907, "A Small Favor", 44, ASHE, ASHE, {
            step("kill", R, 0.266, 0.478, "Twilight Thrall", "Capture a Twilight Thrall in Twilight's Shroud with the soulstone.", 258652),
        }, { after = { 94881 } }),
        quest(94886, "The Western Front", 44, DEMAR, RIFTAN, {
            step("talk", R, 0.307, 0.491, "Sergeant Riftan", "Find Sergeant Riftan near Twilight's Shroud.", 258023),
        }, { after = { 94879 } }),
        quest(94888, "No Soldier Left Behind", 44, RIFTAN, RIFTAN, {
            step("talk", R, 0.281, 0.410, "Farholde Scout", "Rescue 5 Farholde Scouts in Twilight's Shroud."),
        }, { after = { 94886 } }),
        quest(94889, "Carving a Path", 44, RIFTAN, RIFTAN, {
            step("kill", R, 0.290, 0.430, "Twilight's Shroud", "Kill Twilight Fanatics, Corrupters, and Champions."),
        }, { after = { 94886 } }),
        quest(96015, "A Miner Problem", 43, RIFTAN, RIFTAN, {
            step("kill", R, 0.268, 0.354, "Ogre Miners", "Kill 5 Ogre Miners and 5 Twilight Subjugators in the cave."),
        }, { after = { 94886 } }),
        quest(94890, "Bring Me His Head", 46, RIFTAN, RIFTAN, {
            step("kill", R, 0.259, 0.442, "Overlord Kilgar", "Kill Overlord Kilgar and bring his head to Sergeant Riftan.", 256881),
        }, { after = { 94888, 94889 } }),
        quest(94891, "News to Farholde", 46, RIFTAN, ASHE, {
            step("talk", R, 0.668, 0.811, "Ashe Amberhall", "Return to Ashe Amberhall. This awards the Farholde Keep Tabard.", 257591),
        }, { after = { 94890 } }),
        quest(95642, "Abominable Magics", 40, CLAIRE, CLAIRE, {
            step("kill", R, 0.499, 0.461, "Sunnyglade cellar", "Enter the cellar at 49.9, 46.1 and fill the Crystal Catalyst."),
        }),
        quest(95643, "Indiscriminate Purge", 40, CLAIRE, CLAIRE, {
            step("kill", R, 0.480, 0.500, "Sunnyglade cellar", "Kill 5 Twilight Ritualists and 5 Empowered Brutes in the cave."),
        }),
        quest(95562, "Cut Off the Heads", 41, CLAIRE, CLAIRE, {
            step("kill", R, 0.449, 0.512, "Chogg'Zac", "Kill Chogg'Zac in the cave and take the heads.", 256899),
        }, { after = { 95642, 95643 } }),
        quest(94884, "An Unsettling Discovery", 41, CLAIRE, ASHE, {
            step("talk", R, 0.668, 0.811, "Ashe Amberhall", "Take the filled catalyst to Ashe Amberhall.", 257591),
        }, { after = { 95562 } }),
        quest(95603, "Bats in the Belfry", 38, ROWLAND, ROWLAND, {
            step("kill", R, 0.610, 0.850, "Farholde Cathedral", "Kill 5 Roosting Duskbats in the cathedral."),
        }),
        quest(95613, "Keeping the Light On", 38, ROWLAND, ROWLAND, {
            step("talk", R, 0.622, 0.860, "Marla Bell", "Bring 5 Holy Candles to Sister Rowland.", 262031),
        }, { after = { 95603 } }),
        quest(95615, "In Memoriam", 38, ROWLAND, ROWLAND, {
            step("object", R, 0.619, 0.837, "chapel graveyard", "Place 3 memorial candles on the graves."),
        }, { after = { 95613 } }),
        quest(96081, "Wound Dressings", 40, LOWLEY, LOWLEY, {
            step("item", R, 0.655, 0.790, "Mageweave Cloth", "Bring 20 Mageweave Cloth to Brother Lowley."),
        }, { after = { 94877 } }),
        quest(96082, "Doctor's Orderly", 40, LOWLEY, LOWLEY, {
            step("talk", R, 0.654, 0.792, "Wounded Soldier", "Bandage 3 wounded soldiers."),
        }, { after = { 96081 } }),
        quest(96083, "Clerical Quarantine", 40, LOWLEY, ROWLAND, {
            step("talk", R, 0.618, 0.831, "Sister Rowland", "Speak with Sister Rowland at the chapel.", 262031),
        }, { after = { 96082 } }),
        quest(96084, "Something's in the Water", 40, ROWLAND, ROWLAND, {
            step("object", R, 0.620, 0.563, "Freshwater Spout", "Collect a sample of the plains drinking water."),
        }, { after = { 96083 } }),
        quest(96085, "Upstream Contamination", 42, ROWLAND, ROWLAND, {
            step("kill", R, 0.594, 0.293, "Krek the Noxious", "Kill whatever is fouling the water, then return to Sister Rowland.", 263615),
        }, { after = { 96084 } }),
        quest(95561, "Apple of My Eye", 38, TESSA, TESSA, {
            step("object", R, 0.627, 0.835, "Fresh Apple", "Collect 6 Fresh Apples for Tessa Dawnbright."),
        }, { after = { 94877 } }),
        quest(95913, "Fit for a Princess", 38, TESSA, TESSA, {
            step("item", R, 0.520, 0.840, "Plains Coyote", "Collect 3 Coyote Pelts for Tessa Dawnbright."),
        }, { after = { 95561 } }),
        quest(95961, "Stepped Out", 38, TESSA, GRAY, {
            step("talk", R, 0.788, 0.542, "Gray Dawnbright", "Find Gray Dawnbright in Powderfuse Port.", 263120),
        }, { after = { 95913 } }),
        quest(95988, "Goes Down Smooth", 38, ZIZ, ZIZ, {
            step("object", R, 0.842, 0.449, "Shore Crawler", "Gather the crawler spittle and the three shop goods on Zizplink's list."),
        }, { after = { 95961 } }),
        quest(95957, "Drink Up!", 38, ZIZ, GRAY, {
            step("talk", R, 0.788, 0.542, "Gray Dawnbright", "Take the frothing mug to Gray Dawnbright.", 263120),
        }, { after = { 95988 } }),
        quest(95975, "Her World", 41, GRAY, TESSA, {
            step("object", R, 0.660, 0.560, "Wildflower", "Gather 20 Wildflowers and take them to Tessa Dawnbright."),
        }, { after = { 95957 } }),
        quest(95329, "Out in the Field", 38, DEMAR, CORNELIUS, {
            step("talk", R, 0.595, 0.640, "Watcher Cornelius", "Get a status report from Watcher Cornelius.", 259352),
        }, { after = { 94877 } }),
        quest(95059, "Frazzlespark's Crate", 36, pin(R, 0.771, 0.529, "Friz Frazzlespark", 255897), DEMAR, {
            step("talk", R, 0.667, 0.810, "Demar Brant", "Deliver the crate to Demar Brant.", 257558),
        }),
        quest(94999, "Eyes for the Watchman", 36, pin(R, 0.434, 0.824, "Eleanor Holmsby", 259050), pin(R, 0.364, 0.758, "Watcher Fredericks", 259051), {
            step("talk", R, 0.364, 0.758, "Watcher Fredericks", "Deliver Eleanor's care package to Southern Watch.", 259051),
        }),
        quest(95147, "The Lost Scout", 37, pin(R, 0.237, 0.678, "Scout Bolain", 260026), DALTON, {
            step("talk", R, 0.396, 0.747, "Cedric Dalton", "Deliver Bolain's message to Captain Dalton.", 259353),
        }),
        quest(94678, "Gnoll Infestation", 38, DALTON, DALTON, {
            step("kill", R, 0.280, 0.650, "Redridge gnolls", "Kill the Redridge Mystics, Trappers, and Brutes."),
        }),
        quest(94679, "Snargl's Snout", 40, DALTON, DALTON, {
            step("kill", R, 0.160, 0.732, "Snargl", "Kill Snargl in the Bristle Hills and take the snout.", 255906),
        }),
        quest(95148, "Southern Watch Gnoll Report", 37, DALTON, DEMAR, {
            step("talk", R, 0.667, 0.810, "Demar Brant", "Deliver the gnoll report to Demar Brant.", 257558),
        }, { after = { 95147 } }),
        quest(94842, "Unsavory Plant Food", 38, HALLIGAN, HALLIGAN, {
            step("item", R, 0.450, 0.700, "Turner's Logging Camp", "Gather crawfish shells, manure, and murloc heads."),
        }),
        quest(94843, "From Seed to Sprout", 38, HALLIGAN, HALLIGAN, {
            step("object", R, 0.384, 0.632, "Loamy Soil", "Plant 5 saplings around the lumber camp."),
        }, { after = { 94842 } }),
        quest(94931, "Stolen Saws", 38, HALLIGAN, HALLIGAN, {
            step("object", R, 0.190, 0.700, "Stolen Tools", "Recover 8 saw blades from the gnoll camps."),
        }),
        quest(94857, "If a Tree Falls, and No One Hears...", 39, pin(R, 0.461, 0.710, "Curly", 258935), pin(R, 0.414, 0.645, "Hurley", 258963), {
            step("talk", R, 0.414, 0.645, "Hurley", "Get help at Turner's Logging Camp.", 258963),
        }),
        quest(94861, "Helping Hands", 39, pin(R, 0.414, 0.645, "Hurley", 258963), HALLIGAN, {
            step("escort", R, 0.461, 0.710, "Curly", "Go with Hurley and save Curly.", 258935),
        }, { after = { 94857 } }),
        quest(95330, "Love Thy Neighbor", 37, pin(R, 0.646, 0.829, "Cassandra Wheeler", 259863), HALLIGAN, {
            step("talk", R, 0.412, 0.629, "Halligan Turner", "Deliver the surplus crops to Halligan Turner.", 256438),
        }),
        quest(94885, "Field Marshal's Log", 40, pin(R, 0.480, 0.480, "Field Marshal's Log"), DEMAR, {
            step("talk", R, 0.667, 0.810, "Demar Brant", "Deliver the log dropped by Twilight cultists to Demar Brant.", 257558),
        }, { optional = true }),
        quest(94887, "Saving Marshal Ryan", 47, DEMAR, RYAN, {
            step("talk", R, 0.261, 0.408, "Marshal Ryan", "Find Marshal Ryan in Twilight's Shroud.", 257250),
        }, { after = { 94885 } }),
        quest(94892, "Dying Wish", 47, RYAN, DEMAR, {
            step("talk", R, 0.667, 0.810, "Demar Brant", "Return Marshal Ryan's crest to Demar Brant.", 257558),
        }, { after = { 94887 } }),
        quest(94923, "Hats Off", 38, pin(R, 0.433, 0.827, "Robbie Holmsby", 259049), pin(R, 0.433, 0.827, "Robbie Holmsby", 259049), {
            step("object", R, 0.493, 0.787, "Hollow Clam Shell", "Find Robbie's hat along the river."),
        }),
        quest(95935, "Hail the Dragonslayer", 43, pin(R, 0.315, 0.732, "Scaldaron", 263141), DALTON, {
            step("talk", R, 0.396, 0.747, "Cedric Dalton", "Take the Head of Scaldaron to Captain Dalton.", 259353),
        }, { optional = true }),
        quest(94929, "Deliver the Second Shipment", 38, pin(SWAMP, 0.267, 0.598, "Watcher Biggs", 5476), DEMAR, {
            step("talk", R, 0.667, 0.810, "Demar Brant", "Bring the shipment from the Swamp of Sorrows to Demar Brant.", 257558),
        }),
        quest(95315, "The Riverglades Report", 38, pin(ARATHI, 0.458, 0.476, "Captain Nials", 2700), DEMAR, {
            step("talk", R, 0.667, 0.810, "Demar Brant", "Deliver Captain Nials' correspondence to Demar Brant.", 257558),
        }),
        quest(95156, "Stuff 'Em and Stick 'Em", 37, EMBER, EMBER, {
            step("object", R, 0.548, 0.757, "Hay Bale", "Collect 3 bundles of hay for Ember."),
        }),
        quest(95184, "The Sharpest of Blades", 38, EMBER, EMBER, {
            step("item", R, 0.662, 0.796, "Solid Sharpening Stone", "Bring 8 Solid Sharpening Stones to Ember."),
        }, { after = { 95156 } }),
        quest(95912, "WANTED: Blademaster Kaijo", 42, pin(R, 0.659, 0.811, "Wanted poster"), EMBER, {
            step("kill", R, 0.582, 0.378, "Blademaster Kaijo", "Take the Blademaster's Banner to Ember Bladewhisper.", 263071),
        }),
        quest(95991, "WANTED: Ghostmaw", 42, pin(R, 0.656, 0.808, "WANTED poster"), pin(R, 0.635, 0.851, "Wheatley", 259859), {
            step("kill", R, 0.500, 0.550, "Ghostmaw", "Take Ghostmaw's Fang to Wheatley.", 263380),
        }),
        quest(94829, "What We Lost", 40, ELBRIM, ELBRIM, {
            step("object", R, 0.481, 0.441, "Loose Soil", "Bury the farmers' mementos on the graves west of the farm."),
        }),
        quest(94858, "All That's Left", 40, ELBRIM, ELBRIM, {
            step("object", R, 0.537, 0.448, "Elbrim's barn", "Recover the doll and the locket from the barn."),
        }, { after = { 94829 } }),
        quest(94926, "Drop the Hammer", 45, pin(R, 0.666, 0.348, "Komuk", 259056), DEMAR, {
            step("talk", R, 0.667, 0.810, "Demar Brant", "Take Komuk's maul to Demar Brant.", 257558),
        }, { optional = true }),
        quest(94982, "Eye of Mugg", 45, DEMAR, DEMAR, {
            step("kill", KROL.map, KROL.x, KROL.y, "Overlord Mugg", "Kill Overlord Mugg inside Krol'dok Stronghold.", 258968),
        }, { after = { 94890 } }),
        quest(94983, "Twilight Mementos", 42, RIFTAN, RIFTAN, {
            step("item", KROL.map, KROL.x, KROL.y, "Krol'dok Stronghold", "Collect 8 Twilight Bangles inside Krol'dok Stronghold."),
        }, { after = { 94890 } }),
        quest(94997, "Lingering Essence", 42, RIFTAN, ASHE, {
            step("talk", R, 0.668, 0.811, "Ashe Amberhall", "Take the cursed mementos to Ashe Amberhall.", 257591),
        }, { after = { 94983 } }),
        quest(94998, "Curios of Curiosity", 42, ASHE, pin(R, 0.662, 0.834, "Melanie Sable", 259287), {
            step("talk", R, 0.662, 0.834, "Melanie Sable", "Bring the satchel to Melanie Sable.", 259287),
        }, { after = { 94997, 94877 } }),
        quest(94980, "Krol'dok Moulding", 41, KROL, pin(R, 0.645, 0.820, "Alphonse Dumas", 259250), {
            step("talk", R, 0.645, 0.820, "Alphonse Dumas", "Take the moulding to Alphonse Dumas in Farholde Keep.", 259250),
        }),
        quest(94981, "Key Ingredients", 41, pin(R, 0.645, 0.820, "Alphonse Dumas", 259250), pin(R, 0.645, 0.820, "Alphonse Dumas", 259250), {
            step("item", R, 0.645, 0.820, "Alphonse Dumas", "Bring 4 Thick Leather and 12 Iron Bars to Alphonse Dumas."),
        }, { after = { 94980 } }),
        quest(94984, "Tome of Twilight", 44, ASHE, ASHE, {
            step("kill", KROL.map, KROL.x, KROL.y, "Nar'gurk", "Kill Nar'gurk inside Krol'dok and recover the tome.", 258964),
        }, { after = { 94907 } }),
        quest(96771, "Vengeance of the Highborne", 45, pin(ALT, 0.178, 0.660, "Ranath Nightstride", 268425), pin(ALT, 0.178, 0.660, "Ranath Nightstride", 268425), {
            step("kill", KROL.map, KROL.x, KROL.y, "Zalfan Moonshadow", "Kill Zalfan Moonshadow inside Krol'dok Stronghold.", 268423),
        }),
    },
})
