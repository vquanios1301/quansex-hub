-- Compatibility loader for Blox Fruits (GameId 994732206)
local sourceUrl = "https://raw.githubusercontent.com/vquanios1301/quansex-hub/main/sexvlxxhub.lua"

local ok, source = pcall(function()
    return game:HttpGet(sourceUrl)
end)
if not ok or type(source) ~= "string" then
    warn("[SexVLXXHub] Download failed: " .. tostring(source))
    return
end

-- Fix the original startup check: two consecutive os.clock() calls are
-- compared, so the condition is effectively always true and Sea detection is skipped.
local patched, count = source:gsub(
    "if now4 %- now3 < 35 then",
    "if false then",
    1
)
if count ~= 1 then
    warn("[SexVLXXHub] Sea-detection patch point not found; stopping safely.")
    return
end

-- For the Blox Fruits universe, use the known PlaceId mapping when the
-- asynchronous Sea detector does not return a value.
local marker = 'local names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
local replacement = 'if game.GameId == 994732206 then match = match or list[game.PlaceId] end\n\t\tmatch = match or list[game.PlaceId]\n\t\tlocal names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
patched, count = patched:gsub(marker, replacement, 1)
if count ~= 1 then
    warn("[SexVLXXHub] Sea fallback insertion point not found; stopping safely.")
    return
end

-- Diagnose the Data gate that decides whether the UI bootstrap runs.
local oldDataGate = 'elseif localPlayer:WaitForChild("Data", 90) then'
local newDataGate = [[elseif (function()
            local data = localPlayer:WaitForChild("Data", 90)
            if not data then
                warn("[SexVLXXHub] Player.Data was not found after 90 seconds; UI bootstrap was skipped.")
            else
                print("[SexVLXXHub] Player.Data found; entering UI bootstrap.")
            end
            return data
        end)() then]]
patched, count = patched:gsub(oldDataGate, newDataGate, 1)
if count ~= 1 then
    warn("[SexVLXXHub] Player.Data diagnostic patch point not found; stopping safely.")
    return
end

local fn, compileError = loadstring(patched)
if not fn then
    warn("[SexVLXXHub] Compile error: " .. tostring(compileError))
    return
end

print("[SexVLXXHub] GameId=" .. tostring(game.GameId) .. " PlaceId=" .. tostring(game.PlaceId))
return fn()
