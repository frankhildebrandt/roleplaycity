local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local lanes = require("games.linden.island.lanes")
local terrain = Game.layout.terrain
local trails = {}
for _, road in ipairs(Atlas.roads) do
    if road.kind == "trail" then trails[road.name] = road.points end
end

local routes = {
    losflut = {street = "Reusenhof", x = -3606.3, z = -687, {{x = -3629, z = -687}}},
    westwacht = {street = "Fischmarkt", x = -3564, z = -759, assert(trails.Wachweg)},
    kielrauch = {street = "Fischerweg", x = -3192, z = -718},
    nullwelle = {street = "Fischmarkt", x = -3564, z = -759, trails.Wachweg, assert(trails.Batteriepfad)},
    kielbruch = {street = "Reusenhof", x = -3552, z = -636, assert(trails.Wrackgang)},
}

-- Sweep all the way from the named road through the doorway and up to the working area.
local function walk(world, target, point)
    local route = routes[target.id]
    local player = Game.spawn(1, "Nele")
    player.x, player.z = route.x, route.z
    local distance, lane = lanes.nearest(player.x, player.z)
    assert(distance < 0 and lane.road.name == route.street and not world:blocked(player.x, player.z, Game.radius))

    local function step(x, z)
        world:move(player, x-player.x, z-player.z, Game.radius)
        assert(math.abs(player.x-x)+math.abs(player.z-z) < .001,
            ("%s blocked at %.2f, %.2f towards %.2f, %.2f"):format(target.id, player.x, player.z, x, z))
    end

    for _, leg in ipairs(route) do
        for _, p in ipairs(leg) do step(p.x, p.z) end
    end
    step(target.x, target.z)
    for z = 8, -1, -.5 do
        for x = -1.5, 1.5, .5 do
            local u, v = point(x, z)
            assert(select(2, terrain.sample(u, v)) == "town", target.name .. " unpaved entrance")
            assert(not world:blocked(u, v, Game.radius), target.name .. " obstructed entrance")
        end
        step(point(0, z))
    end
    local function go(x, z) step(point(x, z)) end
    if target.id == "losflut" then
        go(0, -10.51)
        go(2.5, -10.51)
        for side = -1, 1, 2 do
            for row = 1, 3 do
                local y = world:height(point(side*(1+row*2), -6))
                assert(math.abs(y-(row-1)*.28) < .001, "Raked seating")
            end
        end
    elseif target.id == "westwacht" then
        go(-2.39, -6.68)
        go(-2.39, -31)
        go(2.39, -31)
        go(2.39, -6.68)
        for z = -10, -30, -.25 do
            assert(math.abs(world:height(point(2.39, z))-(z+10)/8) < .001, "Slip height")
        end
        assert(terrain.blocked(point(0, -36)), "Slip must reach water")
    elseif target.id == "kielrauch" then
        go(-5.3, -1)
        go(-7.57, -1)
        go(-7.57, -4.58)
        go(0, -4.58)
        go(0, -8.34)
        go(1.93, -8.34)
    elseif target.id == "nullwelle" then
        go(0, -4.68)
        go(-1.6, -5.82)
        go(-1.6, -5.03)
        go(.86, -5.03)
        go(.86, -5.82)
    else
        go(0, -2.51)
        go(1.23, -2.51)
        go(1.23, -1.04)
        go(1.23, 1.24)
        go(4.14, 1.24)
        go(4.14, -12.8)
        go(0, -12.8)
        go(0, -25.6)
    end
end

local solids = {
    losflut = {{9.48,-9.41}, {-9.48,-6}, {0,-14.5}, {0,-11.65}, {3,-6}, {-7,-6}},
    westwacht = {{-4.86,-2}, {4.86,-2}, {6.98,-6.93}, {0,-17.31}, {3.53,-14}, {-3.53,-29}},
    kielrauch = {{-5.26,-2.29}, {0,-12.4}, {-8.17,-4}, {4.93,-7.33}, {7.79,-8.64}},
    nullwelle = {{-9.59,-5.08}, {-3.8,-.59}, {5.16,-5}, {0,-9.2}, {0,-7.14}, {1.98,-7.48}},
    kielbruch = {{-7.58,-4.98}, {7.72,-4.03}, {0,-5.61}, {2.04,-3.13}, {-.517,-3.802}},
}

return function(world, target, point)
    walk(world, target, point)
    for _, spot in ipairs(solids[target.id]) do
        local x, z = point(unpack(spot))
        assert(world:blocked(x, z, .1), ("%s missing collision at %.2f, %.2f"):format(target.id, x, z))
    end
end
