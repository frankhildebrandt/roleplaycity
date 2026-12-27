local Props = require("games.linden.scenery.props")
local Furniture = {}
local iron, gold = 0x304346, 0xd7ae68

function Furniture.tree(g, x, z, detail, item)
    Props.tree(g, x, z, item.seed, detail)
end

function Furniture.bench(g, x, z, detail)
    if detail == 0 then return Props.bench(g, x, z) end
    g:box(x, 0.43, z, 2.56, 0.14, 0.72, 0xad7047)
    g:box(x, 0.75, z + 0.32, 2.56, 0.45, 0.08, 0xad7047)
    for s = -1, 1, 2 do g:box(x + s, 0.21, z, 0.12, 0.42, 0.6, iron) end
end

function Furniture.pot(g, x, z, detail, item)
    if detail > 0 then
        g:tube(x, 0, z, x, 0.7, z, 0.34, 0.5, 6, 0xbc6c50)
        g:oval(x, 0.97, z, 0.61, 0.48, 0.61, 6, 0x588250)
        return
    end
    Props.plant(g, x, 0, z, 1.28)
    local flower = item.seed % 2 == 0 and 0xf2bc59 or 0xd85b51
    for i = 1, 6 do
        local a = i * 2.4
        g:oval(x + 0.3 * math.cos(a), 1.12 + i % 2 * 0.09, z + 0.3 * math.sin(a), 0.12, 0.13, 0.12, 5, flower)
    end
end

function Furniture.lamp(g, x, z, detail)
    if detail == 0 then return Props.lamp(g, x, z) end
    g:box(x, 1.98, z, 0.15, 3.96, 0.15, iron)
    g:box(x, 4.27, z, 0.48, 0.62, 0.48, 0x18ffe3a2)
    g:tube(x, 4.57, z, x, 4.88, z, 0.44, 0, 5, iron)
end

function Furniture.banner(g, x, z, detail)
    Furniture.lamp(g, x, z, detail)
    local s = x < -5 and -1 or 1
    local u = x + s * 0.68
    local cloth = s == 1 and 0x256961 or 0xa4463b
    g:box(u, 3.66, z, 1.54, 0.075, 0.075, iron)
    g:box(u, 2.94, z, 0.98, 1.41, 0.04, cloth)
    g:box(u, 2.34, z, 0.98, 0.072, 0.065, gold)
    g:box(u, 3.03, z, 0.48, 0.48, 0.065, gold, 0, 0, math.pi / 4)
    if detail == 0 then
        g:box(u, 3.03, z, 0.31, 0.31, 0.09, cloth, 0, 0, math.pi / 4)
        g:oval(u + s * 0.76, 3.66, z, 0.106, 0.106, 0.106, 6, gold)
    end
end

return Furniture
