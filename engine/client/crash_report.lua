local Protocol = require("engine.protocol")
-- A script error that ends the client leaves a short report beside the settings, as profile-crash-1.txt to -3.txt.
local CrashReport = {}
local slots = 3
local digits = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function decode(text)
    local bits = text:gsub(".", function(letter)
        local value, out = digits:find(letter, 1, true) - 1, {}
        for i = 5, 0, -1 do out[#out + 1] = math.floor(value / 2^i) % 2 end
        return table.concat(out)
    end)
    return (bits:gsub("%d%d%d?%d?%d?%d?%d?%d?", function(byte) return #byte == 8 and string.char(tonumber(byte, 2)) or "" end))
end

-- The launcher leaves its signed manifest beside the game. The commit stands right at its beginning.
function CrashReport.revision(path)
    local file = io.open(path or ".rpc-manifest", "rb")
    if not file then return "local" end
    local payload = (file:read(300) or ""):match('^{"payload":"([%w+/]+)')
    file:close()
    return payload and decode(payload):match('"revision":"(%x+)"') or "unknown"
end

-- Everybody the client knows by name, longest first, so no rest of a full name stays behind.
local function names(run)
    local session, list = run.client and run.client.session or {}, {run.config.name, run.config.host}
    if session.profile then list[#list + 1] = session.profile.characterName end
    for _, player in pairs(session.players or {}) do
        list[#list + 1] = player.name
        list[#list + 1] = player.characterName
    end
    table.sort(list, function(a, b) return #a > #b end)
    return list
end

-- An error message can quote anything. Take out quoted text, home folders, addresses, long keys and names.
function CrashReport.scrub(message, known)
    message = message:gsub('"[^"]*"', '"…"'):gsub("([/\\][Uu]sers[/\\])[^/\\]+", "%1…"):gsub("(/home/)[^/\\]+", "%1…")
        :gsub("%d+%.%d+%.%d+%.%d+", "…")
        :gsub("[%w_-]+", function(word) return #word >= 24 and word:find("%d") and "…" or nil end)
    for _, name in ipairs(known) do
        if name ~= "" then message = message:gsub(name:gsub("%p", "%%%0"), "…") end
    end
    return message
end

local function place(client)
    local session = client and client.session
    local me = session and session.players[session.id]
    if not me then return "outside the world" end
    local name = client.game.location and client.game.location(client.world, me) or "unnamed"
    return ("%s (%.1f / %.1f, floor %d)"):format(name, me.x, me.z, me.state and me.state.floor or 0)
end

-- Reuse the slot with the oldest report. The time leads every report and sorts as text.
local function slot()
    local oldest, key
    for i = 1, slots do
        local time = (storage.read("crash-" .. i) or ""):match("^[^\n]*")
        if not oldest or time < oldest then oldest, key = time, "crash-" .. i end
    end
    return key
end

local function write(run, message, trace)
    local located, where = pcall(place, run.client)
    local text = ("%s\nVersion: %s, protocol %d, %s %s\nPlace: %s\n\n%s\n%s\n"):format(os.date("!%Y-%m-%d %H:%M:%S UTC"),
        CrashReport.revision(), Protocol.version, jit.os, jit.arch, located and where or "unknown",
        CrashReport.scrub(message, names(run)):sub(1, 1000), trace:gsub('%[string "[^\n]-"%]', "[string]"))
    storage.write(slot(), text:sub(1, 4096))
end

-- Run the client. An error is passed on with its own traceback, so the launcher sees it as before.
function CrashReport.watch(run, play)
    local ok, err = xpcall(function() play(run) end, function(err)
        local message, trace = tostring(err), debug.traceback("", 2):sub(2)
        if not run.config.hidden then pcall(write, run, message, trace) end
        return message .. "\n" .. trace
    end)
    if not ok then error(err, 0) end
end

return CrashReport
