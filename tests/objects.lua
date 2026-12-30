local Game = require("games.linden")
local Objects = require("engine.world.objects")
local World = require("engine.world")
local objects = require("games.linden.placements")({})
local world = World.new(Game.layout.withObjects(objects))
local house = objects.library.seehaus
assert(house.levels and #house.levels == 3 and house.levels[3].triangles < house.levels[1].triangles)
assert(#house.colliders >= 8)

-- The building occupies several cells. A person can cross the entrance, but not the wall.
local p = Game.spawn(1, "Test")
assert(Game.action(world, p, {}, "travel:see"))
p.x = 1303
world:move(p, 0, -28, Game.radius)
assert(math.abs(p.z + 2415.425) < 0.001, "Entrance blocked")
local function trace(x, level)
    local y = world:height(x, -2410) + level
    return world:trace({x = x, y = y, z = -2406}, {x = x, y = y, z = -2414})
end
assert(trace(1303, 1.6) == 1 and trace(1303, 3.2) < 1 and trace(1306, 1.6) < 1)
world:move(p, 0, -12, Game.radius)
assert(p.z > -2418 and p.z < -2416)
world:move(p, 0, 18, Game.radius)
assert(p.z > -2401)

-- The collision boxes are independent of render detail and seat interaction is a Lua rule.
local seats = 0
world.grid:visit(1284, -2430, 1322, -2390, function(cell)
    for _, seat in ipairs(cell.seats) do
        if math.abs(seat.x - 1303) < 17 and math.abs(seat.z + 2414) < 15 then
            p.x, p.z = seat.x - math.sin(seat.yaw), seat.z - math.cos(seat.yaw)
            assert(not world:blocked(p.x, p.z, Game.radius))
            local players = {p}
            assert(Game.action(world, p, players, "use") and p.state.sitting)
            assert(p.x == seat.x and p.z == seat.z)
            assert(Game.action(world, p, players, "use") and not p.state.sitting)
            seats = seats + 1
        end
    end
end)
assert(seats == 7)
local pine
for _, item in ipairs(objects.all) do
    if item.shape.id == "kiefer" and item.x == 1318 and item.z == -2415 then pine = item end
end
assert(pine, "Missing lakeside pine")
assert(world:blocked(pine.x, pine.z, Game.radius))
assert(not world:blocked(pine.x + 1.5, pine.z, Game.radius))
local grown
for _, tree in ipairs(world.grid:at(pine.x, pine.z).planted) do
    if tree.x == pine.x and tree.z == pine.z then grown = tree end
end
assert(grown and grown.species == "pine" and math.abs(grown.h - 12.4 * pine.scale) < 0.001, "The pine is not drawn with its cell")

-- A small prop stays visible across the dining room. Furniture and explicit ranges win.
local dining = objects:group(require("games.linden.island.atlas").targets.restaurant.origin)
assert(dining:preview("restaurant_teller", {}).range == 32)
assert(dining:preview("restaurant_stuhl", {}).range >= 90)
assert(dining:preview("shop_tee", {}).range == 42)

-- A rotated wall crosses a cell corner, and its overhead beam only blocks the camera.
local draft = Objects.new(48, function() return 0 end)
draft:define("sample_wall", {draft = {{w = 10, h = 2.5, d = 0.3}, {z = 3, y = 3, w = 10, h = 0.3, d = 2}}})
local group = draft:group({x = 24, z = 24, yaw = 45})
group:place("sample_wall", {})
local scene = World.new({size = draft.size, extent = 4, generate = function(cell)
    cell.seats = {}
    draft:populate(cell)
end})
assert(scene:blocked(26, 22, 0.2) and scene:blocked(22, 26, 0.2))
assert(not scene:blocked(26, 26, 0.2))
assert(scene:trace({x = 26, z = 26, y = 1}, {x = 26, z = 26, y = 4}) < 1)
assert(scene:trace({x = 26, z = 26, y = 1}, {x = 22, z = 22, y = 1}) < 0.5)
local marker = group:place("sample_wall", {x = 8, yaw = 45, scale = 2})
assert(math.abs(marker.x - (24 + math.sqrt(32))) < 0.001 and math.abs(marker.yaw - math.pi/2) < 0.001)
assert(not pcall(draft.define, draft, "../invalid", {}))
assert(not pcall(draft.define, draft, "missing_model", {}))
