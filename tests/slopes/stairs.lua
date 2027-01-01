-- Every shore stair leads out of the water and back in, and the next one is never far.
local Game = require("games.linden")
local World = require("engine.world")
local Plan = require("games.linden.klint.plan")
local Stairs = require("games.linden.klint.waterfront.stairs")
local sqrt = math.sqrt

local world = World.new(Game.layout)
Game.prepare(world, {}, Game.radius)

local function walk(player, site, direction, arrived)
    local move = {x = direction * site.sin, z = direction * site.cos}
    for _ = 1, 1500 do
        Game.step(world, player, move, 1/60)
        if arrived() then return true end
    end
end

for i, site in ipairs(Stairs.sites) do
    world.grid.cache = {}
    local p = Game.spawn(1, "Mira")
    p.x, p.z = Stairs.point(site, 0, 12)
    assert(walk(p, site, -1, function()
        return (p.x - site.x) * site.sin + (p.z - site.z) * site.cos < Stairs.back - 0.5
    end), "nobody gets out of the water at flight " .. i)
    assert(not p.state.depth and not world:incline(p.x, p.z) and not world:blocked(p.x, p.z, Game.radius))
    assert(walk(p, site, 1, function() return p.state.depth end), "nobody gets back into the water at flight " .. i)
end

-- Metres along a closed shoreline to the flights that stand on it, in order.
local function positions(points)
    local list, length = {}, 0
    for i, a in ipairs(points) do
        local b = points[i % #points + 1]
        local dx, dz = b.x - a.x, b.z - a.z
        local span = sqrt(dx * dx + dz * dz)
        for _, site in ipairs(Stairs.sites) do
            local t = ((site.x - a.x) * dx + (site.z - a.z) * dz) / (span * span)
            local x, z = a.x + t * dx - site.x, a.z + t * dz - site.z
            if t >= 0 and t < 1 and x * x + z * z < 9 then list[#list + 1] = length + t * span end
        end
        length = length + span
    end
    table.sort(list)
    return list, length
end

-- Only the beach of The Breakers leaves a longer stretch without stairs.
local longer = 0
for _, coast in ipairs(Plan.coasts) do
    local list, length = positions(coast)
    assert(#list > 0, "a shore without stairs")
    for i, at in ipairs(list) do
        if (list[i + 1] or list[1] + length) - at > 165 then longer = longer + 1 end
    end
end
assert(longer == 1, "stairs are too far apart")
