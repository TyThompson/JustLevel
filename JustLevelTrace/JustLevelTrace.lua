-- Companion addon that owns JustLevelTraceDB so WoW writes a separate
-- WTF/.../SavedVariables/JustLevelTrace.lua file. A second ## SavedVariables
-- name on JustLevel.toc still lands inside JustLevel.lua — one file per addon.
-- Safe to delete JustLevelTrace.lua anytime; JustLevelDB is untouched.
JustLevelTraceDB = JustLevelTraceDB or {}
