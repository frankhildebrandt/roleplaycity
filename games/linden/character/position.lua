local Atlas = require("games.linden.island.atlas")
local Levels = require("games.linden.levels")
local Floors = require("games.linden.placements.polizei.etagen")
local Lookout = require("games.linden.island.lookout")
local houses = require("games.linden.island.neighbours")
local Walkways = require("games.linden.walkways.plan")
local Seats = require("games.linden.seats")
local Arrivals = require("games.linden.klint.airport.arrivals")
local Clinic = require("games.linden.klint.hospital.site")
local Townhall = require("games.linden.klint.townhall.site")
local Pools = require("games.linden.klint.saltlight.pools")

-- From the middle floor both the ascending and descending stair lanes are active.
local function onStairs(view, x, z)
    local probe = {x = x, z = z, state = {floor = 1}}
    Levels.advance(view, probe)
    return probe.state.floor > 2
end

-- Station floor colliders have gaps at the seams. The tower has solid treads and open shafts.
local function supported(view, x, z)
    if not view.level then return true end
    if Levels.supports(view.objects, view.level, x, z) then return true end
    local site, u, v = Walkways.locate(x, z)
    if site then
        return view.level == Walkways.level and Walkways.supports(site, u, v)
    end
    local tower, side, depth = Lookout.locate(x, z)
    if not tower then
        if not Floors.locate(view.objects, x, z) then return false end
        return onStairs(view, x, z) == (view.level > 2)
    end
    if view.level > 2 then
        if onStairs(view, x, z) then return true end
        if math.abs(side) >= Lookout.lane or depth < 0 then return false end
    end
    local y = view:height(x, z)
    return view:trace({x = x, y = y + 0.2, z = z}, {x = x, y = y - 0.2, z = z}) < 1
end

local function near(point, x, z, distance)
    return point and (point.x - x)^2 + (point.z - z)^2 < distance^2
end

-- Leave room for seated visitors to stand up as well.
local function vacant(peers, x, z, radius)
    for _, other in pairs(peers) do
        if near(other, x, z, 2 * radius) or near(other.standing, x, z, 2 * radius) then return false end
    end
    return true
end

-- A saved outdoor position can now be inside a solid facade. Stay on that street.
local function pavement(x, z)
    for _, site in ipairs(houses) do
        if math.abs(x - site.x) <= site.w / 2 and math.abs(z - site.z) <= site.d / 2 then
            local step = site.facing * 6.75
            if site.yaw == 0 then return site.x, site.z + step end
            return site.x + step, site.z
        end
    end
    return x, z
end

-- Rooms behind a staff door never swap with the public side.
local function behind(floor, x, z)
    return Clinic.internal(floor, x, z) or Townhall.internal(floor, x, z)
end

-- Prefer the exact spot. Search short rings around new obstacles or other visitors.
local function place(world, player, players, point, floor, radius)
    if math.max(math.abs(point.x), math.abs(point.z)) > world.grid.edge then return end
    local view = Levels.view(world, floor)
    player.state.floor = floor
    local peers = Levels.peers(player, players)
    local zone = Arrivals.zone(point.x, point.z)
    local internal = behind(floor, point.x, point.z)
    local function stand(x, z)
        if Arrivals.zone(x, z) ~= zone or behind(floor, x, z) ~= internal then return end
        if floor == 0 and view.vehicles and view.vehicles:blocked(x, z, radius) then return end
        if view.occupants and view.occupants:occupied(player, x, z, view:height(x, z), radius) then return end
        if view:blocked(x, z, radius) or not supported(view, x, z) or not vacant(peers, x, z, radius) then return end
        player.x, player.z, player.yaw = x, z, point.yaw
        return true
    end
    local x, z = Pools.ashore(point.x, point.z)
    if stand(x, z) then return view, peers end
    if floor == 0 and view:blocked(x, z, radius) then
        x, z = pavement(x, z)
        if (x ~= point.x or z ~= point.z) and stand(x, z) then return view, peers end
    end
    for ring = 1, zone and 48 or 10 do
        local distance, count = ring * radius, ring * 8
        for i = 0, count - 1 do
            local angle = i * 2 * math.pi / count
            if stand(x + distance * math.cos(angle), z + distance * math.sin(angle)) then
                return view, peers
            end
        end
    end
end

-- Restore only the original seat, with a safe exit. A full secure area must not fall back to town.
return function(world, player, players, floor, pose, standing, radius)
    local point = standing or pose
    local view, peers = place(world, player, players, point, floor, radius)
    if not view then
        if floor > 0 and place(world, player, players, point, 0, radius) then return true end
        if Arrivals.zone(point.x, point.z) then return false end
        local fallback = Atlas.fallback(point, player)
        return place(world, player, players, fallback, 0, radius) ~= nil
    end
    if standing and (floor <= 2 or floor >= 5) then
        local seat = Seats.nearest(view, player, peers)
        if near(seat, pose.x, pose.z, 0.01) and vacant(peers, seat.x, seat.z, radius)
            and Arrivals.zone(seat.x, seat.z) == Arrivals.zone(point.x, point.z) then
            Seats.sit(player, seat)
        end
    end
    return true
end
