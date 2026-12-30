local Game = require("games.linden")
local Style = require("games.linden.client")
local Scene = require("engine.client.scene")
local Chassis = require("games.linden.vehicles.chassis")
local Riders = require("games.linden.vehicles.riders")
local Seating = require("games.linden.vehicles.seating")
local codes = require("games.linden.editor.templates").codes
local world = require("engine.world").new(Game.layout)
local fleet = require("games.linden.vehicles").new(world)
world.vehicles = fleet
window.open(1280, 800, "Lindenholm · Mitfahrer", true)
window.limit(0)
assert(not window.visible())
local style = setmetatable({}, {__index = Style})
local scene = Scene.new(world, style, require("engine.client.fonts").new())
world.environment = Game.environment.preview(13)
local time = 0

-- Look from one point in the frame of the car to another.
local function shot(name, car, actors, from, to, fov)
    local x, z = Chassis.point(car, from[1], from[3])
    local u, v = Chassis.point(car, to[1], to[3])
    local camera = {eye = {x = x, y = car.y + from[2], z = z}, target = {x = u, y = car.y + to[2], z = v},
                    yaw = math.atan2(u - x, z - v)}
    style.fov = fov
    for _ = 1, 3 do
        time = time + 0.4
        scene:update(actors[#actors], actors, time, true)
        scene:render(actors[#actors], actors, camera, time)
        window.finish()
    end
    scene:render(actors[#actors], actors, camera, time)
    assert(window.screenshot("build/passengers-" .. name .. ".png"))
    window.finish()
end

local function present(kind)
    local car = fleet:add(60, kind, {x = 247, z = 16}, math.rad(-120))
    local spec, actors = car.spec, {}
    for seat, place in ipairs(Seating.of(spec)) do
        local p = Game.spawn(seat, "Gast " .. seat)
        p.state.look = codes[(seat * 3) % 12 + 2]
        p.x, p.z, p.yaw = Chassis.point(car, place.x, place.z)
        p.yaw = car.yaw
        Riders.board(car, p, seat)
        p.x, p.z = Chassis.point(car, place.x, place.z)
        actors[seat] = p
    end
    local size = spec.extent
    shot(kind .. "-aussen", car, actors, {size * 1.9, 1.75, -size * 1.2}, {0, 0.95, 0.1}, 38)
    shot(kind .. "-tuer", car, actors, {spec.halfWidth + 1.1, spec.seatY + 1.45, 0.35}, {-0.2, spec.seatY + 0.7, 0.35}, 62)
    if kind == 9 then
        shot("9-saal", car, actors, {0.1, 2.1, -2.2}, {0, 1.1, 2}, 75)
        shot("9-reihe", car, actors, {0.6, 1.7, -0.9}, {-0.7, 0.9, 0.4}, 75)
    else
        shot(kind .. "-kabine", car, actors, {0, spec.seatY + 1.32, spec.seatZ - 0.75}, {0, spec.seatY + 0.75, spec.seatZ + 0.6}, 85)
        shot(kind .. "-fond", car, actors, {0.02, spec.seatY + 1.3, spec.seatZ + 0.05}, {-0.32, spec.seatY + 0.35, spec.seatZ + 0.65}, 85)
    end
    fleet:clear(car)
    fleet.list[60] = nil
end

for kind in (arg[3] or "1,5,9,10"):gmatch("%d+") do present(tonumber(kind)) end
print("PASS passengers graphics")
