local M = require("games.linden.scenery.materials")
-- The largest plot of The Breakers lies at the south-eastern end of the peninsula, where Breaker Street meets Net Loft Road.
-- House and garden share these measures. Garden coordinates start at the middle of the rear wall: U runs east, V towards the sea.
local Site = {
    address = "15 Net Loft Road",
    x = 1150.5, z = 12802, w = 24, d = 16, entry = 11.6,
    drive = {x=-7,w=9.3,stone=M.concrete+0xb9b0a1},
    garden = {u=1.5,v=13.6,w=37,d=27},
    -- Water, floor and the run of each of the four steps at the western end.
    pool = {u1=-11,u2=1,v1=7.9,v2=12.5,water=0.05,floor=-1.1,tread=0.4,steps=4},
    lounge = {u=14.2,v=13.3,yaw=-90},
    fire = {u=-9,v=21.4},
}

-- World position of a point in the garden.
function Site.point(u,v)
    return Site.x+u,Site.z+Site.d/2+v
end

function Site.locate(x,z)
    return x-Site.x,z-Site.z-Site.d/2
end

return Site
