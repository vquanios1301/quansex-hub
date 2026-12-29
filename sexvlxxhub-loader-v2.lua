-- Compatibility loader for Blox Fruits (GameId 994732206)
local sourceUrl = "https://raw.githubusercontent.com/vquanios1301/quansex-hub/main/sexvlxxhub.lua"

local ok, source = pcall(function()
    return game:HttpGet(sourceUrl)
end)
if not ok or type(source) ~= "string" then
    warn("[SexVLXXHub] Download failed: " .. tostring(source))
    return
end

-- Fix the original Sea-detection condition, which compares two consecutive
-- os.clock() calls and therefore skips the intended detection branch.
local patched, count = source:gsub(
    "if now4 %- now3 < 35 then",
    "if false then",
    1
)
if count ~= 1 then
    warn("[SexVLXXHub] Sea-detection patch point not found; stopping safely.")
    return
end

-- Keep the original Data/UI bootstrap untouched. Add a safe PlaceId fallback
-- if the asynchronous Sea detector did not assign match.
local marker = 'local names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
local replacement = 'match = match or list[game.PlaceId]\n\t\tlocal names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
patched, count = patched:gsub(marker, replacement, 1)
if count ~= 1 then
    warn("[SexVLXXHub] Sea fallback insertion point not found; stopping safely.")
    return
end

local fn, compileError = loadstring(patched)
if not fn then
    warn("[SexVLXXHub] Compile error: " .. tostring(compileError))
    return
end

print("[SexVLXXHub] Starting; GameId=" .. tostring(game.GameId)
    .. " PlaceId=" .. tostring(game.PlaceId))
return fn()
