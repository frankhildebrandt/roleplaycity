local Joinery = require("games.linden.scenery.buildings.coastline.joinery")
local stock = require("games.linden.scenery.buildings.coastline.stock")
local goods = require("games.linden.scenery.buildings.coastline.goods")
local stores = require("games.linden.brands.stores")
local cream, stone = Joinery.white, Joinery.stone
local covers = {0xba6550, 0x658882, 0xe7b361, 0x9ca9a2, 0xbc8654, 0x365660}

-- Layer a few goods between the dark pane and the glazing bars. Keep the centre clear.
local function cutter(k, x, z, w, paint)
    local y = 0.885
    k:tri(x-w*0.5,y,z, x+w*0.31,y-0.17,z, x+w*0.5,y,z, paint)
    k:tri(x-w*0.5,y,z, x-w*0.37,y-0.17,z, x+w*0.31,y-0.17,z, paint)
    k:panel(x, y-0.038, z+0.013, w*0.846, 0.027, stone)
    k:panel(x-0.039,y+0.366,z+0.012, 0.026,0.75, stone)
    k:tri(x-0.075,y+0.066,z, x-0.075,y+0.642,z, x-w*0.42,y+0.066,z, 0xe9a353)
    k:tri(x,y+0.079,z, x+w*0.38,y+0.079,z, x,y+0.73,z, cream)
end

local function parcel(k, x, y, z, width, color)
    local h = width*0.581
    k:panel(x, y+h/2, z, width, h, color)
    k:panel(x, y+h*0.677, z+0.013, width, 0.032, cream)
    k:panel(x-width*0.095, y+h/2, z+0.026, 0.036, h, stone)
end

local function books(k, x, z, w)
    local n = math.floor(w*6.2)
    for i = 1, n do
        local u = x+w*((i-0.5)/n-0.5)
        local h = 0.223+((i*3+k.b.seed)%7)*0.036
        k:panel(u, 0.722+h/2, z, w/n-0.012, h, covers[(i+k.b.seed)%#covers+1])
        k:panel(u, 0.66+h, z+0.019, w/n-0.041, 0.027, stone)
    end
end

local function lamp(k, x, z, color)
    k:panel(x, 2.2125, z, 0.026, 0.375, k.iron)
    k:tri(x-0.217,1.839,z, x+0.217,1.839,z, x+0.09,2.025,z, color)
    k:tri(x-0.217,1.839,z, x+0.09,2.025,z, x-0.09,2.025,z, color)
    k:panel(x, 1.818, z+0.019, 0.348, 0.036, 0x18ffdb9c)
end

return function(k, p, x, z, width, count, left)
    local bay = width/count
    local pick = (k.b.seed + (left and 0 or 2))%4
    local w = math.min(1.04, bay-0.205)
    local center = x + (left and 1 or -1)*(width-bay)/2
    k:box(x, 0.678, z+0.102, width-0.117, 0.068, 0.144, 0x936444)
    local brand, kind = stores[k.b.name], stock[k.b.name]
    local item = goods[kind]
    if item then
        item(k, center, z+0.121, w, brand and brand.accent or stone)
    elseif kind == 10 then
        books(k, center, z+0.121, w)
    elseif kind == 14 or (not kind and pick == 0) then
        cutter(k, center, z+0.125, w, p.paint)
    else
        local color = covers[(k.b.seed+1)%#covers+1]
        parcel(k, center-w*0.179, 0.713, z+0.109, w*0.57, color)
        parcel(k, center+w*0.264, 0.713, z+0.148, w*0.414, 0x9a6344)
    end
    lamp(k, 2*x-center, z+0.123, pick%2 == 0 and 0xdba858 or 0xd6c6a9)
    if kind == 10 and count > 2 then books(k, 2*x-center, z+0.121, w*0.79) end
end
