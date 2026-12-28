local C = require("games.linden.scenery.traces.palette")
local Catch = require("games.linden.scenery.traces.models.fishery")
local Props = require("games.linden.scenery.corners.props")
local canvas, ice = {0x266673, 0xabe1d8, 0xcf563c}, 0xd7e2db

local function herring(k, x, z, tint)
    k:oval(x,1.121,z, 0.058,0.048,0.219,6,tint)
    k:oval(x,1.14,z+0.013, 0.048,0.036,0.187,5,0x53787c)
    k:tri(x-0.063,1.118,z-0.29, x,1.117,z-0.128, x+0.063,1.118,z-0.29,C.iron)
    k:oval(x+0.026,1.147,z+0.122, 0.016,0.016,0.016,4,C.coal)
end

-- Fish lie head to tail on chipped ice. The scale faces the customers.
local function trays(k, seed)
    for i = -1, 1 do
        local x = i*0.887+0.399
        k:box(x,1.012,0, 0.835,0.112,0.742,C.teal)
        k:box(x,1.063,0, 0.78,0.063,0.67,ice)
        if k.detail == 0 then
            local tint = (i+seed)%3 == 0 and 0xe6a681 or C.tin
            for j = -2, 2 do herring(k,x+j*0.145,j%2*0.053,tint) end
            k:box(x,1.136,0.332, 0.25,0.153,0.029,C.coal)
            k:box(x,1.152,0.35, 0.153,0.022,0.019,C.cream)
        end
    end
    if k.detail == 0 then Catch.fischwaage(k:at(-1.293,0.963,0)) end
end

return function(k, item)
    local paint = canvas[item.seed%#canvas+1]
    k:box(0,0.407,0, 3.667,0.958,0.916,C.oak)
    k:box(0,0.901,0, 3.779,0.124,1.038,C.wood)
    for s = -1, 1, 2 do k:post(s*1.751,0,0, 0.066,2.911,C.oak,0.058,5) end
    local n = k.detail == 2 and 5 or 11
    for i = 1, n do
        local x = (i-(n+1)/2)*4.05/n
        local shade = i%2 == 0 and C.cream or paint
        for s = -1, 1, 2 do
            local u, v = x-2.025/n, x+2.025/n
            k:tri(u,2.933,0, u,2.51,s, v,2.51,s,shade)
            k:tri(u,2.933,0, v,2.51,s, v,2.933,0,shade)
            k:tri(u,2.933,0, v,2.933,0, v,2.51,s,shade)
            k:tri(u,2.933,0, v,2.51,s, u,2.51,s,shade)
            k:box(x,2.42,s, 4.05/n,0.183,0.031,shade)
        end
    end
    if k.detail == 2 then return end
    k:box(0,2.241,0.07, 2.233,0.498,0.086,C.navy)
    k:box(0,0.479,0.469, 3.514,0.614,0.043,paint)
    for s = -1, 1, 2 do
        k:rod(s*0.917,2.396,0.074, s*0.917,2.894,0.074, 0.019,C.coal)
        k:box(0,0.483+s*0.263,0.494, 3.361,0.039,0.014,C.cream)
    end
    trays(k,item.seed)
    Props.stains(k,0,0.743,0.503,3.54,7,0x53695d)
end
