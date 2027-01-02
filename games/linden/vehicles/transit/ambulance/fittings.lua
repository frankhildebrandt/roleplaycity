-- What moves on an ambulance: both rear doors, the stretcher in its rail and the blue lights.
local Chassis = require("games.linden.vehicles.chassis")
local Litter = require("games.linden.aid.litter.mesh")
local Parts = require("games.linden.vehicles.articulation")
local Body = require("games.linden.vehicles.transit.bodywork")
local Outline = require("games.linden.vehicles.coachwork.outline")
local quad = require("games.linden.vehicles.surfaces").quad
local Glow = require("games.linden.vehicles.coachwork.glow")
local Shape = require("games.linden.vehicles.transit.ambulance.shape")
local iron, frosted, metal, lining, coral = 0x243138, 0xc9dcdd, 0xbac6c6, 0xe4e7e1, 0xe2593f
local tinted, chrome = 0x3d27343a, 0x3dd9dedd
local wide, blue = math.rad(104), {0x011d5cff, 0x0190e0ff}

-- A flat field with round corners in the plane of a leaf, seen from behind the car or from the sick bay.
local function field(g, x, y, z, w, h, radius, color, inside)
    local loop = Outline.round({{-w/2,-h/2}, {w/2,-h/2}, {w/2,h/2}, {-w/2,h/2}}, 0, radius, 3, {1,1,1,1})
    for i = 1, #loop-1 do
        local a, b = loop[i], loop[i+1]
        if inside then a, b = b, a end
        g:triangle(x,y,z, x+a[1],y+a[2],z, x+b[1],y+b[2],z, color)
    end
end

-- The bar that locks both ends of a leaf, with its guides and the grip.
local function bar(g, x, low, high)
    g:tube(x,low,0.047, x,high,0.047, 0.013,0.013,8,metal)
    for _, y in ipairs({low+0.06, 1.42, 2.02, high-0.06}) do g:box(x,y,0.036, 0.055,0.05,0.03,iron) end
    field(g, x,1.72,0.0295, 0.11,0.26,0.03, iron)
    g:box(x,1.72,0.06, 0.035,0.2,0.022,chrome)
end

-- Stripes that lean towards the middle warn the traffic behind.
local function chevrons(g, s, x, y, w, h, z, color)
    local pitch, lean = 0.3, 0.22
    for i = -2, 4 do
        local from = -w/2 + i*pitch
        local function at(u, v) return {x - s*math.max(-w/2, math.min(w/2, u)), y + v*h, z} end
        local a, b, c, d = at(from,-0.5), at(from+pitch/2,-0.5), at(from+pitch/2+lean,0.5), at(from+lean,0.5)
        if math.abs(a[1]-b[1]) + math.abs(c[1]-d[1]) > 0.01 then
            if s < 0 then quad(g, a, b, c, d, color) else quad(g, b, a, d, c, color) end
        end
    end
end

-- One leaf around its own hinge. It reaches from there to the middle of the car.
local function leaf(g, spec, s, level, paint, accent)
    local gate = spec.gate
    local width, height = gate.x-0.006, gate.high-gate.low
    local x, y = -s*width/2, (gate.high+gate.low)/2
    g:box(x,y,0.005, width,height,0.045,paint)
    Body.face(g, x,y,-0.0185, width-0.06,height-0.06,lining)
    field(g, x,2.32,0.0285, 0.74,0.58,0.08, iron)
    field(g, x,2.32,0.0295, 0.68,0.52,0.06, tinted)
    field(g, x,2.32,-0.0195, 0.68,0.52,0.06, frosted, true)
    Body.face(g, x,1.19,0.0285, width-0.02,0.12,accent)
    Body.face(g, x,1.575,0.0285, width-0.02,0.06,coral)
    if level ~= 0 then return end
    chevrons(g, s, x,1.385, width-0.02,0.2,0.0285, accent)
    bar(g, -s*(width-0.09), gate.low+0.04, gate.high-0.04)
    for _, h in ipairs({1.13, 1.95, 2.72}) do
        g:box(-s*0.05,h,0.031, 0.16,0.055,0.012,metal)
        g:tube(-s*0.002,h-0.045,0.034, -s*0.002,h+0.045,0.034, 0.014,0.014,8,iron)
    end
    g:box(-s*(width-0.005),y,0.03, 0.018,height-0.02,0.008,iron)
    field(g, x,1.5,-0.0195, 0.66,0.5,0.05, 0xcfd6d1, true)
    g:tube(x-0.14,1.95,-0.04, x+0.14,1.95,-0.04, 0.012,0.012,6,0xe3a33a)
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
        renderer:draw(lod[key][s], x, y, z, car.yaw + s*wide*open, pitch*math.cos(wide*open), roll*math.cos(wide*open))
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

-- The bright middle of a lamp.
local function inner(corners)
    local result, x, y = {}, 0, 0
    for _, p in ipairs(corners) do x, y = x + p[1]/4, y + p[2]/4 end
    for i, p in ipairs(corners) do result[i] = {x + 0.7*(p[1]-x), y + 0.45*(p[2]-y)} end
    return result
end

local function beacons(renderer, lod, car, pitch, roll, steady)
    local side = phase(steady)
    if (car.horn or 0) == 0 or not side then return end
    lod.beacons = lod.beacons or {}
    if not lod.beacons[side] then
        lod.beacons[side] = Parts.mesh(function(g)
            for s = -1, 1, 2 do
                if side == 0 or s == side then
                    for sign, part in pairs({[-1] = Shape.canopy, [1] = Shape.beam}) do
                        Glow.lens(g, part, sign, s, part.coach.beacon, blue[1], 0.022)
                        Glow.lens(g, part, sign, s, inner(part.coach.beacon), blue[2], 0.026)
                    end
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
    for _, z in ipairs({-2.7, 3.55}) do
        local x, y, v = Chassis.mount(car, 0, 0, side*0.9, 3.0, z)
        renderer:movingLight(x, y, v, 9, 0x2f74ff, power)
    end
end

return {draw = draw, beacons = beacons, glow = glow}
