local C = require("games.linden.klint.salons.cellar")
local M = require("games.linden.scenery.materials")
local iron,stone = M.iron+0x353439,M.concrete+0xbfb5a4
local brass = 0xc98d5d
local Stairs = {}

-- Cut through the entire slab. The cellar ceiling doubles as the gallery floor.
function Stairs.build(b,finish)
    local x,w = C.lane,C.width
    local a,d = C.start,C.finish
    local function slab(left,right,front,back,step)
        b:wall((left+right)/2,C.top-0.09,-(front+back)/2,right-left,0.18,back-front,finish,step)
    end
    slab(-7,7,0,a,3*C.rise)
    slab(-7,x-w/2,a,d)
    slab(x+w/2,7,a,d)
    slab(-7,7,d,17)
    for s=-1,1,2 do
        local u = x+s*w/2
        b:wall(u,(C.base+1.04)/2,-(a+d)/2,0.11,1.04-C.base,d-a,iron)
        b:box(u,1.055,-(a+d)/2,0.145,0.055,d-a+0.01,brass)
    end
    b:wall(x,0.53,-d,w,1.06,0.11,iron)
    b:box(x,1.07,-d,w+0.01,0.055,0.145,brass)
    b:box(x,(C.base+C.top-0.18)/2,-(a+4)/2,w,C.top-0.18-C.base,a-4,stone)
    b:light(x,0.55,-6.5,4,0xffd5a5,0.9)
end

function Stairs.draw(k)
    for i=1,C.count-1 do
        local y,z = C.top-i*C.rise,-C.start-(i-0.5)*C.run
        k:box(C.lane,(C.base+y)/2,z,C.width-0.02,y-C.base,C.run,stone)
        k:box(C.lane,y+0.004,z-C.run/2+0.033,C.width-0.1,0.008,0.04,iron)
        if i%3==1 then
            k:box(C.lane+0.79,y+0.18,z,0.026,0.047,0.16,0x01ffdda1)
        end
    end
    for s=-1,1,2 do
        local x = C.lane+s*0.71
        k:rod(x,0.92,-C.start,x,C.base+0.92,-C.finish,0.038,brass,10)
        for _,t in ipairs({0.06,0.5,0.94}) do
            local y,z = 0.92+C.base*t,-C.start-(C.finish-C.start)*t
            k:rod(x,y,z,x+s*0.12,y,z,0.024,brass)
        end
    end
end

return Stairs
