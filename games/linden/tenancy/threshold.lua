local Kinds = require("games.linden.klint.homes.kinds")
local Levels = require("games.linden.levels")
local Spot = require("games.linden.tenancy.spot")
local Storeys = require("games.linden.klint.homes.storeys")
-- Whoever left the game in a flat that somebody else rents by now comes back in front of its door.
local depths, sides = {.7, .9, 1.1, .5, 1.4, 1.8, 2.3, 2.8}, {0, .4, -.4, .8, -.8, 1.2, -1.2, 1.8, -1.8}

local function entrance(world, unit)
    for _, door in ipairs(Storeys.get(world.objects, unit.building, unit.level).doors) do
        if door.unit == unit and door.closer then return door end
    end
end

-- A place that is no flat: a common hallway or the street.
local function common(x, z, floor)
    local space = Spot.space(x, z, floor)
    if not space then return floor == 0 end
    return not space.unit and Kinds[space.kind].common == true and space.kind ~= "lift"
end

-- Visit the places outside of a door, the closest first.
local function outside(door, visit)
    local side = door.swing > 0 and -1 or 1
    for _, depth in ipairs(depths) do
        for _, along in ipairs(sides) do
            local x = door.x + side*depth*door.sin + along*door.cos
            local z = door.z + side*depth*door.cos - along*door.sin
            if common(x, z, door.floor) and visit(x, z) then return x, z end
        end
    end
end

-- Hallways are narrow. If everything is taken, standing inside of each other is better than behind somebody's door.
local function find(sim, player, door)
    local world, radius = sim.world, sim.game.radius
    local view = Levels.view(world, door.floor)
    local function clear(x, z)
        return not view:blocked(x, z, radius)
            and not (door.floor == 0 and world.vehicles and world.vehicles:blocked(x, z, radius))
    end
    local function vacant(x, z)
        return clear(x, z) and not world.occupants:occupied(player, x, z, view:height(x, z), radius)
    end
    local x, z = outside(door, vacant)
    if not x then x, z = outside(door, clear) end
    return x, z
end

-- Returns whether the player had to move.
return function(sim, player)
    local world, state = sim.world, player.state
    local unit, outdoor = Spot.inside(player)
    local lease = unit and world.leases.units[unit.id]
    if not lease or outdoor and (state.floor or 0) == 0 or world.leases.opens(lease, player) then return false end
    local door = entrance(world, unit)
    local x, z = find(sim, player, door)
    if not x then return false end
    player.standing, player.seatObject, state.sitting, state.bed = nil, nil, false, nil
    player.x, player.z, state.floor = x, z, door.floor
    sim.interest:update(player)
    world.occupants:update(player)
    return true
end
