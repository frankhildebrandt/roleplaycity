local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Terrain = Game.layout.terrain
local Lanes = require("games.linden.island.lanes")
local World = require("engine.world")
local world = World.new(Game.layout)

-- Walk the full spine through server collision, and sample the centre and both sides of every lane.
local walker, meters, minutes = {}, 0, 0
for _, road in ipairs(Atlas.roads) do
    local points = road.points
    if road.kind == "main" then
        if not walker.x then walker.x, walker.z = points[1].x, points[1].z end
        assert(math.abs(walker.x - points[1].x) + math.abs(walker.z - points[1].z) < 0.001)
        minutes = minutes + road.meters * 0.06 / road.speed
    end
    for i = 2, #points do
        local a, b = points[i - 1], points[i]
        local dx, dz = b.x - a.x, b.z - a.z
        local length = math.sqrt(dx*dx + dz*dz)
        local n = math.ceil(length / 3)
        local previous
        for j = 0, n do
            local x, z = a.x + dx * j / n, a.z + dz * j / n
            local y = Terrain.height(x, z)
            if previous and road.kind == "main" then
                assert(math.abs(y - previous) * n / length < 0.105, road.name .. " too steep")
            end
            previous = y
            for sign = -1, 1 do
                local offset = sign * (road.width * 0.5 - 0.65) / length
                assert(not world:blocked(x + dz * offset, z - dx * offset, Game.radius), road.name)
            end
        end
        if road.kind == "main" then
            meters = meters + length
            world:move(walker, dx, dz, Game.radius)
            assert(math.abs(walker.x - b.x) + math.abs(walker.z - b.z) < 0.001, "Gap at " .. road.name)
        end
    end
    world.grid:prune({points[#points]}, 2)
end
assert(minutes >= 10 and minutes <= 15 and math.abs(minutes - Atlas.journey.minutes) < 0.001)
assert(math.abs(meters - Atlas.journey.meters) < 0.01 and math.abs(walker.z - Atlas.targets.sued.z) < 40)

-- The first party stays close to the pin. A surveyed footpath defines exact places
-- for the crowd, while ordinary destinations use the square around the pin.
local function fitsArrival(target, p, id)
    local dx, dz = p.x - target.x, p.z - target.z
    local distance = math.max(math.abs(dx), math.abs(dz))
    if id <= 16 and distance >= 2 then return false end
    if not target.arrivalOffsets then return distance < 11 end
    local c, s = math.cos(target.yaw), math.sin(target.yaw)
    local u, v = c * dx + s * dz, c * dz - s * dx
    for _, slot in ipairs(target.arrivalOffsets) do
        if math.abs(u - slot[1]) + math.abs(v - slot[2]) < 0.000001 then
            return not world:blocked(p.x, p.z, Game.radius)
        end
    end
    return false
end

local arrivals = 0
for _, target in pairs(Atlas.targets) do
    local port, occupied = Atlas.island(target).port, {}
    for id = 1, Game.capacity do
        local p = Game.spawn(id, "Test")
        p.x, p.z = port.x, port.z
        assert(Game.action(world, p, occupied, "travel:" .. target.id), "Blocked arrival at " .. target.id)
        assert(fitsArrival(target, p, id),
            ("Arrival at %s #%d offset %.2f / %.2f"):format(target.id,id,p.x-target.x,p.z-target.z))
        if target.gathering then
            assert(Lanes.nearest(p.x, p.z, true) > Game.radius, "Arrival on street at " .. target.id)
            assert(Game.location(world, p) == target.name, "Wrong place at " .. target.id .. " #" .. id)
        end
        if target.fixed then
            local dx, dz = p.x - target.origin.x, p.z - target.origin.z
            assert(dx * math.sin(p.yaw) + dz * math.cos(p.yaw) > 0, "Indoor arrival at " .. target.id)
            assert(Lanes.nearest(p.x, p.z) > Game.radius, "Arrival on road at " .. target.id)
        end
        for _, other in ipairs(occupied) do
            assert((other.x - p.x)^2 + (other.z - p.z)^2 > (Game.radius * 2)^2)
        end
        occupied[id] = p
        arrivals = arrivals + 1
    end
end

-- A modified client cannot use the map to skip the ferry.
for _, home in ipairs(Atlas.islands) do
    for _, away in ipairs(Atlas.islands) do
        local visitor = Game.spawn(1, "Test")
        visitor.x, visitor.z = home.port.x, home.port.z
        for _, category in ipairs(away.groups) do
            for _, target in ipairs(category.targets) do
                assert(Atlas.island(target) == away, target.id)
                local moved = Game.action(world, visitor, {visitor}, "travel:" .. target.id)
                assert(moved == (home == away), target.id)
            end
        end
        assert(Atlas.island(visitor) == home)
    end
end

-- The original lots must be clear even when the author has a local plan on disk.
local empty = World.new(Game.layout.withObjects(require("games.linden.placements")({})))
for _, p in ipairs(Atlas.plots) do
    for x = p.x - p.w/2, p.x + p.w/2, 2 do
        for z = p.z - p.d/2, p.z + p.d/2, 2 do
            assert(math.abs(Terrain.height(x, z) - p.y) < 0.001 and Lanes.nearest(x, z) > 0)
            assert(not empty:blocked(x, z, Game.radius), "Obstructed plot " .. p.id)
        end
    end
end

local player = Game.spawn(1, "Test")
for _, invalid in ipairs({"travel:0,0", "travel:sea", "travel:Klint", "travel:kap ", "travel:B00"}) do
    assert(not Game.action(world, player, {}, invalid))
end
player.state.sitting = true
assert(not Game.action(world, player, {}, "travel:kap"))
for _, area in ipairs(Atlas.reservations) do
    assert(math.abs(area.x) + area.w/2 < world.grid.edge and math.abs(area.z) + area.d/2 < world.grid.edge)
    assert(Terrain.blocked(area.x, area.z) and not Atlas.targets[area.id])
end
assert(Terrain.blocked(1710, -2350), "Lake")
assert(Terrain.height(Atlas.targets.gipfel.x, Atlas.targets.gipfel.z) > 380)
local coast = {x = 3290, z = -2170}
world:move(coast, 200, 0, Game.radius)
assert(coast.x < 3320 and not Terrain.blocked(coast.x, coast.z))
print(("Main road %.3f km, %.2f minutes, %d arrivals"):format(meters / 1000, minutes, arrivals))
