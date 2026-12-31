-- check3d join [graphics level 1 to 4] [port]
-- Join a local server with a hidden window. The client must not leave the socket alone for so long that the server
-- drops it. Start with an empty shader cache to see what a player sees after an update.
local port = tonumber(arg[4] or 27311)
-- The server gives up after 8 to 12 silent seconds, see native/transport.cpp.
local seconds, patience = 12, 4

local function serve()
    local server = require("engine.server").new(require("games.linden"), {host = "127.0.0.1", port = port})
    local stop = clock.now() + 300
    server:serve(function() return clock.now() < stop end)
end

if arg[3] == "server" then return serve() end

local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")
local Client = require("engine.client")
local read, open = Options.read, window.open

-- The unknown name has no saved settings, so its first read chooses the profile under test.
function Options.read(code)
    local values = read(code)
    if not code then Presets.apply(values, tonumber(arg[3] or 4)) end
    return values
end

function window.open(w, h, title) open(w, h, title, true) end

local started = clock.now()
local server = process.start({"check3d", "join", "server", tostring(port)})
local client = Client.new(nil, {game = "linden", slot = 0, name = "Kaltstart", host = "127.0.0.1", port = port})
local prepared = clock.now() - started
client:connect()

local previous, longest, frames, arrived = clock.now(), 0, 0, nil
repeat
    assert(not server:status(), "The server ended early")
    local now = clock.now()
    longest = math.max(longest, now - previous)
    client:poll(math.min(now - previous, 0.1))
    previous = now
    assert(not client.session.closed, ("%s after a pause of %.1f s"):format(client.session.status, longest))
    client:control(0)
    client:render(now)
    if not client.loading then
        arrived, frames = arrived or now, frames + 1
    end
until arrived and clock.now() - arrived > seconds
client:close()
assert(longest < patience, ("The client left the server alone for %.1f s"):format(longest))
print(("PASS join: prepared in %.1f s, longest pause %.1f s, %d frames"):format(prepared, longest, frames))
