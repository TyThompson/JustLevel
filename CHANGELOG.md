# Changelog

All notable changes to JustLevel are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
JustLevel uses dotted TOC versions (`major.regular.minor`) and ships CurseForge tags as `N-N-N-release`.

## [Unreleased]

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

[unreleased]: https://github.com/TyThompson/JustLevel/compare/1-1-52-release...HEAD
[1.1.52]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-52-release
[1.1.51]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-51-release
