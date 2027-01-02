local report = require("games.linden.klint.lamp")
-- The standard shop annex sits inside the block. The yard exit ends at the rear wall.
local Rooms = {seam=12.2, back=16.7}
local walls = {
    {-3.96,-12.1,6.08,0.2,3.75,0}, {3.96,-12.1,6.08,0.2,3.75,0},
    {0,-12.1,1.84,0.2,1.37,2.38},
}

function Rooms.fit(solid)
    for _,wall in ipairs(walls) do solid(unpack(wall)) end
end

function Rooms.draw(k,z,backing,floor)
    for _,wall in ipairs(walls) do
        local x,v,w,d,h,y = unpack(wall)
        k:box(x,y+h/2,z+v,w,h,d,backing)
    end
    k:box(0,-0.05,z-12.1,1.84,0.12,0.2,floor)
    k:box(0,1.2,z-Rooms.back-0.1,1.84,2.4,0.2,backing)
    for side=-1,1,2 do k:box(side*0.96,1.195,z-11.96,0.1,2.41,0.1,0x16433e) end
    k:box(0,2.45,z-11.96,2.02,0.1,0.1,0x16433e)
end

-- The office, WC and passage share a layout. Each tenant supplies its own lighting circuit and may bring a tint.
function Rooms.fixtures(lamp,seam,tint)
    tint = tint or 0xffefcf
    for side=-1,1,2 do
        lamp(side*3.08,2.58,-seam-2.44,4.2,tint,0.95)
    end
    lamp(0,2.71,-seam-2.29,3.2,tint,0.75)
end

function Rooms.lights(renderer,x,z)
    Rooms.fixtures(function(u,y,v,r,color,level)
        report(renderer,x+u,y,z+v,r,color,level,false,1.7)
    end,Rooms.seam)
end

return Rooms
