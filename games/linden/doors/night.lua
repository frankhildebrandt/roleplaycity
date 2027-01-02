-- Both pharmacies lock their doors for the night and sell through a hatch in the facade instead. Whoever is inside can
-- always leave. The replicated lock of the front door tells both ends whether the hatch is open, so staff who unlock the
-- door at night open the shop as well.
local Breach = require("games.linden.doors.breach")
local targets = require("games.linden.island.atlas").targets
local Night = {from = 22, till = 6}

-- "doors" lists the thresholds, the front door first, and "inner" a spot in the sales room. The normal of a hatch points
-- to the street. All of it is in metres on the island.
local function shop(id, name, origin, inner, doors, hatch)
    Night[#Night + 1] = {id = id, name = name, inner = inner, doors = doors, hatch = hatch, origin = origin}
end

local house, corner = targets.lindwurm.house, targets.lindwurm.origin
shop("lindwurm", "Lindwurm-Apotheke", corner, {x = house.x + 3, z = house.z + 3},
    {{x = house.x + 8.294, z = house.z + 1.706}, {x = house.x - 7.26, z = house.z + 10.25}},
    {x = house.x + 10, z = house.z + 8.69, nx = 1, nz = 0, yaw = math.pi / 2, style = "glass",
     label = "Nachtklappe an der Marktgasse", hint = "Nachtklappe in der Marktgasse"})

local drugs = targets.tansy.origin
shop("tansy", "Tansy Drugs", drugs, {x = drugs.x, z = drugs.z - 4}, {{x = drugs.x, z = drugs.z}},
    {x = drugs.x - 6.85, z = drugs.z + 0.08, nx = 0, nz = 1, yaw = 0, style = "plum",
     label = "Nachtklappe links im Schaufenster", hint = "Nachtklappe links im Schaufenster"})

function Night.is(stamp)
    local hour = stamp / 3600 % 24
    return hour >= Night.from or hour < Night.till
end

-- Both ends prepare the same doors. Only the distance to the threshold tells which ones belong to a shop.
local function find(world, spot)
    local found, nearest = nil, 0.5
    local function visit(door)
        local distance = math.sqrt((door.x - spot.x)^2 + (door.z - spot.z)^2)
        if (door.floor or 0) == 0 and distance < nearest then found, nearest = door, distance end
    end
    for _, door in pairs(world.objects.entrances or {}) do visit(door) end
    for _, door in ipairs(world.objects.klintDoors or {}) do visit(door) end
    return found
end

local function doors(world, shop)
    world.nightDoors = world.nightDoors or {}
    local list = world.nightDoors[shop.id]
    if not list and world.objects then
        list = {}
        for i, spot in ipairs(shop.doors) do list[i] = find(world, spot) end
        world.nightDoors[shop.id] = list
    end
    return list or {}
end

function Night.closed(world, shop)
    local front = doors(world, shop)[1]
    return front ~= nil and front.lockId ~= nil and world.open[front.lockId] == true
end

local function side(door, point)
    return door.sin * (point.x - door.x) + door.cos * (point.z - door.z)
end

-- A door that the night has locked. The exit on its inner side keeps working, unless the police sealed the door.
function Night.keeps(world, door)
    return world.nightly ~= nil and world.nightly[door.id] ~= nil and world.open[door.lockId] == true
        and not Breach.broken(world, door)
end

function Night.leaves(world, door, player)
    local shop = Night.keeps(world, door) and world.nightly[door.id]
    return shop and side(door, player) * side(door, shop.inner) > 0 or false
end

-- Lock or unlock once at the turn of the hour. "shut" closes an open door and refuses while somebody stands in it.
-- A broken door has no lock until somebody repairs it, and a seal outlasts the night.
function Night.step(world, shut)
    if not world.environment then return end
    local night = Night.is(world.environment.stamp)
    world.nightly = world.nightly or {}
    for _, shop in ipairs(Night) do
        for _, door in ipairs(doors(world, shop)) do
            if night and not world.nightly[door.id] then
                if not Breach.broken(world, door) and shut(door) then world.nightly[door.id], world.open[door.lockId] = shop, true end
            elseif not night and world.nightly[door.id] then
                world.nightly[door.id] = nil
                if not Breach.broken(world, door) then world.open[door.lockId] = nil end
            end
        end
    end
end

-- The shop whose locked door somebody outside is standing at.
function Night.at(world, player)
    local state = player.state
    if (state.floor or 0) ~= 0 or state.car or state.ragdoll then return end
    for _, shop in ipairs(Night) do
        if math.abs(shop.origin.x - player.x) < 4 and math.abs(shop.origin.z - player.z) < 4 and Night.closed(world, shop) then
            local door = doors(world, shop)[1]
            local dx, dz = player.x - door.x, player.z - door.z
            if dx*dx + dz*dz < 2.2^2 and side(door, player) * side(door, shop.inner) < 0 then return shop end
        end
    end
end

return Night
