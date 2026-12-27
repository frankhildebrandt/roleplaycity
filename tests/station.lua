local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Rain = require("games.linden.scenery.rain")
local nearby = require("games.linden.social.nearby")
local Storeys = require("tests.polizei_levels")
local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local Camera = require("engine.client.camera")
local viewpoint = require("games.linden.client").viewpoint
local world = require("engine.world").new(Game.layout)
local site = world.objects.polizeiSites[1]
local a, b = Game.spawn(1, "Frank"), Game.spawn(2, "Mira")
local players = {a, b}

assert(site.x == Atlas.targets.stadt.origin.x and site.z == Atlas.targets.stadt.origin.z)
assert(Levels.view(Levels.view(world, 1), 0) == world)
for id = 1, Game.capacity do
    local guest = Game.spawn(id, "Gast")
    assert(Game.action(world, guest, {guest}, "travel:stadt"))
    assert(Lanes.nearest(guest.x, guest.z) > Game.radius)
end
for x = -8, 8, 0.5 do
    assert(not world:blocked(site.x + x, site.z - 19, Game.radius), "Blocked rear passage")
end

-- Visitors see the clock, then the entrance. A manual tilt cancels the automatic framing.
local function arrival(manual)
    local camera, player = Camera.new(), Game.spawn(1, "Nora")
    local avatar = {motion = player}
    viewpoint(camera, player, avatar)
    assert(Game.action(world, player, {player}, "travel:stadt"))
    viewpoint(camera, player, avatar)
    assert(camera.pitch < -0.2)
    if manual then camera:look(0, 0.4, 0) end
    local pitch = camera.pitch
    player.z = player.z - 5
    viewpoint(camera, player, avatar)
    if manual then assert(camera.pitch == pitch) else assert(camera.pitch > pitch and camera.pitch < 0) end
    player.z = site.z + 0.5
    viewpoint(camera, player, avatar)
    assert(not camera.approach and camera.pitch == (manual and pitch or 0.095))
end
arrival(false)
arrival(true)

for i, player in ipairs(players) do
    assert(Game.action(world, player, players, "travel:stadt"))
    Storeys.stairs(world, site, i == 2, player)
end
Storeys.rooms(world, site)

-- Check the seats and the canopy in the main island's actual grid cells.
local function protectedSeats(level)
    local layer, count = Levels.view(world, level), 0
    layer.grid:visit(site.x-9, site.z-19, site.x+10, site.z, function(cell)
        for _, seat in ipairs(cell.seats) do
            if math.abs(seat.x-site.x) < 8.6 and seat.z < site.z and seat.z > site.z-19 then
                assert(Rain.surface(world, seat.x, seat.z) > layer:height(seat.x, seat.z) + 2.4)
                count = count + 1
            end
        end
    end)
    return count
end
assert(protectedSeats(0) == 15 and protectedSeats(1) == 10 and protectedSeats(2) == 17)

-- An upstairs player must never intercept a wave, contact offer or conversation downstairs.
a.x, a.z, a.yaw, a.state.floor = site.x, site.z - 0.9, 0, 1
b.x, b.z, b.state.floor = a.x + 0.45, a.z, 2
assert(not nearby(world, a, b))
assert(Game.voice.gain(world, a, b) == 0 and Game.voice.gain(world, b, a) == 0)
assert(Game.action(world, a, players, "wave") and a.yaw == 0)
assert(Game.location(world, b) == "Stadtwache · 2. OG")
a.state.floor = 2
assert(nearby(world, a, b) and Game.voice.gain(world, a, b) > 0)
assert(Game.action(world, a, players, "wave") and a.yaw < -1)
assert(Game.action(world, a, players, "travel:kai") and a.state.floor == 0)
