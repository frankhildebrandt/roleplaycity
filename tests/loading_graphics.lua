local Client = require("engine.client")
local Loading = require("engine.client.loading")
local folder = "build/ankunft"
assert(os.ensureDirectory(folder))
local visible = arg[3] == "visible"
local open = window.open
window.open = function(w, h, title)
    open(w, h, title, not visible)
    if window.backend then assert(not window.visible()) end
end

local steps, frames = {}, 0
local draw = Loading.draw
local start = clock.now()
local previous, longest, phase = start, 0, ""
function Loading:draw(message, elapsed, retry)
    frames = frames+1
    local now = clock.now()
    if frames > 1 and now-previous > longest then
        longest, phase = now-previous, steps[#steps]
    end
    previous = now
    if steps[#steps] ~= message then
        steps[#steps+1] = message
        print(("%7.3f  %3d  %s"):format(now-start, frames, message))
        io.flush()
    end
    draw(self, message, elapsed, retry)
end

local config = {game = "linden", slot = 0, name = "Ladekai", host = "127.0.0.1", port = 21702}
local searcher, count = package.loaders[1], #package.loaders
local client = Client.new(nil, config)
local loading = assert(client.loading)
assert(not pcall(loading.load, loading, "tests.missing_game_for_loading_test"))
assert(package.loaders[1] == searcher and #package.loaders == count, "Loader leaked into gameplay")
window.limit(0)
assert(window.visible() == visible)
local limit = tonumber(arg[3])
local report = ("Longest interval during initialization: %.0f ms (%s)"):format(1000*longest, phase)
print(report)
if limit then assert(1000*longest <= limit, report) end
local function snapshot(name, elapsed, w, h)
    window.resize(w, h)
    window.begin()
    draw(loading, "Küste und Landschaft aufbauen", elapsed)
    assert(window.screenshot(folder .. "/" .. name .. ".png"))
    window.finish()
end

net.connect = function()
    local function idle() end
    return {poll = function() return "" end, disconnect = idle, flush = idle, service = idle}
end
client:connect()
client:render(clock.now())
client.session.deadline = 0
client:poll(0)
assert(client.session.closed and client.session.status == "Server nicht erreichbar")
client:render(clock.now(), folder .. "/timeout.png")
client:connect()
client.session.id = 1
client:render(clock.now())
local me = client.game.spawn(1, config.name)
client.session.players[1] = me
client.actors:update({[1] = me}, 0, client.session.tick)
client:render(clock.now(), folder .. "/city.png")
assert(not client.loading and not client.scene.loading)
local last = frames
client:render(clock.now())
assert(frames == last and #steps >= 8)
if arg[3] == "arrivals" then require("tests.crop_crowd")(client) end
if arg[3] == "memory" then require("tests.crop_memory")(client) end
client:close()
if visible then return end

snapshot("start", 0, 1280, 800)
snapshot("licht", 1.4, 1280, 800)
snapshot("compact", 3.9, 560, 420)
snapshot("wide", 5.2, 1920, 800)
print(("PASS loading: %d phases, %d frames, timeout, retry and first scene"):format(#steps, frames))
