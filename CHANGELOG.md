# Changelog

All notable changes to JustLevel are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
JustLevel uses dotted TOC versions (`major.regular.minor`) and ships CurseForge tags as `N-N-N-release`.

## [Unreleased]

## [1.1.66] - 2026-12-19

headline: Undercity to Stonetalon takes the Orgrimmar zeppelin

### Fixed

- A Horde player in Undercity heading to Stonetalon sees Zeppelin to Orgrimmar, then Fly to Sun Rock Retreat. The guide no longer sends that trip south to Grom'gol.
- The Undercity zeppelin is a builtin ride, so the same hop is used when a flight to that tower is the shorter way onto Kalimdor.

## [1.1.65] - 2026-12-19

headline: Guide rides drop after landing and list every remaining hop

### Fixed

- A finished flight no longer stays on the guide after the taxi lands. Arriving in Undercity drops Fly to Undercity.
- A trip that needs more than one ride lists each remaining flight, boat, or zeppelin in order, named by where that ride lands. Undercity to Stonetalon shows Fly to Grom'gol, then Zeppelin to Orgrimmar, then Fly to Sun Rock Retreat.

## [1.1.64] - 2026-12-19

headline: Boat and zeppelin cards use their own color

### Changed

- Boat and zeppelin guide cards paint teal, the same way the fly hop card paints gold on navy. Fly card colors are unchanged.

## [1.1.63] - 2026-12-19

headline: Guides suggest a flight or boat for long trips

### Fixed

- Every guide puts a flight or boat step in front of a far pin when that ride beats the walk. A Horde player in Hillsbrad on the Cozy Sleeping Bag sees Fly to Grom'gol before the Westfall turn-in, and a continent hop names the dock.

## [1.1.62] - 2026-12-19

headline: Rescue quests list the mobs that drop the keys

### Fixed

- The Rescue lists Jailor Eston and Jailor Marlgen on Targets while Dull Iron Key and Burnished Gold Key are still needed. The same collect shows other hidden key drops, including Saving Sharpbeak and Goblin Sponsorship. Keys stay off Target Pane Items.

## [1.1.61] - 2026-12-19

headline: Profession guides use the nearest needed trainer

### Fixed

- Profession guides pick the nearest trainer, book, or quest that can teach the rank the current skill needs. A Stormwind player stays with the city trainer instead of walking to Goldshire, and Expert still stays off later Artisan-only pins.

## [1.1.60] - 2026-12-18

headline: Target Pane Items lists quest tools only

### Fixed

- Target Pane Items lists usable quest tools (Empty Sampling Tube, Digging Claw, Ghost Magnets crate) and omits collect objectives that already appear under Targets (Cliffspring River Sample, Ghost-o-plasm, Silithid Eggs, kodo hides).

## [1.1.59] - 2026-12-18

headline: Profession Artisan trainers no longer steal Expert

### Fixed

- Artisan-only profession trainers (Blacksmithing Brikk, Enchanting Annora, Engineering Buzzek/Kaylaena, Leatherworking Drakk/Hahrana, Tailoring Timothy/Daryl) use `only=300` so Expert (past 150) stays on faction Expert trainers instead of the nearest Artisan pin.

## [1.1.58] - 2026-12-18

headline: Horde Alchemy Expert trainer

### Fixed

- Horde Alchemy Expert (past 150) routes to Doctor Herbert Halsey in the Undercity Apothecarium instead of Artisan trainers that only teach 225–300.

## [1.1.57] - 2026-12-17

headline: Ghost Magnets crate under Target Pane Items

### Fixed

- List Unique quest-use tools (Crate of Ghost Magnets, Digging Claw, Binding choker) under Target Pane Items whenever the Quest Pane use button has a live `step.item`, even when Forever reports bag count 0 and the special-item API is quiet.
- Digging Claw #359 only marked `held` when GetQuestLogSpecialItemInfo returned a texture; Questie spell/source stamps without that API signal still floated the use button while Items stayed empty.

## [1.1.56] - 2026-12-17

headline: Reliable clear of EasyFind Blizzard waypoint

### Fixed

- **Clear Blizzard waypoint after EasyFind** now clears after EasyFind_GPS's TrackStep places the pin (routeStarted fires first), drops a place still waiting for the world map to close, disowns EasyFind's pin before clear so MapSearch does not ClearAll, and re-clears on `USER_WAYPOINT_UPDATED` while JustLevel is leading the route.

## [1.1.55] - 2026-12-17

headline: Interactable gather objects on leveling routes

### Fixed

- Leveling routes place waypoints for interactable gather objects (chests, crates, corpses, campfires) the same way as kill/collect stops — including Forever object drop hashes and held click objectives.
- Highway Robbery Extinguished Campfire pickup and No Honor Among Thieves pouch/cache/rowboat use Forever community coords when Questie has no object spawns.

## [1.1.54] - 2026-12-17

headline: Clear EasyFind Blizzard waypoint option

### Added

- Options → Pathing: **Clear Blizzard waypoint after EasyFind** (off by default). When EasyFind is loaded, clear Blizzard's map pin after EasyFind places it so the objective under that pin stays visible. EasyFind's route and GPS beacon are unchanged. Hidden when EasyFind is not loaded.

## [1.1.53] - 2026-12-17

headline: Clear stuck last objective after quest complete

### Fixed

- Finish and drop the last kill/item card when every objective is done, even if Ready for turn-in lags one tick (Cleansing of the Infected stuck at 19/20).
- Slide cards that were marked done before Ready for turn-in, and finish stuck objective rows after the quest is already turned in.

## [1.1.52] - 2026-12-16

headline: Digging Claw icon under Target Pane Items

### Fixed

- Populate Digging Claw under Target Pane Items when Forever leaves bag count at 0 and only exposes a special-item texture (no parseable link).
- Skip a zero `C_Item.GetItemIconByID` file id so Digging Claw's Items row icon is not a blank square.

## [1.1.51] - 2026-12-16

headline: Patch notes in Addon Gazette

### Added

- Share player-facing patch notes through Addon Gazette API v1.1 (optional; JustLevel still loads without Gazette).
- Show Digging Claw under Target Pane Items when Egg Hunt lists it as a usable special item.

### Fixed

- Silithid Mound Egg Hunt rows no longer leave the Targets pane empty when Digging Claw is the only usable item.

[unreleased]: https://github.com/TyThompson/JustLevel/compare/1-1-66-release...HEAD
[1.1.66]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-66-release
[1.1.65]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-65-release
[1.1.64]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-64-release
[1.1.63]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-63-release
[1.1.62]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-62-release
[1.1.61]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-61-release
[1.1.60]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-60-release
[1.1.59]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-59-release
[1.1.58]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-58-release
[1.1.57]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-57-release
[1.1.56]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-56-release
[1.1.55]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-55-release
[1.1.54]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-54-release
[1.1.53]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-53-release
[1.1.52]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-52-release
[1.1.51]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-51-release
