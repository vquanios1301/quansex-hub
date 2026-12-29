-- Compatibility loader for Blox Fruits (GameId 994732206)
local sourceUrl = "https://raw.githubusercontent.com/vquanios1301/quansex-hub/main/sexvlxxhub.lua"

local ok, source = pcall(function()
    return game:HttpGet(sourceUrl)
end)
if not ok or type(source) ~= "string" then
    warn("[SexVLXXHub] Download failed: " .. tostring(source))
    return
end

-- Fix the broken startup Sea-detection time comparison.
local patched, count = source:gsub(
    "if now4 %- now3 < 35 then",
    "if false then",
    1
)
if count ~= 1 then
    warn("[SexVLXXHub] Sea-detection patch point not found; stopping safely.")
    return
end

-- Fallback to the known PlaceId -> Sea map when async detection is empty.
local marker = 'local names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
local replacement = 'match = match or list[game.PlaceId]\n\t\tlocal names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
patched, count = patched:gsub(marker, replacement, 1)
if count ~= 1 then
    warn("[SexVLXXHub] Sea fallback insertion point not found; stopping safely.")
    return
end

-- The CDK helper block is parsed during startup even outside Sea 3.
-- Ensure its table exists before assigning cdkStep; Sea 3-specific methods
-- are still only available when the original Sea 3 initializer runs.
local cdkPattern = "local sea3_2 = module15%.sea3(\r\n%s*local vector3 = Vector3%.new%(-12392, 606, %-6550%)"
local cdkReplacement = "module15.sea3 = module15.sea3 or {}\r\n\t\t\t\t\t\t\t\t\t\tlocal sea3_2 = module15.sea3%1"
patched, count = patched:gsub(cdkPattern, cdkReplacement, 1)
if count ~= 1 then
    warn("[SexVLXXHub] CDK nil-table patch point not found; stopping safely.")
    return
end

-- Spinner cleanup can run before desk.rolled has been initialized.
patched, count = patched:gsub(
    "local flag3 = now3 %- desk%.rolled < 12",
    "local flag3 = desk.rolled ~= nil and now3 - desk.rolled < 12",
    1
)
if count ~= 1 then
    warn("[SexVLXXHub] Spinner nil-arithmetic patch point not found; stopping safely.")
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
