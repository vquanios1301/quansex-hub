-- Compatibility loader for sexvlxxhub.lua
local sourceUrl = "https://raw.githubusercontent.com/vquanios1301/quansex-hub/main/sexvlxxhub.lua"

local ok, source = pcall(function()
    return game:HttpGet(sourceUrl)
end)

if not ok or type(source) ~= "string" then
    warn("[SexVLXXHub] Could not download main script: " .. tostring(source))
    return
end

-- The original condition compares two os.clock() calls made back-to-back,
-- so it is effectively always true and skips Sea detection.
local old = "if now4 - now3 < 35 then"
local new = "if false then"

local patched, count = source:gsub(old, new, 1)
if count == 0 then
    warn("[SexVLXXHub] Expected Sea-detection condition was not found; refusing to run unpatched source.")
    return
end

local fn, compileError = loadstring(patched)
if not fn then
    warn("[SexVLXXHub] Compile error: " .. tostring(compileError))
    return
end

return fn()
