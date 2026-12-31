local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local Terrain = Game.layout.terrain
local Walk = {}
local doors = {
    saege = {{0, -11.5}, {0, -28.5}},
    rast = {{0, -7.5}, {4.25, -5.57}, {4.25, -10.08}},
    wabe = {{0, -9.5}, {-3, -8.75}},
    farn = {{0, -19.5}},
    quelle = {{0, -11.5}, {12, -8.5}},
}
local routes = {
    saege = {{-.61, -11}, {-.61, -29}, {.61, -29}, {.61, -11}, {0, -11},
             {0, -31}, {0, -26}, {-3.5, -26}, {-3.5, -23.6}, {0, -23.6},
             {1.6, -20.6}, {1.6, -10}, {8.4, -10}, {8.4, -12.56}, {11.8, -12.56}, {11.8, -4}, {0, -4}},
    rast = {{0, -10.52}, {-.68, -10.52}, {0, -6.94}, {3.8, -6.94}, {3.8, -5.57},
            {5.69, -5.57}, {5.69, -10.08}, {2.7, -10.08}, {2.7, -5}, {0, -5}},
    wabe = {{0, -7}, {-2.94, -8.67}, {0, -7}, {0, -11.76}, {-2.86, -11.76}, {0, -13.46},
            {3.48, -13.46}, {4.36, -13.46}, {4.36, -15.79}, {4.36, -13.46}, {0, -13.46},
            {0, -6}, {6.86, -6}, {6.86, -13.62}, {6.86, -3}, {0, -3}},
    farn = {{0, -23.73}, {-5.98, -23.73}, {-5.98, -26.04}, {5.83, -26.04}, {5.83, -23.22},
            {0, -23.22}, {0, -16.04}, {3.91, -17.54}, {0, -16.04}, {0, -9.35}},
    quelle = {{0, -14.49}, {-3.13, -14.56}, {-9.91, -14.94}, {-3.11, -14.64}, {0, -14.32},
              {3.91, -14.32}, {3.91, -20.95}, {0, -21.65}, {-8.72, -21.65}, {0, -21.65},
              {3.91, -21.1}, {3.91, -15.44}, {12.68, -15.44}, {12.68, -17.97},
              {12, -16.13}, {12, -6.19}, {0, -6.19}},
}
local solids = {
    saege = {{-7.1, -17}, {3.2, -18}, {-11.2, -22}, {10.1, -8.5}, {-5.6, -18}},
    rast = {{-3.1, -8}, {-4.3, -12.46}, {4.81, -7.94}, {7.56, -6.67}, {6.1, -2.61}},
    wabe = {{-2.8, -10.01}, {1.28, -11.2}, {3.12, -14.91}, {8.4, -6.08}, {-10.19, -9.76}},
    farn = {{0, -25.09}, {7.236, -22.1}, {-6.1, -20.64}, {2.248, -14.44}, {-2.57, -3.48}},
    quelle = {{-10, -12.09}, {-4.07, -17.01}, {0, -15.68}, {-10, -17.36}, {1.72, -23.51},
              {8.95, -9.01}, {16.93, -14}, {7, -13.39}},
}

function Walk.point(target, x, z)
    local c, s = math.cos(target.yaw), math.sin(target.yaw)
    return target.x + c*x - s*z, target.z + s*x + c*z
end

-- Bracket the inside edge and both faces of each steel shoe to within two millimetres.
local function millGates(world, target)
    local function blocked(x, z)
        local u, v = Walk.point(target, x, z)
        return world:blocked(u, v, Game.radius)
    end
    local edge, face = 3.173-Game.radius, .2455+Game.radius
    for _, z in ipairs({-12, -28}) do
        for side = -1, 1, 2 do
            local x = side*3.35
            assert(blocked(side*(edge+.002), z) and not blocked(side*(edge-.002), z), "Mill gate width")
            for dir = -1, 1, 2 do
                assert(blocked(x, z+dir*(face-.002)) and not blocked(x, z+dir*(face+.002)), "Mill gate depth")
            end
        end
    end
end

-- Pass the high box truck beside the hanging hook and the low timber bundle down the centre.
local function millFreight(world, target)
    local collision = require("games.linden.vehicles.collision")
    local function sweep(x, spec)
        local load = {spec = spec}
        for z = -32, -8, .25 do
            local u, v = Walk.point(target, x, z)
            assert(not collision.blocked(world.vehicles, load, u, world:height(u, v), v, -target.yaw),
                ("Mill passage blocked at %.2f, %.2f"):format(x, z))
        end
    end
    sweep(-1.5, require("games.linden.vehicles.transit.truck"))
    local box, scale = world.objects.library.baudi_haus_holzpaket.bounds, 1.37
    sweep(0, {halfWidth = box.w*scale/2, halfLength = box.d*scale/2, height = box.h*scale})
end

-- Walk both directions, including machine aisles, the bus, backstage and the side passage.
function Walk.approach(world, t)
    if t.id == "saege" then
        millGates(world, t)
        millFreight(world, t)
    end
    local paved = require("tests.alley_walk")(world, Game.radius, true)
    local x, z, distance = t.x, t.z, 0
    while Lanes.nearest(x, z) > 0 do
        assert(select(2, Terrain.sample(x, z)) == "town", "Grass on the approach to " .. t.id)
        distance = distance + .25
        assert(distance < 40, t.id)
        x, z = Walk.point(t, 0, distance)
    end
    local visitor = {x = x, z = z}
    local function step(a, b)
        local u, v = Walk.point(t, a, b)
        world:move(visitor, u-visitor.x, v-visitor.z, Game.radius)
        assert(math.abs(visitor.x-u)+math.abs(visitor.z-v) < .001,
            ("%s blocked before %.2f, %.2f"):format(t.id, a, b))
    end
    step(0, 0)
    local route = routes[t.id]
    for _, goal in ipairs(route) do step(unpack(goal)) end
    for i = #route-1, 1, -1 do step(unpack(route[i])) end
    step(0, 0)
    step(0, distance)
    for _, door in ipairs(doors[t.id]) do
        local u, v = Walk.point(t, unpack(door))
        assert(select(2, Terrain.sample(u, v)) == "town", t.id)
        assert(paved(u, v))
    end
    for _, spot in ipairs(solids[t.id]) do
        local u, v = Walk.point(t, unpack(spot))
        assert(world:blocked(u, v, .12), t.id .. " missing collider")
    end
end

-- Follow every bend starting inside the existing road, including the last metres to the forecourt.
function Walk.trails(world)
    local connections = {["Alter Kurweg"] = "Weidenring", Farnstieg = "Westbogen"}
    for _, road in ipairs(Atlas.roads) do
        if connections[road.name] then
            local first = road.points[1]
            local gap, lane = Lanes.nearest(first.x, first.z, true)
            assert(gap < 0 and lane.road.name == connections[road.name])
            local hiker = {x = first.x, z = first.z}
            for i = 2, #road.points do
                local goal = road.points[i]
                world:move(hiker, goal.x-hiker.x, goal.z-hiker.z, Game.radius)
                assert(math.abs(hiker.x-goal.x)+math.abs(hiker.z-goal.z) < .001, road.name)
            end
            connections[road.name] = nil
        end
    end
    assert(not next(connections))
end

-- Flood from the arrival marker in 20 cm steps, within this clearing. A clear but isolated
-- standing spot on the wrong side of a wall must never pass the seating test.
function Walk.reachable(world, site)
    local queue, seen, first = {}, {}, 1
    local x, z = site.target.x, site.target.z
    local function key(i, j) return i + 512*j end
    local function visit(i, j)
        local id = key(i, j)
        if seen[id] ~= nil then return end
        local u, v = x + i*.2, z + j*.2
        seen[id] = math.abs(site.x-u) <= site.rx and math.abs(site.z-v) <= site.rz
            and not world:blocked(u, v, Game.radius) and not world.vehicles:blocked(u, v, Game.radius)
        if seen[id] then queue[#queue+1] = {i, j} end
    end
    visit(0, 0)
    while first <= #queue do
        local i, j = unpack(queue[first])
        first = first+1
        visit(i-1, j)
        visit(i+1, j)
        visit(i, j-1)
        visit(i, j+1)
    end
    return function(u, v)
        return seen[key(math.floor((u-x)*5+.5), math.floor((v-z)*5+.5))]
    end
end

return Walk
