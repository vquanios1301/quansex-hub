-- Compatibility loader for Blox Fruits (GameId 994732206)
local sourceUrl = "https://raw.githubusercontent.com/vquanios1301/quansex-hub/main/sexvlxxhub.lua"

local ok, source = pcall(function()
    return game:HttpGet(sourceUrl)
end)
if not ok or type(source) ~= "string" then
    warn("[SexVLXXHub] Download failed: " .. tostring(source))
    return
end

-- Repair the original Sea-detection condition.
local patched, count = source:gsub(
    "if now4 %- now3 < 35 then",
    "if false then",
    1
)
if count ~= 1 then
    warn("[SexVLXXHub] Sea-detection patch point not found.")
    return
end

-- Fall back to the known PlaceId -> Sea mapping.
local seaMarker = 'local names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
local seaReplacement = 'match = match or list[game.PlaceId]\n\t\tlocal names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
patched, count = patched:gsub(seaMarker, seaReplacement, 1)
if count ~= 1 then
    warn("[SexVLXXHub] Sea fallback insertion point not found.")
    return
end

-- Find the CDK helper declaration using plain-text searches (no Lua pattern
-- assumptions about tabs/newlines). Insert the table initialization directly
-- before the declaration that precedes the distinctive CDK vector.
local cdkVector = "local vector3 = Vector3.new(-12392, 606, -6550)"
local vectorAt = string.find(patched, cdkVector, 1, true)
local declaration = "local sea3_2 = module15.sea3"
if not vectorAt then
    warn("[SexVLXXHub] CDK vector marker not found.")
    return
end
local searchAt, blockStart = 1, nil
while true do
    local found = string.find(patched, declaration, searchAt, true)
    if not found or found >= vectorAt then
        break
    end
    blockStart = found
    searchAt = found + #declaration
end
if not blockStart then
    warn("[SexVLXXHub] CDK declaration before vector not found.")
    return
end
patched = string.sub(patched, 1, blockStart - 1)
    .. "module15.sea3 = module15.sea3 or {}\r\n"
    .. string.sub(patched, blockStart)

-- Avoid nil arithmetic in the Spinner cleanup path.
patched, count = patched:gsub(
    "local flag3 = now3 %- desk%.rolled < 12",
    "local flag3 = desk.rolled ~= nil and now3 - desk.rolled < 12",
    1
)
if count ~= 1 then
    warn("[SexVLXXHub] Spinner nil-arithmetic patch point not found.")
    return
end

local fn, compileError = loadstring(patched)
if not fn then
    warn("[SexVLXXHub] Compile error: " .. tostring(compileError))
    return
end

print("[SexVLXXHub] Loader v5; GameId=" .. tostring(game.GameId)
    .. " PlaceId=" .. tostring(game.PlaceId))
return fn()
