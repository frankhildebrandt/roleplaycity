local Kit = require("games.linden.scenery.buildings.kit")
local Coastline = require("games.linden.scenery.buildings.coastline")
local Materials = require("games.linden.scenery.materials")
local Props = require("games.linden.scenery.props")
local Stage = {}

-- Fictional rows at the origin of a test mesh. No part of this fixture populates the island.
local function building(kind, seed, x, w, d, h, name)
    return {kind = kind, x = x, y = 0, z = -d/2, w = w, d = d, h = h, name = name, facing = 1, seed = seed}
end

Stage.shops = {
    building("frontage", 1, -15.65, 8.5, 11, 10.1, "Tinte & Tau"),
    building("frontage", 0, -6.4, 10, 10, 12.7, "Möwenpost"),
    building("frontage", 3, 5.3, 9.2, 12, 12.2, "Salzspeicher"),
    building("frontage", 2, 15.7, 11.6, 12, 10.8, "Teestube am Kai"),
}
Stage.shops[1].joinRight, Stage.shops[2].joinLeft = true, true
Stage.shops[3].joinRight, Stage.shops[4].joinLeft = true, true
Stage.homes = {
    building("captain", 1, -24.4, 13, 9, 8.5),
    building("captain", 0, -7.9, 12.5, 11, 8.9),
    building("captain", 2, 10.5, 16, 10.7, 8.35),
    building("captain", 3, 27.1, 13.2, 10, 8.1),
}

-- Rotate two complete terraces onto the Z axis. Each one faces the other across the lane.
Stage.lane = {}
local titles = {"Nordstern", "Buchhandlung West", "Tuch & Faden", "Inselkörbe",
                "Kleine Werft", "Strandgut", "Teekontor", "Reisekarten"}
for s = -1, 1, 2 do
    local edge = -19.65
    for i, width in ipairs({8.6, 9.3, 12.4, 9}) do
        local n = #Stage.lane+1
        local depth = 10+i%3
        local x = (s == 1 and -12 or 0)-s*depth/2
        local b = building("frontage", n+4, x, depth, width, 10.1+(i*3%5)*0.95, titles[n])
        b.facing, b.yaw, b.z = s, 90, -s*(edge+width/2)
        b.joinLeft, b.joinRight = i > 1, i < 4
        Stage.lane[n] = b
        edge = edge+width
    end
end

function Stage.draw(g, buildings, detail)
    for _, b in ipairs(buildings) do
        local draw = b.kind == "frontage" and Coastline.shop or Coastline.home
        draw(Kit.new(g, b, detail), b)
    end
end

function Stage.labels(fonts, cell)
    for _, b in ipairs(cell.buildings) do Coastline.label(fonts, b, cell.x+b.x, cell.z+b.z) end
end

function Stage.street(g, buildings)
    local shops = buildings == Stage.shops
    g:box(0, -0.238, 0, 1000, 0.39, 1000, Materials.grass+0x829c53)
    if buildings == Stage.lane then
        g:box(-6,-0.096,0, 20,0.192,59, 0x14d3c7b1)
        g:box(-6,0.002,0, 4.26,0.029,59, Materials.brick+0xaa7c63)
        for s = -1, 1, 2 do
            g:box(-6+s*2.15,0.023,0, 0.194,0.022,59, Materials.concrete+0x9e8d75)
            Props.tree(g, -6+s*3.48, 21.3, 38+s, 0)
            Props.lamp(g, -6+s*2.895, 9.04+s*3)
            Props.bench(g, -6+s*3.225, 15.21)
            Props.plant(g, -6+s*4.974, 0, -0.711+s*4.67, 1.04)
        end
        for i = -2, 2 do Props.tree(g, -6+4.84*i, 33+3*(i%3), 34+i, 0) end
    elseif shops then
        g:box(0,-0.128,-5.6, 98,0.256,19.5, 0x14cfbfa7)
        g:box(0,-0.082,4.192, 98,0.179,0.227, Materials.concrete+0xe2d6c3)
        g:box(0,-0.111,7.618, 98,0.161,6.675, 0x145e6263)
        for _, u in ipairs({-21.62, 22.77}) do Props.tree(g, u, 2.9, 93, 0) end
        Props.lamp(g, -18.76, 3.49)
        Props.lamp(g, 19.37, 3.49)
        Props.bench(g, -14.65, 3.161)
        Props.table(g, 13.11, 2.336, 0x965045)
        Props.plant(g, -2.15, 0, 0.317, 0.858)
        Props.plant(g, 1.49, 0, 0.427, 0.73)
        Props.tree(g, -3.496, -34.249, 86, 0)
    else
        g:box(0,-0.114,7.55, 392,0.17,5.61, Materials.gravel+0xbba783)
        for _, b in ipairs(buildings) do
            g:box(b.x,-0.066,1.99, 1.695,0.126,5.68, Materials.brick+0xaa7860)
            for s = -1, 1, 2 do
                local x = b.x+s*(b.w/4+0.548)
                g:box(x,0.212,3.988, b.w/2-1.11,0.517,0.586, Materials.leaves+0x557135)
                g:box(b.x+s*1.04,0.277,3.947, 0.236,0.685,0.693, Materials.brick+0xb16f56)
            end
        end
        for _, x in ipairs({-33, -16.12, 0.39, 19.55, 36.2}) do Props.tree(g, x, -4.92, 63, 0) end
        for i = 1, 8 do Props.tree(g, 33+i*6.37, 11.95+i%2, 13+i, 0) end
    end
end

return Stage
