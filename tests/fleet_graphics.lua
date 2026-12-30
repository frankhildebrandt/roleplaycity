local Game = require("games.linden")
local Style = require("games.linden.client")
local Scene = require("engine.client.scene")
local Chassis = require("games.linden.vehicles.chassis")
local Seating = require("games.linden.vehicles.seating")
local Tuning = require("games.linden.vehicles.tuning")
local world = require("engine.world").new(Game.layout)
local fleet = require("games.linden.vehicles").new(world)
world.vehicles = fleet
local p = Game.spawn(1, "Gast")
local actors = {p}
p.state.look = require("games.linden.editor.templates").codes[5]
window.open(1280, 800, "Lindenholm · Probefahrt", true)
window.limit(0)
assert(not window.visible())
local style = setmetatable({}, {__index = Style})
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local time = 0

local function shot(name, x, h, z, tx, y, tz, fov)
    time = time + 1
    local camera = {
        eye = {x=x, y=h, z=z}, target = {x=tx, y=y, z=tz},
        yaw = math.atan2(tx-x,z-tz),
    }
    style.fov = fov
    scene:update(p, actors, time, true)
    local motion = scene.avatars[1].motion
    if p.state.car then
        local car = fleet.list[p.state.car]
        assert(motion.vehicle == car and motion.seated >= 0.99)
        if car.spec.cycle then assert(motion.eyeX and motion.eyeY and motion.eyeZ) end
    end
    scene:render(p, actors, camera, time)
    assert(window.screenshot("build/fleet-"..name..".png"))
    window.finish()
end

world.environment = Game.environment.preview(14)
p.x, p.z = 251, 6
local y = world:height(p.x,p.z)
shot("autohaus", 253,y+12,14, 253,y+0.9,1, 87)
shot("west", 238,y+4,13, 238,y+1,1, 66)
shot("east", 265,y+4,13, 265,y+1,1, 66)
for i = 11, 24 do
    local car = fleet.list[i]
    local spec = car.spec
    local entry = Seating.door(car,1)
    p.x, p.z = Chassis.point(car,entry.side*(spec.halfWidth+0.47),entry.z)
    assert(fleet:use(p,actors) and p.state.car == i)
    car.fit.paint, car.fit.accent = 63+i, 33+i
    if not spec.cycle then
        car.fit.rim, car.fit.service, car.fit.wrap = i-7, 1 + i%3, i-10
    end
    Tuning.apply(car,Tuning.encode(car.fit))
    if spec.roof then car.roof = 0.5 end
    for _ = 1, 220 do
        fleet:step(p, {x=0,z=-1}, 1/60)
        if car.z >= 9 then break end
    end
    assert(car.z >= 9 and car.speed > 0, spec.name .. " at " .. car.z)
    local size = math.max(spec.extent, 1.36)
    local x, z = Chassis.point(car, size*(i == 11 and 1.82 or -1.82),-size*1.76)
    local top = math.max(spec.height*0.52,spec.cycle and 1 or 0)
    shot("drive-"..car.kind, x,car.y+top+0.65,z, car.x,car.y+top,car.z, 42)
    assert(fleet:leave(p))
    local bay = require("games.linden.vehicles.parking")[i]
    car.x, car.z, car.y = bay.x, bay.z, world:height(bay.x,bay.z)
end
world.environment = Game.environment.preview(23, 0, {0.4,0,0.1,0.6})
p.x, p.z = 251, 6
shot("lights", 263,y+6,21, 256,y+1,3, 54)
print("PASS fleet | autohaus, 14 departures, motion, rider cameras, markings and night")
