local Eaves = require("games.linden.klint.houses.eaves")
local top = require("games.linden.klint.rooftops")
local Sheds = require("games.linden.klint.rooftops.sheds")
local Masonry = require("games.linden.klint.houses.masonry")
local M = require("games.linden.scenery.materials")
local brick,iron = M.exterior(M.brick)+0x69382e,M.iron+0x343b3c

local function chimney(k, b)
    local x, z = -b.w/4, -b.d/4
    local y = b.h+14+b.seed%17
    local sides = k.detail == 0 and 24 or 10
    k:tube(x,b.h,z, x,y,z, 1.9,1.15,sides,brick)
    k:tube(x,y,z, x,y+1.1,z, 1.24,1.24,sides,iron)
    if k.detail > 1 then return end
    for i = 1, 3 do
        local h = b.h+(y-b.h)*i/4
        local r = 1.97-i*0.1875
        k:tube(x,h,z, x,h+0.24,z, r,r,sides,iron)
    end
    k:box(x,y+1.21,z, 0.19,0.24,0.19, 0x01e34330)
end

-- The free field behind the parapet, or on top of the storeys that step back. Each of those takes 2.7 metres per side.
local function field(b, y)
    local storeys = y > b.h+1 and math.floor((y-b.h)/3.8+0.5) or 0
    local inset = storeys > 0 and 5.4*storeys-0.1 or 1.5
    return {x=0,z=0,w=b.w-inset,d=b.d-inset}
end

return function(k, b, color)
    local y = Eaves.draw(k, b, color)
    if b.style == "mill" then
        if b.seed%3 ~= 0 then chimney(k, b) end
        return Sheds.draw(k, b, color, y)
    end
    top(k, field(b, y), y, b.style, b.seed, {wall=color,trim=Masonry.scheme(b).trim}, {b.board})
end
