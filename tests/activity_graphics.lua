-- check3d activity. Pictures of the debug display while a walk and ten arrivals load and after everything has settled.
local Client = require("engine.client")
local folder = "build/activity"
assert(os.ensureDirectory(folder))
local open = window.open
window.open = function(w, h, title) open(w, h, title, true) end
net.connect = function()
    local function idle() end
    return {poll = function() return "" end, disconnect = idle, flush = idle, service = idle}
end
local client = Client.new(nil, {game = "linden", slot = 0, name = "Lotse", host = "127.0.0.1", port = 21703})
window.limit(60)
assert(client.scene.renderer.missing == nil, "An older client must be able to skip unknown counters")
client:connect()
client.session.id = 1
local me = client.game.spawn(1, "Lotse")
client.session.players[1] = me
client.session.inbox.admin = {debug = true, mode = "off", version = "Test"}

-- Save the ordinary frame. Asking the client for a capture would finish all streaming first.
local picture
local present = client.hud.present
function client.hud:present(...)
    present(self, ...)
    if picture then assert(window.screenshot(folder .. "/" .. picture .. ".png")) end
    picture = nil
end

local function frame(name)
    picture = name
    client.session.tick = client.session.tick + 1
    client:poll(1 / 60)
    client:render(clock.now())
end

local function values()
    local result = {}
    for _, row in ipairs(client.hud.activity.list) do result[row[1]] = row[2] end
    return result
end

local function settle()
    local stop = clock.now() + 30
    repeat frame() until values().Hintergrund == "ruht" and values().Laden == "ruht" or clock.now() > stop
    assert(values().Hintergrund == "ruht", values().Hintergrund)
end

local function report(title)
    print(title)
    for _, row in ipairs(client.hud.activity.list) do print(("  %-12s %s"):format(row[1], row[2])) end
end

settle()
frame("ruhe")
report("idle")
local Look = require("games.linden.character.look")
for id = 2, 11 do
    local other = client.game.spawn(id, "Test" .. id)
    local look = Look.neutral()
    look.body, look.top, look.outfit, look.trousers, look.bottom = id % 2 + 1, 268 + id, 8, 8, 60
    other.state.look = Look.encode(look)
    other.x, other.z = me.x + id, me.z + 100
    client.session.players[id] = other
end
me.z = me.z + 100
-- Without the pause between two readings, the picture shows the numbers of its own frame.
for i = 1, 6 do
    client.hud.activity.list = nil
    frame(i == 6 and "laden" or nil)
end
report("loading")
assert(values().Hintergrund ~= "ruht")
settle()
frame("danach")
report("settled")
local started = clock.now()
for _ = 1, 200 do
    client.hud.activity.list = nil
    client.hud.activity:rows(client.style.view(client), clock.now())
end
print(("PASS activity | %.3f ms per reading"):format((clock.now() - started) * 5))
client:close()
