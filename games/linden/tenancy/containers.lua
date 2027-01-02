local Freight = require("games.linden.klint.freight")
local Loads = require("games.linden.klint.wear.loads")
-- The containers for rent: the closed ones on the ground along the truck lane of the freight yard. Their doors face the
-- lane, and nobody walks in. Both ends ask the same list.
local yard = {id = "cinder-yard", address = "Frachthof Cinder Works", x = -286.5, z = 11928, units = {}}
local Containers = {yard, reach = 1.5}
local column, half, shelves = -288, 3.05, 4

-- A container is named by its lot, its side of the lane and its place from north to south.
local function add(row, x, z, place)
    local west = x < 0
    local label = (row == 0 and "N" or "S") .. (west and "W" or "O") .. place
    yard.units[#yard.units + 1] = {
        id = yard.id .. "/" .. label:lower(), label = label, building = yard, form = "Container", category = "container",
        name = yard.address .. " · " .. label, area = 15, shelves = shelves,
        x = column + x + (west and half or -half), z = z, nx = west and 1 or -1,
    }
end

for row = 0, 1 do
    Freight.stacks(row, function(x, z, count, place)
        if x ~= -14 and not Loads.opening({x = x, z = z, count = count}) then add(row, x, Freight.middle(row) + z, place + 5) end
    end)
end

-- The container whose door somebody stands at, and how far away it is.
function Containers.near(player)
    if math.abs(player.x - yard.x) > 10 or math.abs(player.z - yard.z) > 50 or (player.state.floor or 0) ~= 0 then return end
    local nearest, found = Containers.reach, nil
    for _, unit in ipairs(yard.units) do
        local dx, dz = player.x - unit.x, player.z - unit.z
        local distance = math.sqrt(dx*dx + dz*dz)
        if distance <= nearest and dx * unit.nx > 0 then nearest, found = distance, unit end
    end
    return found, found and nearest
end

return Containers
