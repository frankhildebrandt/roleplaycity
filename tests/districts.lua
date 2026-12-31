local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local buildings = require("games.linden.island.buildings")
local rows = require("games.linden.island.rows")
local world = require("engine.simulation").new(Game).world
local cells, streets, stores = {}, 0, 0

local function gap(b, x, z, w, d)
    return math.max(math.abs(x - b.x) - (w + b.w)/2, math.abs(z - b.z) - (d + b.d)/2)
end

-- Neighbours share an entire wall. No daylight or walkable slit at a streaming boundary.
local function shared(b, previous, label)
    assert(previous.yaw == b.yaw and previous.facing == b.facing, label)
    if b.yaw == 0 then
        assert(previous.x + previous.w/2 == b.x - b.w/2 and previous.z == b.z and previous.d == b.d, label)
    else
        assert(previous.z + previous.d/2 == b.z - b.d/2 and previous.x == b.x and previous.w == b.w, label)
    end
    assert(world:blocked((b.x + previous.x)/2, (b.z + previous.z)/2, Game.radius), label)
end

for i, b in ipairs(rows) do
    local label = ("%s (%.2f, %.2f)"):format(b.name or b.style, b.x, b.z)
    assert(b.joinLeft or b.joinRight, label)
    if b.adjoins then
        shared(b, rows[i-1], label)
    else
        streets = streets + 1
        assert(rows[i+1] and rows[i+1].adjoins == b, label)
    end
    if b.name then stores = stores + 1 end
    for _, other in ipairs(buildings) do
        if b ~= other then assert(gap(b, other.x, other.z, other.w, other.d) >= -0.0001, label) end
    end
    for _, site in ipairs(Game.layout.objects.venues) do
        assert(gap(b, site.x, site.z, 2*site.rx, 2*site.rz) >= 0, label)
    end
    for _, lot in ipairs(Atlas.plots) do assert(gap(b, lot.x, lot.z, lot.w, lot.d) >= 0.1, label) end
    for edge = -1, 1, 0.25 do
        for sign = -1, 1, 2 do
            assert(Lanes.nearest(b.x + edge*b.w/2, b.z + sign*b.d/2) > 2, label)
            assert(Lanes.nearest(b.x + sign*b.w/2, b.z + edge*b.d/2) > 2, label)
        end
    end

    local dx = b.yaw == 90 and b.facing or 0
    local dz = b.yaw == 0 and b.facing or 0
    local x, z = b.x + dx*b.w/2, b.z + dz*b.d/2
    local last = world:height(x, z)
    assert(math.abs(last - b.y) < 0.14, label)
    -- Include the kerb, but no sudden drops between a stepped terrace and its road.
    for step = 1, 36 do
        local a, c = x + dx*step/2, z + dz*step/2
        local h = world:height(a, c)
        assert(math.abs(h-last) < 0.14, label .. " steep front walk at " .. step/2)
        last = h
        if Lanes.nearest(a, c) < 0.2 then break end
    end
    local u, v = x + dx*1.5, z + dz*1.5
    assert(not world:blocked(u, v, Game.radius), label)
    assert(select(2, world.terrain.sample(u, v)) == "town", label)
    cells[world.grid:at(b.x, b.z)] = true
end

-- Leave a bank alongside the bend at the end of the timber row, not a cliff.
for x = -2826, -2818, 2 do
    local rise = world:height(x, -2694) - world:height(x, -2690)
    assert(rise > 0 and rise < 2.1, "Forsttal roadside cut at " .. x)
end

-- The collision grid may carry multiple copies, but the renderer and lamp list must not.
local Lamps = require("games.linden.scenery.buildings.terrace.lamps")
local seen, lit = 0, 0
local function light(_, x, y, z)
    assert(y - world:height(x, z) > 2.3)
    lit = lit + 1
end
for cell in pairs(cells) do
    for _, b in ipairs(cell.buildings) do
        if b.kind == "terrace" then seen = seen + 1 end
    end
    Lamps.light({light = light}, cell, 1)
end
assert(seen == #rows and lit == stores)
assert(#rows >= 500 and streets >= 130 and stores >= 120)
require("tests.quay_shelves")
