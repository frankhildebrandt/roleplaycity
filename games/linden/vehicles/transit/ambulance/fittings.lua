-- What moves on an ambulance: both rear doors, the stretcher in its rail and the blue lights.
local Chassis = require("games.linden.vehicles.chassis")
local Litter = require("games.linden.aid.litter.mesh")
local Livery = require("games.linden.vehicles.transit.ambulance.livery")
local Parts = require("games.linden.vehicles.articulation")
local Body = require("games.linden.vehicles.transit.bodywork")
local Ward = require("games.linden.vehicles.transit.ambulance.ward")
local iron, frosted, metal, lining = 0x243138, 0xc9dcdd, 0xbac6c6, 0xe4e7e1
local wide, blue = math.rad(104), {0x011d5cff, 0x0190e0ff}

-- One leaf around its own hinge. It reaches from there to the middle of the car.
local function leaf(g, spec, s, level, paint, accent)
    local gate = spec.gate
    local width, height = gate.x-0.006, gate.high-gate.low
    local x, y = -s*width/2, (gate.high+gate.low)/2
    g:box(x,y,0.005, width,height,0.045,paint)
    Body.face(g, x,y,-0.0185, width-0.06,height-0.06,lining)
    Body.face(g, x,2.32,0.0285, 0.72,0.56,iron)
    Body.face(g, x,2.32,0.0295, 0.65,0.49,frosted)
    Body.face(g, x,2.32,-0.0195, 0.65,0.49,frosted)
    Body.face(g, x,1.19,0.0285, width-0.02,0.12,accent)
    Body.face(g, x,1.575,0.0285, width-0.02,0.06,0xe2593f)
    if level ~= 0 then return end
    g:tube(-s*(width-0.07),gate.low+0.1,0.045, -s*(width-0.07),gate.high-0.1,0.045, 0.014,0.014,6,metal)
    g:box(-s*(width-0.07),1.72,0.055, 0.05,0.2,0.035,iron)
    for _, h in ipairs({1.3, 1.95, 2.65}) do g:box(-s*0.03,h,0.025, 0.1,0.07,0.04,metal) end
    Livery.pulse(g, function(u, v) return {x+u, 1.86+v, 0.0285} end, 0.1, 0.022, accent, 0.44)
end

local function draw(renderer, lod, car, pitch, roll, level, paint, accent)
    local spec = car.spec
    paint, accent = paint or spec.paint, accent or spec.accent
    local key = "gate" .. level
    if not lod[key] then
        lod[key] = {}
        for s = -1, 1, 2 do lod[key][s] = Parts.mesh(leaf, spec, s, level, paint, accent) end
        lod[key].litter = Parts.mesh(Litter.build, level)
    end
    local open = car.gate or 0
    open = open*open*(3-2*open)
    for s = -1, 1, 2 do
        local x, y, z = Chassis.mount(car, pitch, roll, s*spec.gate.x, 0, spec.gate.z)
        renderer:draw(lod[key][s], x, y, z, car.yaw - s*wide*open, pitch*math.cos(wide*open), roll*math.cos(wide*open))
    end
    if not car.litterAway then
        local x, y, z = Chassis.mount(car, pitch, roll, spec.litter.x, spec.floorY, spec.litter.z)
        renderer:draw(lod[key].litter, x, y, z, car.yaw, pitch, roll)
    end
end

-- Both sides flash in turn, twice each. Whoever avoids flashing light sees a steady glow.
local function phase(steady)
    if steady then return 0 end
    local t = (clock.now() * 1.9) % 1
    if t % 0.25 > 0.15 then return end
    return t < 0.5 and -1 or 1
end

local function beacons(renderer, lod, car, pitch, roll, steady)
    local side = phase(steady)
    if (car.horn or 0) == 0 or not side then return end
    lod.beacons = lod.beacons or {}
    if not lod.beacons[side] then
        lod.beacons[side] = Parts.mesh(function(g)
            for s = -1, 1, 2 do
                if side == 0 or s == side then
                    Ward.domes(g, s, blue[1], true)
                    g:box(s*0.56,3.07,-0.98, 0.69,0.06,0.246,blue[2])
                    g:box(s*0.99,3.07,3.24, 0.135,0.06,0.135,blue[2])
                end
            end
        end)
    end
    renderer:draw(lod.beacons[side], car.x, Chassis.bodyY(car), car.z, car.yaw, pitch, roll)
end

-- The glow on the road and the walls around it.
local function glow(renderer, car, steady, power)
    local side = phase(steady)
    if (car.horn or 0) == 0 or not side then return end
    for _, z in ipairs({-0.98, 3.24}) do
        local x, y, v = Chassis.mount(car, 0, 0, side*0.9, 3.2, z)
        renderer:movingLight(x, y, v, 9, 0x2f74ff, power)
    end
end

return {draw = draw, beacons = beacons, glow = glow}
