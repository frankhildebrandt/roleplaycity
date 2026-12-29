local Game = require("games.linden")
local Alleys = require("games.linden.island.alleys")
local Gardens = require("games.linden.island.gardens")
local Lanes = require("games.linden.island.lanes")
local Stations = require("games.linden.island.stations")
local Objects = require("engine.world.objects")

-- Test the small clearances around the kitchen pass, racks, chairs and door pockets.
local function clear(box, others)
    for _, other in ipairs(others) do
        if box.object ~= other.object and box.y + box.h > other.y+.025 and other.y + other.h > box.y+.025 then
            assert(math.abs(box.x-other.x) >= box.rx + other.rx - .001
                or math.abs(box.z-other.z) >= box.rz + other.rz - .001,
                box.object.shape.id .. " intersects " .. other.object.shape.id)
        end
    end
    others[#others+1] = box
end

return function(world, target)
    local site
    for _, candidate in ipairs(world.objects.venues) do
        if candidate.target == target then site = candidate end
    end
    assert(site and site.target.fixed and target.origin.yaw == -90)
    for _, garden in ipairs(Gardens.sites) do
        local p = garden.plot
        assert(math.abs(p.x-site.x) > site.rx+p.w/2 or math.abs(p.z-site.z) > site.rz+p.d/2)
    end
    assert(#Stations.list == 7)
    for _, station in ipairs(Stations.list) do
        assert(math.abs(station.x-site.x) > site.rx+25 or math.abs(station.z-site.z) > site.rz+25)
    end
    for x = 41, 56 do
        for z = 179, 197 do assert(not Alleys.near(x, z, .1), "Covered alley") end
    end
    local edge, road = Lanes.nearest(32.81, target.origin.z)
    assert(road.road.name == "Färbergasse" and edge >= 0 and edge < .15)
    for i = 0, 76 do
        local x, z = 32.81 + i*.1, target.origin.z
        assert(Alleys.near(x, z) and not world:blocked(x, z, Game.radius), x)
        assert(not world.vehicles:blocked(x, z, Game.radius))
    end

    assert(Alleys.near(40.799, target.origin.z))
    local parts, models, count = {}, {}, 0
    for _, item in ipairs(world.objects.all) do
        if math.abs(item.cx-site.x) < site.rx and math.abs(item.cz-site.z) < site.rz then
            local shape = item.shape
            for _, collider in ipairs(shape.colliders) do clear(Objects.volume(item, collider), parts) end
            if shape.id:match("^pizzeria_") and not models[shape.id] then
                count, models[shape.id] = count+1, true
                local levels = shape.levels
                assert(#levels == 3 and levels[1].triangles > levels[2].triangles
                    and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, shape.id)
                for _, level in ipairs(levels) do assert(level.batches <= 3, shape.id) end
            end
        end
    end
    assert(count == 34)
    local above, below = 0, 0
    site.lights({light = function(_, x, y, z, radius, colour, power)
        assert(radius > 0 and colour and power > 0 and math.abs(x-site.x) < site.rx and math.abs(z-site.z) < site.rz)
        if y < 0 then below = below+1 else above = above+1 end
    end})
    assert(above >= 20 and below >= 4)
end
