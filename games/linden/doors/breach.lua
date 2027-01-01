-- Doors that somebody broke open. The damage is a replicated number of its own beside the lock: a broken door hangs ajar
-- and opens for everybody. With the lock as well it is the door that the police closed and sealed afterwards.
local Access = require("games.linden.klint.kcpd.access")
local Weapons = require("games.linden.combat.weapons")
local Breach = {offset = 200000000, seconds = 12, rest = 0.25}

function Breach.broken(world, door)
    return door.brokenId ~= nil and world.open[door.brokenId] == true
end

function Breach.sealed(world, door)
    return Breach.broken(world, door) and world.open[door.lockId] == true
end

-- How far the leaf of a closed door stands open, on its hinge or in its rail.
function Breach.gap(world, door)
    return Breach.broken(world, door) and not world.open[door.lockId] and Breach.rest or 0
end

-- The locked door in front of somebody with a crowbar in both hands.
function Breach.at(world, player)
    if player.state.weapon ~= Weapons.crowbar.index then return end
    local door = Access.door(world, player)
    return door and world.open[door.lockId] and door or nil
end

-- The broken door in front of somebody, sealed or not.
function Breach.near(world, player)
    local door = Access.door(world, player)
    return door and Breach.broken(world, door) and door or nil
end

return Breach
