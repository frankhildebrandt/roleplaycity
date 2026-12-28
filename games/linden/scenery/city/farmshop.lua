local Wares = require("games.linden.scenery.city.wares")
local C = require("games.linden.scenery.traces.palette")
local face = require("games.linden.scenery.traces.paint").face
local paints = {loaves = 0x7c3832, orchard = 0x225b4c, honey = 0xbf7a28, pottery = 0x33667a}

local function jars(k)
    for i = -3, 3 do
        local x = i*0.244
        local h = i%2 == 0 and 0.257 or 0.227
        k:post(x,0.939,0.206, 0.094,h,i%2 == 0 and 0xc36d28 or 0xe9a531)
        k:post(x,0.931+h,0.206, 0.092,0.046,C.navy)
        face(k,x,1.083,0.304, 0.122,0.086,C.cream)
        face(k,x,1.083,0.307, 0.044,0.044,C.ochre,45)
        k:post(x,0.939,-0.037, 0.097,0.286,C.ochre)
        k:post(x,1.221,-0.037, 0.095,0.046,C.navy)
    end
end

local function pottery(k)
    for i = -2, 2 do
        local x, tint = i*0.341, i%2 == 0 and C.teal or C.clay
        k:post(x,0.939,0, 0.093,0.173,tint,0.148)
        k:post(x,1.11,0, 0.147,0.126,tint,0.071)
        k:post(x,1.226,0, 0.079,0.017,C.cream)
        k:post(x,1.24,0, 0.062,0.007,C.coal)
        k:post(x,0.939,0.255, 0.067,0.094,C.clay,0.081)
        k:post(x,1.033,0.255, 0.07,0.006,C.oak)
    end
end

-- Farm stands use long trestle legs to follow the gradient of the village roads.
return function(k, item)
    local paint = paints[item.kind]
    for s = -1, 1, 2 do
        k:box(s*0.864,0.33,0, 0.138,1.122,0.732,C.oak)
        k:box(s*0.951,1.397,0.34, 0.084,1.443,0.084,C.wood)
    end
    k:box(0,0.876,0, 2.062,0.126,0.892,C.wood)
    k:box(0,0.624,0.333, 1.957,0.324,0.125,paint)
    k:box(0,1.963,0.335, 2.093,0.32,0.137,paint)
    k:box(0,2.184,0.294, 2.209,0.119,0.432,C.oak)
    if k.detail > 1 then return end
    for s = -1, 1, 2 do
        k:box(s*0.911,1.964,0.412, 0.053,0.052,0.048,C.ochre)
        k:box(0,0.624+s*0.114,0.392, 1.848,0.021,0.019,C.cream)
    end
    if item.kind == "loaves" or item.kind == "orchard" then
        local draw = item.kind == "loaves" and Wares.bread or Wares.fruit
        draw(k,-0.477,0,k.detail,1)
        draw(k,0.477,0,k.detail,2)
    elseif k.detail > 0 then
        k:box(0,1.039,0, 1.663,0.207,0.461,paint)
    elseif item.kind == "honey" then
        jars(k)
    else
        pottery(k)
    end
end
