local M = require("games.linden.scenery.materials")
local Cabin = {width=1.72,depth=1.5,lamp=2.04}
local teak,frame,roof = M.wear+0xa4845d,M.wear+0x7c6043,M.iron+0x3a4747
local canvas = M.wool+0xe9dfca
local w,d,h,wall = Cabin.width,Cabin.depth,2.16,0.05

-- Three walls and a flat roof. The side towards the sea stays open for the curtain.
Cabin.parts = {
    {0,-d/2+wall/2,w,wall,h,0},{-w/2+wall/2,0,wall,d,h,0},{w/2-wall/2,0,wall,d,h,0},{0,0,w+0.2,d+0.2,0.09,h},
}

-- Hang the curtain in folds over the left half. People walk in on the right.
local function curtain(k)
    local folds,span = 9,0.74
    local z = d/2-0.07
    for i=1,folds do
        local a,b = (i-1)/folds*span,i/folds*span
        local u,v = z+(i%2)*0.07,z+((i+1)%2)*0.07
        local x = -w/2+wall
        for side=0,1 do
            local p,q,s,t = x+a,u,x+b,v
            if side==1 then p,q,s,t = s,t,p,q end
            k:tri(p,0.16,q,s,0.16,t,s,h-0.1,t,canvas)
            k:tri(p,0.16,q,s,h-0.1,t,p,h-0.1,q,canvas)
        end
    end
    k:rod(-w/2+wall,h-0.09,z+0.035,w/2-wall,h-0.09,z+0.035,0.013,0xb08d5a,6)
end

-- Slats on the outside, smooth boards, a bench and two hooks inside.
function Cabin.draw(k)
    for _,p in ipairs(Cabin.parts) do
        local x,z,width,depth,height,y = unpack(p)
        k:box(x,y+height/2,z,width,height,depth,y>0 and roof or teak)
    end
    if k.detail>1 then return end
    for side=-1,1,2 do k:box(side*(w/2-0.03),h/2,d/2-0.01,0.08,h,0.08,frame) end
    k:hem(h-0.1,function() curtain(k) end)
    k:box(0,0.44,-d/2+0.24,w-2*wall,0.05,0.36,frame)
    k:box(0,h-0.02,-0.1,0.5,0.025,0.06,0x18ffdda6)
    if k.detail>0 then return end
    for i=0,13 do
        local y = 0.1+i*0.153
        for side=-1,1,2 do k:box(side*(w/2+0.011),y,0,0.022,0.118,d-0.12,teak) end
        k:box(0,y,-d/2-0.011,w-0.04,0.118,0.022,teak)
    end
    for side=-1,1,2 do k:rod(side*0.24,1.68,-d/2+wall,side*0.24,1.7,-d/2+wall+0.09,0.012,0xb08d5a,6) end
end

return Cabin
