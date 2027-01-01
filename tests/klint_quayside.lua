-- The quays of Klint: closed from the coping to the land, clean in front of the piles and open for everybody on foot.
local Game = require("games.linden")
local Plan = require("games.linden.klint.plan")
local Quays = require("games.linden.klint.quays")
local Stairs = require("games.linden.klint.waterfront.stairs")
local Goods = require("games.linden.klint.waterfront.goods")
local Lanes = require("games.linden.klint.lanes")
local Terrain = require("games.linden.island.terrain")
local world = require("engine.world").new(Game.layout)
require("games.linden.klint.waterfront")
local radius = Game.radius

local function bed(x, z)
    return Terrain.bed(x, z, (Terrain.sample(x, z)))
end

local paved, kinds, goods, closed, hidden = 0, {}, {}, {}, 0
for _, p in ipairs(Quays.sections) do
    local c, s = math.cos(p.yaw), math.sin(p.yaw)
    local function point(u, v) return p.x + u * c + v * s, p.z + v * c - u * s end
    if p.paved then
        paved = paved + 1
        -- The drawn land only drops where the slab covers it and stays below the water in front. Lowered house floors remain.
        for i = -2, 2 do
            local u = i * p.w / 5
            local x, z = point(u, Quays.apron + 0.02)
            if Plan.shore(x, z) > Quays.apron then
                assert(Terrain.interpolate(x, z, bed) > -0.3, ("Open pit at %.1f / %.1f"):format(x, z))
            end
            x, z = point(u, -1.1)
            if Plan.shore(x, z) < -1 then
                hidden = hidden + (Terrain.interpolate(x, z, bed) < Terrain.sea and 1 or 0)
            end
        end
    end
    local m = p.moorage
    if m then
        kinds[m.draw] = (kinds[m.draw] or 0) + 1
        assert(p.paved and Stairs.clear(p.x, p.z, 0))
        if m.good then
            goods[m.good] = true
            local x, z = point(0, Goods.line)
            assert(world:blocked(x, z, radius), "Goods without a body")
            assert(Lanes.lift(x, z) == 0, "Goods placed before the streets were known")
        end
        local x, z = point(0, 0.25)
        if world:blocked(x, z, radius) then closed[#closed + 1] = ("%.1f / %.1f"):format(x, z) end
    end
end
assert(paved > 600 and hidden > 0.99 * 5 * paved * 0.9, hidden)
-- Piers of the expressway and a few house corners reach the edge on their own.
assert(#closed < 12, table.concat(closed, ", "))
local n = 0
for _ in pairs(kinds) do n = n + 1 end
assert(n == 3)
for i = 1, #Goods do assert(goods[Goods[i]], i) end

-- Nobody starts a swim behind a railing: every flight keeps a way in from the quay.
for _, site in ipairs(Stairs.sites) do
    local x, z = Stairs.point(site, 0, -0.6)
    assert(not world:blocked(x, z, radius), ("Stairs closed at %.1f / %.1f"):format(x, z))
end
print(("Klint · %d paved quay sections, %d points free of sand in front of the piles"):format(paved, hidden))
