-- Diagnostic compatibility loader for sexvlxxhub.lua
local sourceUrl = "https://raw.githubusercontent.com/vquanios1301/quansex-hub/main/sexvlxxhub.lua"

local ok, source = pcall(function()
    return game:HttpGet(sourceUrl)
end)

if not ok or type(source) ~= "string" then
    warn("[SexVLXXHub] Download failed: " .. tostring(source))
    return
end

-- The original time check compares two back-to-back os.clock() calls.
local patched, count = source:gsub(
    "if now4 %- now3 < 35 then",
    "if false then",
    1
)
if count ~= 1 then
    warn("[SexVLXXHub] Could not locate the Sea-detection condition; stopping safely.")
    return
end

-- Always fall back to the known PlaceId-to-Sea table if the async/dungeon
-- detection path did not assign a Sea number.
local marker = 'local names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
local replacement = 'match = match or list[game.PlaceId]\n\t\tlocal names = { "First Sea", "Second Sea", "Third Sea", "Dungeon" }'
patched, count = patched:gsub(marker, replacement, 1)
if count ~= 1 then
    warn("[SexVLXXHub] Could not locate the Sea fallback insertion point; stopping safely.")
    return
end

-- Report whether the player Data folder is available; this gate controls
-- whether the original script continues into its UI/bootstrap section.
local oldDataGate = 'elseif localPlayer:WaitForChild("Data", 90) then'
local newDataGate = [[elseif (function()
            local data = localPlayer:WaitForChild("Data", 90)
            if not data then
                warn("[SexVLXXHub] Player.Data was not found after 90 seconds; UI bootstrap was skipped.")
            end
            return data
        end)() then]]
patched, count = patched:gsub(oldDataGate, newDataGate, 1)
if count ~= 1 then
    warn("[SexVLXXHub] Could not instrument the Player.Data wait; stopping safely.")
    return
end

local fn, compileError = loadstring(patched)
if not fn then
    warn("[SexVLXXHub] Compile error: " .. tostring(compileError))
    return
end

print("[SexVLXXHub] Starting patched script; PlaceId=" .. tostring(game.PlaceId))
return fn()
