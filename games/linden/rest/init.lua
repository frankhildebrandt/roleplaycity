local Beds = require("games.linden.rest.beds")
local Levels = require("games.linden.levels")
local Hotels = require("games.linden.klint.hotels.sites")
local HomeBeds = require("games.linden.klint.homes.beds")
local Projects = require("games.linden.klint.projects")
local Numbers = require("games.linden.aid.litter.numbers")
local Rest = {}
local radius, reach = 0.32, 0.85

function Rest.get(world, id)
    if type(id) ~= "number" then return end
    if id > Numbers.beds then return world and world.litters and world.litters:bed(id) end
    local objects = world and world.objects
    local guest = objects and objects.hotelBeds
    return guest and guest[id] or objects and HomeBeds.get(objects,id) or Beds.list(world)[id]
end

-- Trace just above the bedding, including closed doors and privacy screens.
local function reachable(world, bed, x, z)
    local floor = world:height(x, z)
    if math.abs(floor - bed.item.y) > 0.25 or world:blocked(x, z, radius) then return false end
    local from = {x = x, y = floor + 1.25, z = z}
    local to = {x = bed.x, y = bed.y + 0.21, z = bed.z}
    return world:trace(from, to, 0.04) == 1
end

-- Pick the closest edge first. A busy bed must not redirect E to its neighbour.
function Rest.nearest(world, player, players)
    local state = player.state
    if state.bed or state.sitting or state.car or state.device or state.ragdoll or state.carry or state.activity
        or (state.wave or 0) > 0 or (state.lift or 0) ~= 0 then return end
    local site,n = Hotels.guest(player)
    local hotel = site and world.objects.hotels and world.objects.hotels[site]
    if not hotel and (state.floor or 0)>2 and not Projects.height(state.floor,player.x,player.z) then return end
    local beds = hotel and hotel[n] or world.objects and HomeBeds.near(world.objects, player) or Beds.list(world)
    world = Levels.view(world, state.floor)
    local nearest, best = nil, reach^2
    local function consider(bed)
        local u, v = bed:localPoint(player)
        local dx = math.max(0, math.abs(u) - bed.halfWidth)
        local dz = math.max(0, math.abs(v) - bed.halfLength)
        local distance = dx*dx + dz*dz
        if distance < best and reachable(world, bed, player.x, player.z) then
            nearest, best = bed, distance
        end
    end
    for _, bed in ipairs(beds) do consider(bed) end
    for _, bed in ipairs(world.litters and world.litters:beds() or {}) do
        if bed.litter.floor == (state.floor or 0) then consider(bed) end
    end
    if not nearest then return end
    for _, other in pairs(players) do
        if other.state.bed == nearest.id then return end
    end
    return nearest
end

local function close(point, x, z)
    return point and (point.x - x)^2 + (point.z - z)^2 < (2 * radius)^2
end

-- Check live bodies and vehicles as well as reserved return positions.
local function vacant(world, players, player, x, z)
    if not world.level and world.vehicles and world.vehicles:blocked(x, z, radius) then return false end
    local crowd = world.occupants
    if crowd and crowd:occupied(player, x, z, world:height(x, z), radius) then return false end
    for _, other in pairs(players) do
        if other ~= player and Levels.same(player, other)
            and (close(other.standing, x, z) or (not crowd and close(other, x, z))) then return false end
    end
    return true
end

-- Prefer the original approach, then the nearest clear side or foot of the bed.
local function exit(world, bed, player, players)
    local origin = player.standing or player
    local function free(x, z)
        return vacant(world, players, player, x, z) and reachable(world, bed, x, z)
    end
    if free(origin.x, origin.z) then return origin end
    local best, spot = math.huge
    local function try(u, v)
        local x, z = bed:point(u, v)
        local distance = (x - origin.x)^2 + (z - origin.z)^2
        if distance < best and free(x, z) then
            best, spot = distance, {x = x, z = z, yaw = math.atan2(bed.x - x, bed.z - z)}
        end
    end
    for side = -1, 1, 2 do
        local edge = side * (bed.halfWidth + radius + 0.08)
        try(edge, 0)
        try(edge, bed.halfLength * 0.65)
        try(edge, -bed.halfLength * 0.65)
        try(side * bed.halfWidth * 0.7, bed.halfLength + radius + 0.08)
        try(edge, bed.halfLength * 0.85)
        try(side * bed.halfWidth, bed.halfLength + 2 * radius)
    end
    try(0, bed.halfLength + radius + 0.08)
    return spot
end

-- Only change ownership after both the furniture and the destination are valid.
function Rest.use(world, player, players)
    local state = player.state
    if Numbers.lying(state) then return world.litters:rise(player) end
    if state.bed then
        local bed = Rest.get(world, state.bed)
        local spot = bed and exit(Levels.view(world, state.floor), bed, player, players)
        if not spot then return false end
        player.x, player.z, player.yaw = spot.x, spot.z, spot.yaw
        state.bed, player.standing = nil, nil
    else
        local bed = Rest.nearest(world, player, players)
        if not bed then return false end
        if bed.litter then return world.litters:lay(bed.litter, player) end
        player.standing = {x = player.x, z = player.z, yaw = player.yaw}
        player.x, player.z = bed:point(bed:lane(player), 0)
        state.bed, player.yaw = bed.id, bed.yaw
    end
    player.speed, player.move, state.pose = 0, nil, nil
    return true
end

return Rest
