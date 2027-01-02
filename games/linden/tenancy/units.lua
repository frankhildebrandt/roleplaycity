-- Everything the city rents out: the flats of Klint, the garages of Lindenholm and the containers of the freight yard. All
-- of them have an id, an area, a category for the price and a building with an address.
local Access = require("games.linden.klint.homes.access")
local Boxes = require("games.linden.tenancy.boxes")
local Containers = require("games.linden.tenancy.containers")
local Spot = require("games.linden.tenancy.spot")
local Stock = require("games.linden.klint.homes.stock")
local Units = {stores = {}}
local byId = {}

for _, list in ipairs({Containers, Boxes}) do
    for _, house in ipairs(list) do
        Units.stores[#Units.stores + 1] = house
        for _, unit in ipairs(house.units) do byId[unit.id] = unit end
    end
end

function Units.get(id)
    if byId[id] then return byId[id] end
    Stock.all()
    return Stock.units[id]
end

function Units.name(unit)
    return unit.name or Spot.name(unit)
end

-- What somebody can look at and sign for right here.
function Units.at(world, player)
    return Boxes.near(player) or Containers.near(player) or Access.flat(world, player)
end

-- Where the map shows it.
function Units.spot(unit)
    return unit.x and unit or unit.building
end

return Units
