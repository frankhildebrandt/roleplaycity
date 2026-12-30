local Weather = require("games.linden.environment.weather")
local Cells = require("games.linden.environment.cells")
-- The weather cells that a picture shows, prepared for shaders/fronts.glsl.
local View = {most = 8}

local function append(numbers, cell, seconds)
    local rained = math.min(seconds, cell.stop)
    local x, z = Cells.place(cell, rained)
    local kind, strength = Weather.types[Cells.kinds[cell.kind]], Cells.strength(cell, seconds)
    for _, value in ipairs({x, z, cell.radius, rained - cell.born,
                            cell.vx, cell.vz, seconds - rained, kind[4] * cell.power,
                            kind[1] * strength, kind[2] * strength, kind[3] * strength, kind[5] * strength}) do
        numbers[#numbers + 1] = value
    end
end

-- The nearest cells, twelve numbers for each.
function View.fronts(climate, x, z)
    local near, numbers = {}, {}
    for _, cell in ipairs(climate.cells or {}) do
        local cx, cz = Cells.place(cell, math.min(climate.seconds, cell.stop))
        if climate.seconds > cell.born then
            near[#near + 1] = {cell = cell, gap = math.sqrt((cx - x)^2 + (cz - z)^2) - cell.radius}
        end
    end
    table.sort(near, function(a, b) return a.gap < b.gap end)
    for i = 1, math.min(#near, View.most) do append(numbers, near[i].cell, climate.seconds) end
    return numbers
end

return View
