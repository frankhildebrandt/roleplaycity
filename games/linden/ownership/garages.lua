-- Every place that keeps private cars: the dealers hand over what they sold, the car parks of Berth also take
-- cars in. Towed cars wait at Hookline Recovery. A rented garage keeps the cars behind its door and has no counter.
local Actions = require("games.linden.economy.actions")
local Boxes = require("games.linden.tenancy.boxes")
local Dealers = require("games.linden.ownership.dealers")
local Lots = require("games.linden.berth.lots")
local Impound = require("games.linden.ownership.impound")
local Decks = require("games.linden.klint.parking.decks")
local Garages = {reach = 1.7}
local lists = {Dealers, Lots, {Impound}}

for _, list in ipairs(lists) do
    for _, place in ipairs(list) do
        assert(not Garages[place.id], place.id)
        Garages[place.id] = place
    end
end

Boxes.each(function(unit)
    Garages[unit.id] = {id = unit.id, name = unit.name, place = "Lindenholm", x = unit.x, z = unit.z, bays = {unit.bay}}
end)

-- The dealer or the car park at whose counter or machine somebody stands.
function Garages.at(player)
    local state = player.state
    if player.flight or Actions.busy(player) or state.sitting or state.depth or (state.floor or 0) ~= 0 then return end
    for _, list in ipairs(lists) do
        for _, place in ipairs(list) do
            if (player.x - place.x)^2 + (player.z - place.z)^2 <= Garages.reach^2 then return place end
        end
    end
end

-- The car park in one of whose bays a car stands, and whether it stands there properly, in either direction.
function Garages.bay(car)
    for _, lot in ipairs(Lots) do
        if (car.x - lot.x)^2 + (car.z - lot.z)^2 < 50^2 then
            local level = Decks.layer(car.x, car.y, car.z) or 0
            for _, bay in ipairs(lot.bays) do
                local dx, dz = car.x - bay.x, car.z - bay.z
                local c, s = math.cos(bay.yaw), math.sin(bay.yaw)
                local u, v = math.abs(dx*c - dz*s), math.abs(dx*s + dz*c)
                if level == bay.level and u < bay.width/2 and v < 2.6 then
                    return lot, u <= 0.75 and v <= 1.1 and math.abs(math.cos(car.yaw - bay.yaw)) >= 0.94
                end
            end
        end
    end
end

return Garages
