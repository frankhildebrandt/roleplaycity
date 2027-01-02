-- Walk everywhere a player can get to around a place or along a road, and remember the views from there.
local Atlas = require("games.linden.island.atlas")
local Game = require("games.linden")
local Hotels = require("games.linden.klint.hotels.sites")
local Kinds = require("games.linden.klint.homes.kinds")
local Levels = require("games.linden.levels")
local Plan = require("games.linden.klint.homes.plan")
local Stock = require("games.linden.klint.homes.stock")
local Walk = {}
-- Metres between two views, the length of one pace, and the eyes of a grown figure above the floor.
local stride, pace, eyes = 2.5, 0.25, 1.65

-- Every door stands open for the walker, its leaf stays where it is.
function Walk.world()
    local world = require("engine.world").new(Game.layout)
    world.open = setmetatable({}, {__index = function(_, id) return id ~= nil end})
    return world
end

local function length(a, b) return math.sqrt((a.x-b.x)^2 + (a.z-b.z)^2) end

-- A route has points and the width of the ground beside it. Roads know their own width.
local function route(name, radius)
    local target = Atlas.targets[name]
    if target then return {name = name, title = target.name, points = {{x = target.x, z = target.z}}, radius = radius} end
    for _, road in ipairs(Atlas.roads) do
        if road.name == name then
            local points = {}
            for i, p in ipairs(road.points) do points[i] = {x = p.x or p[1], z = p.z or p[2]} end
            return {name = name, title = name, points = points, radius = road.width/2 + 12}
        end
    end
    local points = {}
    for x, z in name:gmatch("(%-?[%d%.]+),(%-?[%d%.]+)") do points[#points+1] = {x = tonumber(x), z = tonumber(z)} end
    assert(#points > 0, "Unbekanntes Ziel: " .. name .. ". Die Liste zeigt ./build/overlap-scan ziele")
    return {name = name, title = name, points = points, radius = #points > 1 and 15 or radius}
end

-- A name, a road, coordinates, or all destinations of an island.
function Walk.routes(names, radius)
    local routes = {}
    for _, name in ipairs(names) do
        local found
        for _, island in ipairs(Atlas.islands) do
            if name == "alle" or name == "insel:" .. island.name:lower() then
                found = true
                for _, group in ipairs(island.groups) do
                    for _, target in ipairs(group.targets) do routes[#routes+1] = route(target.id, radius) end
                end
            end
        end
        if not found then routes[#routes+1] = route(name, radius) end
    end
    return routes
end

-- Rooms of homes and hotels are meshes of their own that this scan does not build.
local function furnished(player)
    if player.z < 10000 then return false end
    if Hotels.guest(player) then return true end
    local b, u, v = Stock.at(player.x, player.z)
    local plan = b and b.plans[player.state.floor]
    local space = plan and Plan.at(plan, u, v)
    return space and not Kinds[space.kind].outdoor
end

-- Take small paces and change the storey on the stairs like a player. Returns the walker where it has arrived.
local function go(world, from, dx, dz)
    local player = {id = 1, x = from.x, z = from.z, state = {floor = from.floor}}
    local steps = math.ceil(stride / pace)
    for _ = 1, steps do
        local x, z = player.x, player.z
        Levels.view(world, player.state.floor):move(player, dx*stride/steps, dz*stride/steps, Game.radius)
        if player.x == x and player.z == z then return end
        Levels.advance(world, player, z, x)
    end
    if length(player, {x = from.x+dx*stride, z = from.z+dz*stride}) < 0.6 then return player end
end

local function start(world, point)
    for ring = 0, 8 do
        for turn = 0, math.max(0, ring*6-1) do
            local a = turn / math.max(1, ring*6) * 2*math.pi
            local x, z = point.x + ring*math.cos(a), point.z + ring*math.sin(a)
            if not world:blocked(x, z, Game.radius) then return {x = x, z = z, floor = 0} end
        end
    end
end

local function distance(points, x, z)
    local nearest = length(points[1], {x = x, z = z})
    for i = 2, #points do
        local a, b = points[i-1], points[i]
        local dx, dz = b.x-a.x, b.z-a.z
        local t = math.max(0, math.min(1, ((x-a.x)*dx + (z-a.z)*dz) / math.max(dx*dx+dz*dz, 1e-9)))
        nearest = math.min(nearest, length({x = a.x+t*dx, z = a.z+t*dz}, {x = x, z = z}))
    end
    return nearest
end

-- Flood the ground from every start. A fence across the road does not end the walk, the next start lies behind it.
function Walk.explore(world, path, views)
    local seen, queue, head, count = {}, {}, 1, 0
    local function visit(place)
        local key = ("%d/%d/%d"):format(math.floor(place.x/stride+0.5), math.floor(place.z/stride+0.5), place.floor)
        if seen[key] or distance(path.points, place.x, place.z) > path.radius then return end
        seen[key] = true
        queue[#queue+1] = place
        local player = {x = place.x, z = place.z, state = {floor = place.floor}}
        if furnished(player) then return end
        count = count + 1
        views[#views+1] = {x = place.x, z = place.z, floor = place.floor,
                           y = Levels.view(world, place.floor):height(place.x, place.z) + eyes}
    end
    for i, point in ipairs(path.points) do
        local before = path.points[i-1]
        local parts = before and math.ceil(length(before, point) / 20) or 1
        for n = 1, parts do
            local t = n/parts
            local from = before or point
            local place = start(world, {x = from.x+(point.x-from.x)*t, z = from.z+(point.z-from.z)*t})
            if place then visit(place) end
        end
    end
    while queue[head] do
        local place = queue[head]
        head = head+1
        for _, way in ipairs({{1,0}, {-1,0}, {0,1}, {0,-1}}) do
            local player = go(world, place, way[1], way[2])
            if player then visit({x = player.x, z = player.z, floor = player.state.floor}) end
        end
    end
    return count
end

return Walk
