local Rows = require("games.linden.island.gardens.garages")
-- The garages for rent on Lindenholm. Seen from the street, u runs along the threshold and v goes out to the road. People
-- work the door from either side of the threshold and reach the shelves further inside. A car has one place in the middle.
local Boxes = {byId = {}}
local half, back, shelves = 2, -6.3, 2

local function add(row, house, n, door)
    local u = (n - 1) * Rows.pitch
    local yaw = math.rad(row.angle)
    local unit = {
        id = row.id .. "/" .. n, building = house, form = "Garage", category = "garage", area = 24, shelves = shelves,
        door = door, c = math.cos(yaw), s = math.sin(yaw), yaw = yaw,
        -- The number painted on the lintel. A garage that stands alone needs none.
        label = row.roofed > 1 and tostring(n) or nil,
    }
    unit.name = house.address .. (unit.label and " · " .. unit.label or "")
    unit.x, unit.z = row.x + u*unit.c, row.z - u*unit.s
    local x, z = Boxes.point(unit, 0, -3.25)
    -- A car in the bay looks out. Everybody who gets into it takes over its heading, which has to stay within half a turn.
    unit.bay = {x = x, z = z, yaw = (yaw + 2*math.pi) % (2*math.pi) - math.pi, width = 4, level = 0}
    house.units[#house.units + 1], Boxes.byId[unit.id] = unit, unit
end

function Boxes.point(unit, u, v)
    return unit.x + u*unit.c + v*unit.s, unit.z + v*unit.c - u*unit.s
end

function Boxes.locate(unit, x, z)
    local dx, dz = x - unit.x, z - unit.z
    return dx*unit.c - dz*unit.s, dx*unit.s + dz*unit.c
end

for _, row in ipairs(Rows.rows) do
    if row.id then
        local house = {id = row.id, address = row.address, x = row.x, z = row.z, units = {}}
        for n, door in pairs(row.doors) do add(row, house, n, door) end
        table.sort(house.units, function(a, b) return a.id < b.id end)
        Boxes[#Boxes + 1] = house
    end
end

-- Visit every garage.
function Boxes.each(visit)
    for _, house in ipairs(Boxes) do for _, unit in ipairs(house.units) do visit(unit) end end
end

-- Whether a point lies behind the door of a garage.
function Boxes.holds(unit, x, z)
    local u, v = Boxes.locate(unit, x, z)
    return math.abs(u) < half and v > back and v < -0.18
end

-- The garage around or right in front of somebody: whether they are inside, and whether they are deep enough inside to
-- reach the shelves instead of the door.
function Boxes.near(player)
    if player.z > 10000 or (player.state.floor or 0) ~= 0 then return end
    for _, house in ipairs(Boxes) do
        if math.abs(player.x - house.x) < 20 and math.abs(player.z - house.z) < 20 then
            for _, unit in ipairs(house.units) do
                local u, v = Boxes.locate(unit, player.x, player.z)
                if math.abs(u) < half and v > back and v < 2 then return unit, v < -0.18, v < -2.1 end
            end
        end
    end
end

return Boxes
