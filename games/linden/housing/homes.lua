local Atlas = require("games.linden.island.atlas")
local Money = require("games.linden.economy.money")
local Homes = {byId = {}, duration = 30*24*60*60, keyLimit = 8}
local buildings = {require("games.linden.housing.moewenhof")}

-- Use the same origin and rotation as the venue, including the entrance on a rotated street.
for _, site in ipairs(buildings) do
    site.origin = Atlas.targets[site.venue].origin
    local yaw = math.rad(site.origin.yaw or 0)
    site.c, site.s = math.cos(yaw), math.sin(yaw)
    for _, flat in ipairs(site) do
        assert(not Homes.byId[flat.id], "Duplicate home " .. flat.id)
        assert(Money.valid(flat.rent) and flat.rent > 0, "Invalid rent for " .. flat.id)
        assert(flat.price == nil or Money.valid(flat.price) and flat.price > 0, "Invalid price for " .. flat.id)
        flat.site = site
        Homes[#Homes+1], Homes.byId[flat.id] = flat, flat
    end
end

function Homes.point(site, x, z)
    return site.origin.x + site.c*x + site.s*z, site.origin.z - site.s*x + site.c*z
end

local function localPoint(site, x, z)
    local dx, dz = x-site.origin.x, z-site.origin.z
    return site.c*dx - site.s*dz, site.s*dx + site.c*dz
end

local function inside(room, x, z)
    return x >= room.left and x <= room.right and z >= room.back and z <= room.front
end

-- The threshold is part of the flat. The hall and the path between the buildings stay public.
function Homes.at(x, z)
    for _, site in ipairs(buildings) do
        local u, v = localPoint(site, x, z)
        for _, flat in ipairs(site) do
            if inside(flat, u, v) then return flat end
        end
    end
end

local function within(site, player, spot, distance)
    local x, z = localPoint(site, player.x, player.z)
    return (x-spot.x)^2 + (z-spot.z)^2 <= distance^2
end

function Homes.atBell(flat, player)
    return (player.state.floor or 0) == 0 and within(flat.site, player, flat.door, 1.45)
        and not Homes.at(player.x, player.z)
end

function Homes.canSign(flat, player)
    if (player.state.floor or 0) ~= 0 then return false end
    local x, z = localPoint(flat.site, player.x, player.z)
    return inside(flat, x, z) or inside(flat.site.board, x, z) or Homes.atBell(flat, player)
end

return Homes
