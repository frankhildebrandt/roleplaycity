local C = require("games.linden.scenery.traces.palette")
local Parts = {}

function Parts.bottle(k, x, y, z, color)
    k:post(x,y,z, 0.036,0.154,color)
    k:post(x,y+0.154,z, 0.036,0.046,color,0.015)
    k:post(x,y+0.2,z, 0.015,0.061,color)
    k:post(x,y+0.261,z, 0.021,0.014,color)
end

-- Open container with independent bottom and four thin walls.
function Parts.tray(k, x, y, z, w, h, d, color, t)
    t = t or 0.021
    k:box(x,y+t/2,z, w,t,d,color)
    for s = -1, 1, 2 do
        k:box(x+s*(w-t)/2,y+(h+t)/2,z, t,h-t,d,color)
        k:box(x,y+(h+t)/2,z+s*(d-t)/2, w-t*2,h-t,t,color)
    end
end

function Parts.handle(k, x, y, z, w, h, r, color)
    k:cord(r,color,{x-w/2,y,z, x-w/2,y+h,z, x+w/2,y+h,z, x+w/2,y,z})
end

function Parts.pot(k, x, y, z, r, h, color)
    k:post(x,y,z, r*0.68,h*0.8,color,r*0.95)
    k:post(x,y+h*0.8,z, r,h*0.2,color)
    k:post(x,y+h,z, r*0.86,0.008,C.earth)
end

return Parts
