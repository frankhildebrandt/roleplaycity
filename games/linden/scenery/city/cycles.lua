local Loft = require("games.linden.scenery.city.cycle.loft")
local Stamp = require("games.linden.scenery.city.cycle.stamp")
local Wheel = require("games.linden.scenery.city.cycle.wheel")
local Fittings = require("games.linden.scenery.city.cycle.fittings")
local frame = require("games.linden.scenery.city.cycle.frame")
local drive = require("games.linden.scenery.city.cycle.drive")
local seat = require("games.linden.scenery.city.cycle.seat")
local dress = require("games.linden.scenery.city.cycle.look")
local Hoop = require("games.linden.scenery.city.cycle.hoop")
local Terrain = require("games.linden.island.terrain")
local Cycles = {}

-- The middle distance keeps the outline and the paint. Saddle and handlebar stay connected to the frame.
local function far(k, look)
    local paint = look.paint
    for s = -1, 1, 2 do Wheel.far(k, s*0.52, look.coal) end
    Loft.tube(k, {-0.52,0.349,0, -0.22,0.73,0, 0.31,0.81,0, 0.38,1.05,0}, 0.017, paint, 3)
    Loft.tube(k, {-0.52,0.349,0, -0.085,0.29,0, 0.335,0.74,0, 0.52,0.349,0}, 0.017, paint, 3)
    Loft.tube(k, {-0.085,0.29,0, -0.28,0.92,0}, 0.016, paint, 3)
    Loft.tube(k, {0.14,1.08,-0.253, 0.36,1.058,-0.1, 0.36,1.058,0.1, 0.14,1.08,0.253}, 0.012, look.coal, 3)
    Loft.tube(k, {-0.39,0.93,0, -0.32,0.935,0, -0.11,0.925,0}, {0.045,0.058,0.012}, look.leather, 4)
end

local function crate(k, look)
    local loops = {Loft.pinch(0.523,0.881,0,4)}
    for i = 0, 1 do
        local a, b, y = 0.119+i*0.024, 0.055+i*0.024, 0.881+i*0.177
        loops[i+2] = {{0.523-a,y,b}, {0.523+a,y,b}, {0.523+a,y,-b}, {0.523-a,y,-b}}
    end
    loops[4] = Loft.pinch(0.523,1.058,0,4)
    Loft.skin(k, loops, look.wicker)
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

-- Follow the pavement around a bicycle with a place in the world. Stands and racks bring their own level frame.
local function ground(k, item)
    if not item.x then return function() return 0 end end
    return function(x, z)
        return Terrain.height(item.x+x*k.c+z*k.s, item.z+z*k.c-x*k.s) - item.y
    end
end

-- The woven basket changes color with every strip and needs no smoothing.
local function bicycle(k, seed, loaded, floor)
    local look = dress(seed)
    if loaded then baskets[k.detail]:draw(k, look) end
    Loft.round(k, function()
        bodies[k.detail]:draw(k, look)
        if floor and k.detail == 0 then
            stand:draw(k, look)
            Fittings.foot(k, look, floor)
        end
    end)
end

function Cycles.single(k, item)
    if k.detail > 1 then return end
    bicycle(k, item.seed, true, ground(k, item))
end

-- A bicycle in front of a street rail, locked to its lower bar.
function Cycles.locked(k, item)
    if k.detail > 1 then return end
    Hoop.rail(k)
    Cycles.single(k:at(0,0,0.153), item)
end

-- Each hoop keeps clear of the axle nuts and the carrier beside it.
function Cycles.rack(k, item)
    if k.detail > 1 then return end
    for i = -1, 1 do
        local x = i*0.82
        Hoop.rack(k:at(x,0,0,90))
        if i ~= item.seed%3-1 then
            bicycle(k:at(x+0.118,0,0,i == 0 and 90 or -90), item.seed+i, i == 1)
        end
    end
end

return Cycles
