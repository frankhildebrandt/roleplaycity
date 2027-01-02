-- The doors of the rented garages. A free garage stands open. In a rented one the door is its lock: down means locked.
-- A raised door is a replicated switch, so the collider and the picture follow from `world.open`.
local Boxes = require("games.linden.tenancy.boxes")
local Shutters = {}

function Shutters.follow(world, unit)
    local lease = world.leases.units[unit.id]
    world.open[unit.door] = not (lease and lease.locked) or nil
end

-- Whether the door of a garage is up, as the phone knows it for the whole city. It also holds for doors far away.
function Shutters.raised(world, unit)
    return not world.homes or world.homes.city[unit.id] ~= "locked"
end

-- A server starts with the rented garages shut, because their cars wait behind the door.
function Shutters.prepare(world)
    Boxes.each(function(unit)
        local lease = world.leases.units[unit.id]
        if lease then lease.locked = true end
        Shutters.follow(world, unit)
    end)
end

-- The garage whose door somebody can work, and whether they stand inside. Hands in cuffs only find the way out.
function Shutters.near(player)
    local s = player.state
    if player.flight or s.car or s.ragdoll or s.bed or s.sitting or s.lift or s.carry then return end
    local unit, inside, deep = Boxes.near(player)
    if unit and not deep and (inside or not s.cuffs) then return unit, inside end
end

-- Whether a car without a plate of its own stands in a garage. It belongs to the public, a job or a rental, and nobody may
-- take it away from them by closing the door.
function Shutters.public(world, unit)
    for _, car in pairs(world.vehicles and world.vehicles.list or {}) do
        if not car.plate and Boxes.holds(unit, car.x, car.z) then return true end
    end
    return false
end

-- Whether nobody and nothing stands or lies on the threshold.
function Shutters.clear(world, unit, players)
    for _, player in pairs(players) do
        local u, v = Boxes.locate(unit, player.x, player.z)
        local reach = (player.state.ragdoll or player.state.bed) and 0.95 or 0.42
        if (player.state.floor or 0) == 0 and math.abs(u) < 1.9 + reach and math.abs(v + 0.18) < reach then return false end
    end
    -- The circles overlap, so nothing narrow fits between them.
    for i = -12, 12 do
        local u = i*0.15
        local x, z = Boxes.point(unit, u, -0.18)
        if world:blocked(x, z, 0.1) or world.vehicles and world.vehicles:blocked(x, z, 0.1) then return false end
    end
    return true
end

return Shutters
