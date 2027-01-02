-- Counts the triangles of every quarter of Klint on each level, and what a flight 45 metres above its middle shows.
local Klint = require("games.linden.klint.city")
local Plan = require("games.linden.klint.plan")
local world = require("engine.world").new(require("games.linden").layout)
local close, middle, reach = 50*1.75, 105*1.75, 4*48
local quarters, names = {}, {}

local function triangles(cell, detail)
    local g = Geometry.new()
    Klint.draw(g, cell, detail)
    return g:triangles()
end

world.grid:visit(Plan.bounds.left, Plan.bounds.top, Plan.bounds.right, Plan.bounds.bottom, function(cell)
    if not cell.klint then return end
    local name = Plan.district(cell.x, cell.z)
    local quarter = quarters[name]
    if not quarter then
        quarter = {cells={}, sum={0,0,0,0}, x=0, z=0}
        quarters[name], names[#names+1] = quarter, name
    end
    local count = {x=cell.x, z=cell.z}
    for detail = 0, 3 do
        count[detail+1] = triangles(cell, detail)
        quarter.sum[detail+1] = quarter.sum[detail+1]+count[detail+1]
    end
    quarter.cells[#quarter.cells+1] = count
    quarter.x, quarter.z = quarter.x+cell.x, quarter.z+cell.z
end)

local function level(distance)
    return distance < close and 1 or distance < middle and 2 or distance <= reach and 3 or 4
end

-- The graphics level "Hoch" decides which mesh of each cell a flight over this quarter draws.
local function flight(quarter)
    local x, z = quarter.x/#quarter.cells, quarter.z/#quarter.cells
    local sum = {0,0,0,0}
    for _, name in ipairs(names) do
        for _, cell in ipairs(quarters[name].cells) do
            local n = level(math.max(math.abs(cell.x-x), math.abs(cell.z-z)))
            sum[n] = sum[n]+cell[n]
        end
    end
    return sum
end

table.sort(names)
local total = {0,0,0,0}
for _, name in ipairs(names) do
    local all, seen = quarters[name].sum, flight(quarters[name])
    for i = 1, 4 do total[i] = total[i]+all[i] end
    print(("%-16s LOD 0-3 %8d %8d %8d %8d | 45 m %8d %8d %8d %8d = %8d"):format(name, all[1], all[2], all[3], all[4],
        seen[1], seen[2], seen[3], seen[4], seen[1]+seen[2]+seen[3]+seen[4]))
end
print(("%-16s LOD 0-3 %8d %8d %8d %8d"):format("Klint", unpack(total)))
