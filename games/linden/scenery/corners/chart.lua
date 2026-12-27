local coast = require("games.linden.island.atlas").coast
local sites = require("games.linden.island.corners.plan")
local ink, ochre, paper = 0x4a615b, 0x9b6b32, 0xceb997

local function point(place)
    return -0.29 + place.x/10600, 1.53 - (place.z+1530)/10600
end

-- A faded sounding chart on the back wall quietly connects the three locations.
return function(k)
    k:box(0.13,1.55,-3.51, 2.162,1.34,0.095,0x514333)
    k:box(0.13,1.55,-3.466, 2.033,1.214,0.047,0x84674b)
    k:box(-0.29,1.53,-3.437, 0.899,1.13,0.024,paper)
    k:box(0.661,1.72,-3.433, 0.734,0.434,0.033,0xb7af8e,0.073)
    k:box(0.593,1.22,-3.432, 0.55,0.358,0.029,0xd7c8a9,-0.061)
    if k.detail > 0 then return end
    local z = -3.412
    local x, y = point(coast[1])
    for i = 4, #coast, 4 do
        local a, b = point(coast[i % #coast + 1])
        local dx, dy = a-x, b-y
        k:box((x+a)/2,(y+b)/2,z, math.sqrt(dx*dx+dy*dy)+0.004,0.013,0.009,ink,math.atan2(dy,dx))
        x, y = a, b
    end
    for _, site in ipairs(sites) do
        local u, v = point(site)
        k:tube(u,v,z, u,v,z+0.033, 0.027,0.02,6,0xa73927)
    end
    for i = 1, 5 do
        k:box(0.368+0.103*i,1.706,z+0.011, 0.061,0.07+0.19*(i*0.61%1),0.009,ink,0.073)
        k:box(0.58,1.33-i*0.041,z+0.011, 0.45-i%3*0.059,0.017,0.009,ochre,-0.061)
    end
    for _, v in ipairs({1.352,1.885}) do k:box(0.61,v,z+0.031, 0.042,0.041,0.064,0x75392e) end
end
