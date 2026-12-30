local Buildings = require("games.linden.scenery.buildings")
local Chassis = require("games.linden.vehicles.chassis")
local Exhaust = require("games.linden.scenery.wake.exhaust")
local slope = require("games.linden.vehicles.slope")
local Sources = {limit = 8, chimney = 55, pipe = 30}

local function away2(eye, x, y, z)
    return (x - eye.x)^2 + (y - eye.y)^2 + (z - eye.z)^2
end

-- A column of hot air starts at a place, leads along a vector and widens on its way.
local function add(list, eye, reach, x, y, z, dx, dy, dz, width, power)
    local distance = math.sqrt(away2(eye, x, y, z))
    if distance >= reach then return end
    list[#list + 1] = {x, y, z, dx, dy, dz, width, power * math.min(1, 3 * (1 - distance / reach)), distance = distance}
end

-- The mouths of all chimneys with a fire below them. They only change with the loaded tiles.
function Sources.chimneys(tiles)
    local list = {}
    for _, tile in pairs(tiles) do
        for _, b in ipairs(tile.cell.buildings or {}) do
            local x, y, z = Buildings.flue(b)
            if x and Buildings.heated(b) then list[#list + 1] = {x = tile.cell.x + x, y = y, z = tile.cell.z + z} end
        end
    end
    return list
end

-- Eight numbers for each of the nearest columns. Those closer to the camera than its owner stay out of the picture of
-- the owner, who keeps a calm outline.
function Sources.near(chimneys, fleet, eye, clear, power)
    local list = {}
    for _, at in ipairs(chimneys) do add(list, eye, Sources.chimney, at.x, at.y, at.z, -0.9, 2.6, 0.26, 0.55, power) end
    for _, car in pairs(fleet and fleet.list or {}) do
        if (car.x - eye.x)^2 + (car.z - eye.z)^2 < Sources.pipe^2 and Exhaust.running(car) then
            local x, y, z = Exhaust.mouth(car, slope(fleet, car))
            local thinned = power * math.max(0, 1 - math.abs(car.speed) / 9)
            if thinned > 0 then
                add(list, eye, Sources.pipe, x, y, z, 0.55 * math.sin(car.yaw), 0.75, 0.55 * math.cos(car.yaw), 0.16, thinned)
            end
        end
    end
    table.sort(list, function(a, b) return a.distance < b.distance end)
    local numbers = {}
    for _, column in ipairs(list) do
        if #numbers == 8 * Sources.limit then break end
        if column.distance > clear then for i = 1, 8 do numbers[#numbers + 1] = column[i] end end
    end
    return numbers
end

return Sources
