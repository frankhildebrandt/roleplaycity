local Chassis = require("games.linden.vehicles.chassis")
local Parts = require("games.linden.vehicles.articulation")
local Windows = require("games.linden.vehicles.windows")
local quad = require("games.linden.vehicles.surfaces").quad
local touring = require("games.linden.vehicles.touring")
local utility = require("games.linden.vehicles.utility")
local transit = require("games.linden.vehicles.transit")
local softtops = require("games.linden.vehicles.convertibles")

-- From the roof seal to the belt line. Each pair of pillars delimits one row.
local function frame(x, bottom, y, sill, ...)
    return {x = x, y = y, dx = bottom-x, travel = y-sill, ...}
end

local function saloon(s)
    local rear = s.estate and 1.156 or s.hatch-0.368
    return frame(s.width-(s.estate and 0.175 or 0.21), s.width-0.112, s.roofY-0.092, s.sill+0.024,
                 {s.header+0.123, s.pillar}, {s.pillar+0.091, rear})
end

local frames = {
    [Chassis] = frame(0.713, 0.804, 1.494, 0.974, {-0.426, 0.192}, {0.257, 0.962}),
    [touring.compact] = saloon(touring.compact),
    [touring.sedan] = saloon(touring.sedan),
    [touring.wagon] = saloon(touring.wagon),
    [utility.suv] = frame(0.786, 0.855, 1.68, 1.121, {-0.453, 0.21}, {0.324, 1.119}),
    [utility.pickup] = frame(0.815, 0.907, 1.803, 1.202, {-0.662, 0.195}),
    [utility.minivan] = frame(0.813, 0.86, 1.736, 1.028, {-0.929, -0.207}, {-0.096, 0.996}, {1.099, 1.918}),
    [transit.truck] = frame(1.002, 1.024, 2.303, 1.659, {-3.049, -1.807}),
    [transit.bus] = frame(1.131, 1.131, 2.16, 1.104, {-3.8765, -2.875}),
    [softtops.roadster] = frame(0.681, 0.732, 1.44, 0.86, {-0.321, 0.526}),
    [softtops.cabrio] = frame(0.681, 0.732, 1.52, 0.934, {-0.501, 0.562}),
}

-- The scenery pass is opaque. Draw both faces of the polished edge and glints, leaving the view clear.
local function glass(g, frame, index, side, frameless)
    local front, back = unpack(frame[math.ceil(index/2)])
    local function point(z, depth)
        return {side*frame.dx*depth/frame.travel, -depth, z}
    end
    local function band(a, b, c, d, color)
        quad(g, a,b,c,d,color)
        quad(g, d,c,b,a,color)
    end
    local edge = frameless and 0.009 or 0.015
    band(point(front, 0), point(back, 0), point(back, edge), point(front, edge), 0x15517684)
    band(point(front, edge), point(back, edge), point(back, edge+0.006), point(front, edge+0.006), 0xbce0dc)
    local function highlight(z, width, length, color)
        local endZ = z-0.52*length
        band(point(z, edge+0.006), point(z+width, edge+0.006), point(endZ+width*0.34, length),
             point(endZ, length), color)
    end
    highlight(front+0.132, 0.022, 0.188, 0x1592bdc7)
    highlight(front+0.165, 0.008, 0.125, 0x15cce3da)
    if frameless then
        local y = frame.travel
        band(point(front, 0), point(front+0.008, 0), point(front-0.493, y), point(front-0.501, y), 0x1591b3bb)
        band(point(back, 0), point(back-0.008, 0), point(back+0.056, y), point(back+0.064, y), 0x1580a6ae)
    end
end

-- Cache each pane once per model, regardless of livery, garage preview or motor direction.
return function(renderer, cache, car, pitch, roll)
    local spec = car.spec
    local frame = frames[spec]
    cache.glass = cache.glass or {}
    cache.glass[spec] = cache.glass[spec] or {}
    local meshes = cache.glass[spec]
    for i = 1, spec.windows do
        local t = Windows.drop(car, i)
        if t < 1 then
            local side = spec.seats[i].x < 0 and -1 or 1
            meshes[i] = meshes[i] or Parts.mesh(glass, frame, i, side, spec.roof)
            local x, y, z = Chassis.mount(car, pitch, roll, side*(frame.x+frame.dx*t), frame.y-frame.travel*t, 0)
            renderer:draw(meshes[i], x, y, z, car.yaw, pitch, roll)
        end
    end
end
