-- Where somebody is in terms of flats. Both ends ask the same plans, so no storey has to be built for it.
local Boxes = require("games.linden.tenancy.boxes")
local Kinds = require("games.linden.klint.homes.kinds")
local Plan = require("games.linden.klint.homes.plan")
local Stock = require("games.linden.klint.homes.stock")
local Spot = {}

-- The space of a house below this point of a storey, or nothing on the street.
function Spot.space(x, z, floor)
    if z < 10000 then return end
    local b, u, v = Stock.at(x, z)
    local plan = b and b.plans[floor]
    return plan and Plan.at(plan, u, v)
end

-- The flat somebody is in, and whether they stand on its balcony or in its garden.
function Spot.inside(player)
    local space = Spot.space(player.x, player.z, player.state.floor or 0)
    if space and space.unit then return space.unit, Kinds[space.kind].outdoor == true end
end

-- The contract under which somebody is in a flat or behind the closed door of a garage. An open garage lets everybody in.
function Spot.lease(world, player)
    local box, within = Boxes.near(player)
    local unit = within and box or Spot.inside(player)
    local lease = unit and world.leases.units[unit.id]
    return lease and (lease.locked or not within) and lease or nil
end

function Spot.name(unit)
    return unit.building.address .. " · " .. unit.label
end

return Spot
