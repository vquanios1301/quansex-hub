-- Compatibility loader for Blox Fruits (GameId 994732206)
local sourceUrl = "https://raw.githubusercontent.com/vquanios1301/quansex-hub/main/sexvlxxhub.lua"

local ok, source = pcall(function()
    return game:HttpGet(sourceUrl)
end)
if not ok or type(source) ~= "string" then
    warn("[SexVLXXHub] Download failed: " .. tostring(source))
    return
end

-- Fix Sea detection: the original compares two consecutive clock reads.
local patched, count = source:gsub(
    "if now4 %- now3 < 35 then",
    "if false then",
    1
)
if count ~= 1 then
    warn("[SexVLXXHub] Sea-detection patch point not found; stopping safely.")
    return
end

-- Fall back to the known PlaceId -> Sea mapping.
local marker = 'local names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
local replacement = 'match = match or list[game.PlaceId]\n\t\tlocal names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
patched, count = patched:gsub(marker, replacement, 1)
if count ~= 1 then
    warn("[SexVLXXHub] Sea fallback insertion point not found; stopping safely.")
    return
end

-- Locate the exact CDK helper block by its distinctive vector, then ensure
-- module15.sea3 exists before the local alias is created.
local cdkVector = "local vector3 = Vector3.new(-12392, 606, -6550)"
local vectorAt = patched:find(cdkVector, 1, true)
if not vectorAt then
    warn("[SexVLXXHub] CDK vector marker not found; stopping safely.")
    return
end
local blockStart = patched:sub(1, vectorAt):match(".*()local sea3_2 = module15%.sea3")
if not blockStart then
    warn("[SexVLXXHub] CDK sea3 declaration not found; stopping safely.")
    return
end
local declaration = "local sea3_2 = module15.sea3"
if patched:sub(blockStart, blockStart + #declaration - 1) ~= declaration then
    warn("[SexVLXXHub] CDK declaration mismatch; stopping safely.")
    return
end
local indentStart = patched:sub(1, blockStart - 1):match(".*()\n")
local indent = ""
if indentStart then
    indent = patched:sub(indentStart + 1, blockStart - 1):match("^[\t ]*") or ""
end
local initLine = "module15.sea3 = module15.sea3 or {}\r\n" .. indent
patched = patched:sub(1, blockStart - 1) .. initLine .. patched:sub(blockStart)

-- Guard the spinner's subtraction when its timestamp has not been initialized.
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
