local Game = require("games.linden")
local Objects = require("engine.world.objects")
local houses = require("games.linden.island.neighbours")
local lanes = require("games.linden.island.lanes")
local world = require("engine.world").new(Game.layout)
local terrain = Game.layout.terrain
local streets, stores, streetCount = {}, 0, 0

-- These are scenic frontages. The pavement at each doorway must remain walkable.
for i, house in ipairs(houses) do
    if not streets[house.street] then
        streets[house.street], streetCount = true, streetCount + 1
    end
    if house.name then stores = stores + 1 end
    for j = 1, i - 1 do
        local other = houses[j]
        assert(math.abs(other.x - house.x) >= (house.w + other.w) / 2 - 0.01
            or math.abs(other.z - house.z) >= (house.d + other.d) / 2 - 0.01, house.street)
    end
    for dx = -1, 1 do
        for dz = -1, 1 do
            local y = terrain.height(house.x + dx * house.w / 2, house.z + dz * house.d / 2)
            assert(math.abs(y - house.y) < 0.10, house.street)
        end
    end
    local yaw = math.rad(house.yaw)
    for _, distance in ipairs({5.35, 6.75, 7.6}) do
        local step = distance * house.facing
        if house.name then
            local _, cover = terrain.sample(house.x + step * math.sin(yaw), house.z + step * math.cos(yaw))
            assert(cover == "town", house.name)
        end
        assert(not world:blocked(house.x + step * math.sin(yaw), house.z + step * math.cos(yaw),
            Game.radius), house.street)
    end
end

-- The old market and public seating groups share streets with the new rows.
local radii = {tree = 1.2, bench = 1.325, pot = 0.49, lamp = 0.18}
require("games.linden.scenery.city.plan")(function(kind, x, z)
    local extent = radii[kind] or 1.65
    for _, house in ipairs(houses) do
        assert(math.abs(x - house.x) >= house.w / 2 + extent
            or math.abs(z - house.z) >= house.d / 2 + extent, kind .. " on " .. house.street)
    end
end)

local props, seats = 0, 0
for _, object in ipairs(Game.layout.objects.all) do
    if object.shape.id:match("^inselgut_") then
        props = props + 1
        seats = seats + #(object.shape.seats or {})
        local box = Objects.volume(object, object.shape.bounds)
        for dx = -1, 1, 2 do
            for dz = -1, 1, 2 do
                assert(lanes.nearest(box.x + dx * box.rx, box.z + dz * box.rz) >= 1.6, object.shape.id)
            end
        end
    end
end
assert(#houses >= 228 and stores >= 115 and streetCount >= 19 and props >= 550 and seats >= 120)
print(("Frontages %d, shops %d, streets %d, props %d, seats %d"):format(#houses, stores, streetCount, props, seats))
