-- Local backdrop built from Lindenholm's own promenade furniture.
local Props = require("games.linden.scenery.props")
local facade = require("games.linden.scenery.facade")
local Quay = {
    fixtures = require("games.linden.scenery.clocks"),
    update = require("games.linden.placements.schiebetueren").display,
}

local function plaza(g)
    g:box(0, -0.105, 0, 48, 0.2, 48, 0xcac1ab)
    for z = -23, 23 do
        g:box(0, -0.004, z, 48, 0.002, 0.016, 0xae9986)
        for x = -23, 23, 2 do
            g:box(x + z % 2, -0.004, z - 0.5, 0.016, 0.002, 0.98, 0xb9a997)
        end
    end
    for _, x in ipairs({-10, 10}) do
        Props.tree(g, x * 1.52, 3.65, x + 12, 0)
        Props.lamp(g, x * 1.4, 7.7)
        Props.tree(g, x, -11.92, x + 13, 0)
    end
end

function Quay.tile(cell)
    local g = Geometry.new()
    if cell.i == 0 and cell.j == 0 then
        plaza(g)
    else
        g:box(0, -1.11, 0, 48, 0.12, 48, 0x034e9d9f)
        if cell.j ~= 0 then
            g:box(0, -0.62, -5, 48, 1.18, 24, 0xcabda6)
            for i = 1, 3 do
                local x = (i - 2) * 12.8
                g:box(x, 2.08, -5.5, 12.78, 4.24, 11.32, 0x376169)
                for j = -2, 2 do
                    for _, side in ipairs({-1, 1}) do
                        g:box(x + j * 2.46, 1.93, -5.5 + side * 5.71, 2, 2.7, 0.12, 0xeecf9e)
                        g:box(x + j * 2.46, 1.93, -5.5 + side * 5.81, 1.8, 2.5, 0.12, 0x455b67)
                    end
                end
                facade(g, {x = x, index = i}, cell, 1)
            end
        end
    end
    g:upload()
    return g
end

local function generate(cell, objects)
    cell.shops, cell.seats, cell.seed = {}, {}, cell.id + 4
    objects:populate(cell)
    if cell.i ~= 0 or cell.j ~= 0 then return end
    for _, side in ipairs({-1, 1}) do
        for _, z in ipairs({3.65, -11.92}) do
            local x = side * (z > 0 and 15.2 or 10)
            table.insert(cell.solids, {x = x, z = z, w = 1.9, d = 1.9, h = 2.4})
        end
        table.insert(cell.solids, {x = side * 14, z = 7.7, w = 0.38, d = 0.38, h = 4})
        table.insert(cell.solids, {x = side * 23.9, z = 0, w = 0.2, d = 48, h = 1})
        table.insert(cell.solids, {x = 0, z = side * 23.9, w = 48, d = 0.2, h = 1})
    end
end

function Quay.layout(objects)
    return {size = objects.size, clearance = 2.08, extent = 1, objects = objects,
            generate = function(cell) generate(cell, objects) end}
end

return Quay
