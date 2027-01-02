-- Moored vessels float in front of the quay, hold on to real bollards and stop swimmers without closing a way out.
local Game = require("games.linden")
local Plan = require("games.linden.klint.plan")
local Shore = require("games.linden.diving.shore")
local Stairs = require("games.linden.klint.waterfront.stairs")
local Vessels = require("games.linden.klint.waterfront.vessels")
local world = require("engine.world").new(Game.layout)
local radius = Game.radius

local swimmer = Game.spawn(1, "Nora")
swimmer.state.depth = 0
local wet = Shore.layer(world, swimmer, -3.5)

for i, site in ipairs(Vessels.sites) do
    local name = "Vessel " .. i
    local half = site.kind.length / 2
    for u = -half, half, 2 do
        local x, z = site.x + u * site.cos, site.z - u * site.sin
        assert(Plan.shore(x, z) < -2 and world.terrain.height(x, z) < -4.4, name .. " lies aground")
        if math.abs(u) < half - 4 then assert(wet:blocked(x, z, radius), name .. " lets swimmers through") end
    end
    assert(#site.lines == 2, name .. " is adrift")
    for _, line in ipairs(site.lines) do
        local x = site.x + line.u * site.cos + line.v * site.sin
        local z = site.z + line.v * site.cos - line.u * site.sin
        assert(math.abs(Plan.shore(x, z)) < 2, name .. " has no bollard")
    end
    for _, flight in ipairs(Stairs.sites) do
        local x, z = Stairs.point(flight, 0, -4)
        assert((x - site.x)^2 + (z - site.z)^2 > (half + 4)^2, name .. " blocks the stairs")
    end
end

local found = 0
world.grid:visit(Plan.bounds.left, Plan.bounds.top, Plan.bounds.right, Plan.bounds.bottom, function(cell)
    if not cell.vessel then return end
    found = found + 1
    local last = math.huge
    for detail = 0, 3 do
        local g = Geometry.new()
        Vessels.draw(g, cell, detail)
        assert(g:triangles() > 100 and g:triangles() < last, "A vessel vanishes at a distance")
        last = g:triangles()
    end
end)
assert(found == #Vessels.sites)
print(("Klint · %d moored vessels"):format(found))
