local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local Levels = require("games.linden.levels")
local Chassis = require("games.linden.vehicles.chassis")
local Fleet = require("games.linden.vehicles")
local Transit = require("games.linden.vehicles.transit")
local Pace = require("tests.pace")
local routes = {
    bogen = {"Bogensteig", "Seestraße"}, glutbucht = {"Glutpfad", "Seeweg"},
    wurzel = {"Wurzelweg", "Alte Forststraße"}, faerberei = {"Färberstich", "Marschchaussee"},
    schrott = {"Schrottweg", "Dockbogen", {x = 275, z = 3428}},
}
local roads = {}
for _, road in ipairs(Atlas.roads) do roads[road.name] = road end

local function joins(point, road)
    for i = 2, #road.points do
        local a, b = road.points[i-1], road.points[i]
        local x, z = point.x-a.x, point.z-a.z
        local u, v = b.x-a.x, b.z-a.z
        local t = math.max(0, math.min(1, (x*u+z*v)/(u*u+v*v)))
        if (x-t*u)^2 + (z-t*v)^2 < .1^2 then return true end
    end
end

-- Start on the old road and follow the rendered centreline, including every smoothed bend.
local function approach(world, target)
    local name, from, turn = unpack(routes[target.id])
    local road = assert(roads[name])
    local points = road.points
    assert(joins(points[1], roads[from]) and joins(turn or target, road), name)
    local walker = {x = points[1].x, z = points[1].z}
    for i = 2, #points do
        local a, b = points[i-1], points[i]
        local dx, dz = b.x-a.x, b.z-a.z
        local length = math.sqrt(dx*dx+dz*dz)
        local sideX, sideZ = 1.25*dz/length, -1.25*dx/length
        local n, previous = math.ceil(length*2), world:height(a.x, a.z)
        for j = 1, n do
            local x, z = a.x+dx*j/n, a.z+dz*j/n
            local y = world:height(x, z)
            assert(math.abs(y-previous)*n/length < .3, name .. " grade")
            assert(not world:blocked(x+sideX, z+sideZ, Game.radius), name .. " right verge")
            assert(not world:blocked(x-sideX, z-sideZ, Game.radius), name .. " left verge")
            previous = y
        end
        world:move(walker, dx, dz, Game.radius)
        assert(math.abs(walker.x-b.x) + math.abs(walker.z-b.z) < .001, name .. " blocked")
    end
    if turn then
        world:move(walker, turn.x-walker.x, turn.z-walker.z, Game.radius)
        assert(math.abs(walker.x-turn.x) + math.abs(walker.z-turn.z) < .001, name .. " crossing")
    end
    world:move(walker, target.x-walker.x, target.z-walker.z, Game.radius)
    assert(math.abs(walker.x-target.x) + math.abs(walker.z-target.z) < .001, name .. " disconnected")
end

local function panorama(world, target, site)
    local posts = 0
    for _, item in ipairs(world.objects.all) do
        if item.shape.id == "story_wegmarke" then
            local gap, segment = Lanes.nearest(item.x, item.z)
            assert(gap > .7 and gap < 1.2 and segment.road == roads.Bogensteig)
            posts = posts+1
        end
    end
    assert(posts == 13)
    local p = Game.spawn(1, "Nora")
    p.x, p.z = target.x, target.z
    for _, direction in ipairs({1, -1}) do
        local climbing = false
        for _ = 1, Pace.ticks(0, site.z+10-target.z, true) do
            Game.step(world, p, {x = 0, z = direction, run = true}, 1/60)
            if p.state.floor == 3 then climbing = true end
            if direction < 0 and p.z <= target.z+.1 then break end
        end
        assert(climbing)
        if direction == 1 then
            assert(p.state.floor == 1 and p.z > site.z+9 and p.z < site.z+9.89)
            local y = Levels.view(world, 1):height(p.x, p.z)
            assert(y > 331 and y < 332)
            assert(world:trace({x = p.x, y = y+1.65, z = p.z},
                               {x = p.x, y = y-12, z = p.z+525}) == 1, "Obstructed panorama")
        else
            assert(p.state.floor == 0 and math.abs(p.z-target.z) < .11)
        end
    end
end

local function concealment(world, site)
    local y = world:height(site.x, site.z)
    for _, offset in ipairs({-1.6, 0, 1.6}) do
        local eye = {x = site.x+9, y = y+1.64, z = site.z+offset}
        assert(world:trace(eye, {x = site.x+3, y = eye.y, z = site.z}) == 1)
        assert(world:trace(eye, {x = site.x-10, y = y+2.3, z = site.z+3.18}) < 1, "Visible from the gate")
    end
end

-- Drive a stock lorry across the scale and dismount inside the yard.
local function weighbridge(world, site)
    local fleet, driver = Fleet.new(world), Game.spawn(1, "Nora")
    local truck
    for _, car in ipairs(fleet.list) do
        if car.spec == Transit.truck then truck = car break end
    end
    local entry = roads.Schrottweg.points[1]
    truck.x, truck.z, truck.yaw = entry.x, entry.z, math.pi/2
    truck.y = world:height(truck.x, truck.z)
    driver.x, driver.z = Chassis.point(truck, -truck.spec.halfWidth-.42, truck.spec.seatZ)
    assert(fleet:use(driver, {driver}))
    for _ = 1, 690 do
        assert(fleet:step(driver, {z = -1}, 1/60) and truck.speed > 0, "Obstructed weighbridge")
        if truck.x < site.x+8 then break end
    end
    assert(truck.x < site.x+8 and math.abs(truck.z-site.z+2) < .001)
    for _ = 1, 100 do fleet:step(driver, {run = true}, 1/60) end
    assert(fleet:use(driver, {driver}) and not driver.state.car)
    assert(not world:blocked(driver.x, driver.z, Game.radius))
end

return function(world, target, site)
    approach(world, target)
    if target.id == "bogen" then panorama(world, target, site) end
    if target.id == "faerberei" then concealment(world, site) end
    if target.id == "schrott" then weighbridge(world, site) end
end
