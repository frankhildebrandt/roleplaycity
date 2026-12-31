local Loft = require("games.linden.scenery.city.cycle.loft")
local Stamp = require("games.linden.scenery.city.cycle.stamp")
local Wheel = require("games.linden.scenery.city.cycle.wheel")
local Fittings = require("games.linden.scenery.city.cycle.fittings")
local frame = require("games.linden.scenery.city.cycle.frame")
local drive = require("games.linden.scenery.city.cycle.drive")
local seat = require("games.linden.scenery.city.cycle.seat")
local dress = require("games.linden.scenery.city.cycle.look")
local C = require("games.linden.scenery.traces.palette")
local Cycles = {}

-- The middle distance keeps the outline and the paint. Saddle and handlebar stay connected to the frame.
local function far(k, look)
    local paint = look.paint
    for s = -1, 1, 2 do Wheel.far(k, s*0.52, look.coal) end
    Loft.tube(k, {-0.52,0.349,0, -0.22,0.73,0, 0.31,0.81,0, 0.38,1.045,0}, 0.017, paint, 3)
    Loft.tube(k, {-0.52,0.349,0, -0.085,0.29,0, 0.335,0.74,0, 0.52,0.349,0}, 0.017, paint, 3)
    Loft.tube(k, {-0.085,0.29,0, -0.28,0.92,0}, 0.016, paint, 3)
    Loft.tube(k, {0.14,1.064,-0.253, 0.33,1.045,-0.1, 0.33,1.045,0.1, 0.14,1.064,0.253}, 0.015, look.coal, 3)
    Loft.tube(k, {-0.39,0.93,0, -0.32,0.935,0, -0.11,0.925,0}, {0.045,0.058,0.012}, look.leather, 4)
end

local function crate(k, look)
    Loft.tube(k, {0.523,0.878,0, 0.523,1.055,0}, {0.17,0.2}, look.wicker, 4, true)
end

local function near(k, look)
    for s = -1, 1, 2 do Wheel.draw(k, s*0.52, look) end
    frame(k, look)
    drive(k, look)
    seat(k, look)
    Fittings.bar(k, look)
    Fittings.cables(k, look)
    Fittings.guards(k, look)
    Fittings.lamps(k, look)
    Fittings.carrier(k, look)
end

local bodies = {[0] = Stamp.new(near), Stamp.new(far)}
local baskets = {[0] = Stamp.new(Fittings.basket), Stamp.new(crate)}
local stand = Stamp.new(Fittings.stand)

-- Round sections share one smooth highlight. Lugs, nuts and the woven basket keep their edges.
local function bicycle(k, seed, loaded, parked)
    local look, close = dress(seed), k.detail == 0
    if loaded then baskets[k.detail]:draw(k, look) end
    local first = close and k.g.smooth and k.g:triangles()
    bodies[k.detail]:draw(k, look)
    if parked and close then stand:draw(k, look) end
    if first then k.g:smooth(62, first) end
end

function Cycles.single(k, item)
    if k.detail > 1 then return end
    bicycle(k, item.seed, true, true)
end

function Cycles.rack(k, item)
    if k.detail > 1 then return end
    for i = -1, 1 do
        local x = i*0.85
        k:box(x,0.838,0, 0.067,0.071,1.22,C.iron)
        for s = -1, 1, 2 do k:box(x,0.39,s*0.58, 0.067,0.91,0.067,C.iron) end
        if i ~= item.seed%3-1 then
            bicycle(k:at(x+0.09,0,0,i == 0 and 90 or -90), item.seed+i, i == 1)
        end
    end
end

return Cycles
