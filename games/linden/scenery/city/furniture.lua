local Props = require("games.linden.scenery.props")
local Materials = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.city.frame")
local Lanterns = require("games.linden.scenery.city.lanterns")
local Furniture = {}
local origin = {x = 0, z = 0}
local iron, gold = 0x304346, 0xd7ae68

function Furniture.tree(g, x, z, detail, item)
    Props.tree(g, x, z, item.seed, detail)
end

function Furniture.pot(g, x, z, detail, item)
    Props.plant(g, x, 0, z, 1.28, item.seed, detail)
end

function Furniture.lamp(g, x, z, detail, item)
    local site = {x = x, y = 0, z = z, yaw = item.yaw}
    Lanterns.draw(Frame.new(g, origin, site, detail), item)
end

function Furniture.banner(g, x, z, detail, item)
    Furniture.lamp(g, x, z, detail, item)
    local s = item.x < -5 and -1 or 1
    local u = x + s * 0.68
    local cloth = s == 1 and 0x256961 or 0xa4463b
    if detail == 0 then
        g:tube(x-s*0.09, 3.66, z, u+s*0.76, 3.66, z, 0.051, 0.037, 6, Materials.iron+iron)
    else
        g:box(u, 3.66, z, 1.54, 0.075, 0.075, iron)
    end
    local first = g:vertexCount()
    g:box(u, 2.94, z, 0.98, 1.41, 0.04, cloth)
    g:box(u, 2.34, z, 0.98, 0.072, 0.065, gold)
    g:box(u, 3.03, z, 0.48, 0.48, 0.065, gold, 0, 0, math.pi / 4)
    if detail == 0 then
        g:box(u, 3.03, z, 0.31, 0.31, 0.09, cloth, 0, 0, math.pi / 4)
    end
    g:sheet(first, 3.64, 0)
    if detail == 0 then g:oval(u + s * 0.76, 3.66, z, 0.106, 0.106, 0.106, 6, gold) end
end

return Furniture
