-- A standalone test quay using the game's own boats, flags, pier and bollards.
local Frame = require("games.linden.scenery.coast.frame")
local boat = require("games.linden.scenery.coast.boat")
local Pier = require("games.linden.scenery.coast.pier")
local Quay = require("games.linden.scenery.coast.quay")
local Buildings = require("games.linden.scenery.buildings")
local dock = {}
local front, rear = 14.6, -19.2
local middle, length = (front + rear) / 2, front - rear

function dock.populate(cell)
    for _, s in ipairs({-1, 1}) do
        table.insert(cell.solids, {x = s * 9.17, z = middle, w = 0.87, d = length + 1.8, h = 0.83})
        table.insert(cell.solids, {x = 0, z = middle + s * length / 2, w = 19, d = 0.94, h = 0.83})
    end
end

function dock.tile(cell)
    local g = Geometry.new()
    local function draw(fn, x, y, z, yaw, color)
        local site = {x = x, y = y, z = z, yaw = yaw, color = color}
        fn(Frame.new(g, cell, site, 0), site)
    end
    g:box(0, -1.23, 0, 490, 0.16, 490, 0x0643778a)
    g:box(0, -1.1, -56, 167, 2.2, 24, 0x5d6576)
    for i = -7, 7 do
        Buildings.draw(g, {x = i*10.4, y = 0, z = -51-(i%3)*1.5, kind = "house",
            w = 9.65, h = 7.7 + (i*37)%5, d = 10, facing = 1, seed = i+10}, 1)
    end
    g:oval(53, -1.45, -19, 17, 2.15, 11, 12, 0x665962)
    Buildings.draw(g, {x = 53, y = 0.6, z = -19, kind = "lighthouse",
        w = 6.1, h = 18, d = 6.1, facing = 1}, 1)
    g:box(0, -0.85, middle, 18.8, 1.63, length + 0.8, 0x5c5361)
    local stone = {0xbc9b87, 0xa48980, 0xae9386, 0xb69b92, 0xb49b88}
    for i = -10, 9 do
        for j = math.floor(rear / 0.46), math.ceil(front / 0.46) - 1 do
            local x = (i + 0.25 + 0.5 * (j % 2)) * 0.92
            g:box(x, -0.03, (j + 0.5) * 0.46, 0.912, 0.06, 0.453, stone[(i * 13 + j * 7) % #stone + 1])
        end
    end
    for _, s in ipairs({-1, 1}) do
        local edge = middle + s * length / 2
        g:box(s * 9.13, -0.046, middle, 0.61, 0.162, length + 0.6, 0xd5b697)
        g:box(0, -0.046, edge, 18.94, 0.162, 0.61, 0xd5b697)
        g:box(s * 9.13, 0.39, middle, 0.05, 0.051, length - 1.2, 0x384353)
        for i = -4, 3 do draw(Quay.bollard, s * 9.13, 0, i * 4.65, 0) end
        for i = -2, 2 do draw(Quay.bollard, i * 3, 0, edge, 0) end
    end
    draw(boat, -12.56, -1.14, -2.77, 0, 0xbd4936)
    draw(boat, 12.63, -1.14, 4.28, math.pi, 0x217177)
    draw(boat, 17.45, -1.14, 21, -math.pi/2, 0xe9a33e)
    draw(Pier.deck, -17.8, -1.34, 3.84, 0, 0x237f80)
    draw(Quay.flag, 9.11, 0, -7.3, 0, 0xdb6649)
    g:upload()
    return g
end

return dock
