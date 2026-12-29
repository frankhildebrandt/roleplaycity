local Materials = require("games.linden.scenery.materials")
local Joinery = require("games.linden.scenery.buildings.coastline.joinery")
local Signs = require("games.linden.scenery.buildings.coastline.signs")
local awning = require("games.linden.scenery.buildings.coastline.awning")
local displayGoods = require("games.linden.scenery.buildings.coastline.display")
local flowers = require("games.linden.scenery.buildings.coastline.flowers")
local cream, stone = Joinery.white, Joinery.stone
local stock = require("games.linden.scenery.buildings.coastline.stock")
local sill, header = 0.6, 3.048
local center, height = (sill+header)/2, header-sill
local Store = {}

local function display(k, p, left, right, first)
    local w, x, z = right-left, (left+right)/2, p.d/2
    local glass = (first and Materials.lit or Materials.glass) + 0x3f5e60 + (stock[k.b.name] or 0)
    local n = math.max(2, math.floor(w/1.14+0.5))
    if k.detail < 2 then
        awning(k, x, z, w+0.083, p.paint, p.form == "dormers" or p.form == "steps")
    end
    if k.detail > 0 then
        k:panel(x, center, z, w, height, glass)
        if k.detail >= 2 then return end
        k:panel(x, 0.594, z+0.105, w, 0.096, stone)
        k:panel(x, 2.403, z+0.124, w, 0.083, cream)
        for i = 1, n-1 do
            k:panel(x+(i/n-0.5)*w, 1.84, z+0.187, 0.084, 2.461, cream)
        end
        return
    end
    k:panel(x, 1.828, z+0.086, w, 2.466, glass)
    k:box(x, 0.266, z+0.134, w, 0.604, 0.129, p.paint)
    k:box(x, 0.594, z+0.158, w+0.017, 0.096, 0.269, stone)
    k:box(x, 2.403, z+0.125, w, 0.083, 0.14, cream)
    for i = 1, n do
        local u = x + ((i-0.5)/n-0.5)*w
        k:panel(u, 0.291, z+0.217, w/n-0.104, 0.332, stone)
        k:panel(u, 0.291, z+0.233, w/n-0.164, 0.274, p.paint)
        k:panel(u, 2.735, z+0.132, 0.041, 0.60, cream)
    end
    displayGoods(k, p, x, z, w, n, first)
    if not first and n >= 3 then
        flowers(k, x, 0.621, z, math.min(w*0.465, 1.53), p.paint)
    end
    for i = 1, n-1 do
        local u = x + (i/n-0.5)*w
        k:box(u, 1.84, z+0.138, 0.071, 2.461, 0.157, cream)
    end
end

local function post(k, x, z, paint)
    k:box(x, 1.596, z+0.113, 0.255, 3.304, 0.272, paint)
    k:box(x, 0.305, z+0.137, 0.334, 0.678, 0.339, stone)
    k:box(x, 3.025, z+0.158, 0.374, 0.178, 0.385, cream)
    k:panel(x, 1.831, z+0.263, 0.106, 2.056, stone)
end

-- Cut the two unequal panes directly into the painted wall beyond the nearest LOD.
local function band(face, p, entry, edge)
    local k, z = face.kit, face.offset
    face:fill(sill, p.paint)
    for s = -1, 1, 2 do
        k:panel(s*(edge+0.142), center, z, 0.284, height, p.paint)
    end
    k:panel(entry, center, z, 1.734, height, p.paint)
    face.bottom = header
    face:fill(3.88, p.paint)
end

-- The awnings and the lamp above the door use the same opening.
function Store.entrance(b, width)
    return (b.seed%3-1)*(width-5.5)*0.362
end

function Store.draw(face, p)
    local k, z = face.kit, face.offset
    local entry = Store.entrance(k.b, p.w)
    local edge = p.w/2-0.284
    display(k, p, -edge, entry-0.867, true)
    display(k, p, entry+0.867, edge, false)
    if k.detail > 0 then band(face, p, entry, edge) end
    if k.detail >= 2 then return end
    Joinery.door(k, entry, z, p.paint, true)
    if k.detail == 0 then
        for s = -1, 1, 2 do
            post(k, s*(edge+0.087), z, p.paint)
            post(k, entry+s*0.809, z, p.paint)
        end
    end
    k:panel(entry, 2.978, z+0.124, 1.376, 0.299, Materials.lit + 0x385865)
    Signs.draw(k, p)
end

return Store
