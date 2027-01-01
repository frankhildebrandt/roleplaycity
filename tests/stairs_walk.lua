local Figure = require("tests.animation_figure")
local World = require("engine.world")
local Camera = require("engine.client.camera")
local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Site = require("games.linden.klint.breakers.crown.site")

-- Twelve steps of a house between two level floors. Behind the last one begins the next flight, as on a new storey.
local rise, tread, count = 0.152, 0.3, 12
local top = count * tread
local function stairs(z) return rise * math.max(0, math.min(count, math.ceil(-z / tread))) end
local function landing(z) return z > -top and 2 * count * rise or count * rise end

-- The hips rise evenly instead of hopping from step to step, and no foot reaches above them.
local function walk(body, from, yaw, speed)
    local f
    f = Figure.new(body, {walk = 1}, {height = function(_, _, z)
        return (f.player.z < -top and landing or stairs)(z)
    end})
    f.player.z, f.player.yaw, f.player.speed = from, yaw, speed
    f:run(1)
    local _, last = f:at("pelvis")
    local highest = 0
    for _ = 1, 60 * 7.2 / speed do
        f:step(1 / 60)
        local _, y = f:at("pelvis")
        highest, last = math.max(highest, math.abs(y - last)), y
        for _, side in ipairs({"l", "r"}) do
            local _, foot = f:at("foot_" .. side)
            assert(y - foot > 0.35, "A foot reaches for the next flight")
        end
    end
    assert(highest < 0.055, ("The body hops by %.3f m"):format(highest))
end
for body = 1, 2 do
    walk(body, 1.8, 0, 1.55)
    walk(body, -top - 1.8, math.pi, 1.55)
end

-- In the villa both flights of the next storey hang above the stair. The view stays below them and outside the head.
local world, clockwork, now = World.new(Game.layout), clock.now, 0
clock.now = function() return now end
local function climb(u, from, to, yaw)
    local camera, floor = Camera.new(), 0
    camera.yaw = yaw - Site.yaw
    for i = 0, 200 do
        local x, z = Site.point(u, from + (to - from) * i / 200)
        local player = {x = x, z = z, state = {floor = floor}}
        local px, pz = Site.point(u, from + (to - from) * (i - 1) / 200)
        Levels.advance(world, player, pz, px)
        floor, now = player.state.floor, now + 1 / 60
        camera:place(Levels.view(world, floor), player)
        assert(not camera.inside, ("The view slips into the head at %.2f"):format(from + (to - from) * i / 200))
        local above = Levels.surface(floor + 1, camera.eye.x, camera.eye.z)
        assert(not above or camera.eye.y < above - 0.2, "The view pierces the next flight")
    end
    return floor
end
assert(climb(Site.centre + 0.72, 0.4, -4.9, 0) == 0)
assert(climb(Site.centre - 0.72, -4.6, 0.4, math.pi) == 1)
clock.now = clockwork
