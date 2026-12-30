local M = require("games.linden.scenery.materials")
local Cushion = {}
local steel,base = M.iron+0x909a9e,M.iron+0x343b40
local yellow,black = 0xe9a525,0x202327
local width,length,height = 1.04,3.2,0.96

-- Local +Z points away from the split rails, onto the common deck.
function Cushion.new(x,y,z,dx,dz)
    local reach = length/2-0.18
    return {x=x+reach*dx,y=y,z=z+reach*dz,yaw=math.atan2(dx,dz)}
end

function Cushion.collider(box,p,cx,cz)
    box(cx+p.x,cz+p.z,width,length,p.y,height,p.yaw,nil,100000)
end

-- A bolted guide bed, three telescoping cells and a reflective chevron on the impact face.
function Cushion.draw(k,p)
    k = k:at(p.x,p.y,p.z,math.deg(p.yaw))
    local front = length/2
    k:box(0,0.12,0,width,0.15,length-0.06,base)
    k:bevel(0,0.555,front-0.31,width,0.81,0.62,yellow,0.1,0.052,true)
    if k.detail>=2 then
        k:box(0,0.54,-0.31,0.96,0.72,length-0.62,steel)
    else
        for i=0,2 do
            local z = -front+0.43+i*0.86
            k:bevel(0,0.53,z,0.86,0.68,0.85,base,0.04)
            for s=-1,1,2 do
                for _,h in ipairs({0.4,0.7}) do
                    k:bevel(0.457*s,h,z,0.103,0.27,0.82,steel,0.032)
                    if k.detail==0 then
                        k:box(0.51*s,h,z-0.27,0.018,0.06,0.06,base)
                    end
                end
            end
        end
    end
    if k.detail==3 then return end
    for s=-1,1,2 do
        local a,b,z = math.min(0,0.41*s),math.max(0,0.41*s),front+0.005
        for _,h in ipairs({0.49,0.75}) do
            local l,r = h-math.abs(a)*0.58,h-math.abs(b)*0.58
            k:tri(a,l,z,b,r,z,b,r+0.13,z,black)
            k:tri(a,l,z,b,r+0.13,z,a,l+0.13,z,black)
        end
        if k.detail<2 then
            k:box(s*0.518,0.64,front-0.3,0.012,0.19,0.25,0x18ffedbf)
        end
    end
end

return Cushion
