local Parcels = require("games.linden.klint.oldtown.parcels")
local Plan = require("games.linden.klint.plan")
local path = require("games.linden.klint.breakers.grade").path
local Gates = {list={},signs={}}
local sqrt = math.sqrt
-- Half the clear width, the piers, the springing line, the rise of the arch, the parapet and the depth of each kind.
local street = {half=5.45,pier=1.1,spring=3.7,rise=1.75,top=6.55,depth=0.86,wing=9,height=2.2,thick=0.42,text=0.5}
local foot = {half=1.95,pier=0.62,spring=2.15,rise=0.95,top=3.7,depth=0.5,wing=3,height=1.3,thick=0.36,text=0.26}
Gates.colors = {["Beacon Point"]=0xeae5d8,["South Reach"]=0xddcbaa,["Net Loft"]=0xe5d8be,["Crown Walk"]=0xeae5d8}

-- The point at this distance from the start of a line, with the direction of travel.
local function station(points,at)
    for i=2,#points do
        local a,b = points[i-1],points[i]
        local dx,dz = b.x-a.x,b.z-a.z
        local size = sqrt(dx*dx+dz*dz)
        if size>0 and at<=size then return a.x+dx*at/size,a.z+dz*at/size,dx/size,dz/size end
        at = at-size
    end
    error("Gate beyond the end of its street")
end

local function lane(name)
    for _,l in ipairs(Plan.lanes) do
        if l.name==name then return l.points end
    end
end

-- A box in the frame of a gate. Local +Z faces the visitors who arrive.
local function box(p,u,w,d,h)
    local b = Parcels.box(p.x+u*p.cos,p.z-u*p.sin,w,d,p.cos,p.sin)
    b.u,b.h = u,h
    return b
end

-- Garden walls continue from both piers as far as the neighbouring plots leave room.
local function wing(index,p,side)
    local k = p.kind
    local from = k.half+k.pier
    for w=k.wing,1.5,-0.5 do
        local b = box(p,side*(from+w/2),w,k.thick,k.height)
        if Parcels.clear(index,b) then return b end
    end
end

local function gate(index,kind,name,points,at,sign)
    local x,z,dx,dz = station(points,at)
    local p = {x=x,z=z,y=0,kind=kind,name=name,cos=-dz*sign,sin=-dx*sign,parts={}}
    p.yaw,p.color = math.atan2(p.sin,p.cos),Gates.colors[name]
    for side=-1,1,2 do
        p.parts[#p.parts+1] = box(p,side*(kind.half+kind.pier/2),kind.pier,kind.pier,kind.top)
        p.parts[#p.parts+1] = wing(index,p,side)
    end
    Gates.list[#Gates.list+1] = p
end

local function sign(name,points,at,aside,turn)
    local x,z,dx,dz = station(points,at)
    local yaw = math.atan2(-dx,-dz)+math.rad(turn)
    local p = Parcels.box(x-dz*aside,z+dx*aside,3.6,0.46,math.cos(yaw),math.sin(yaw))
    p.name,p.h,p.u,p.parts = name,1.15,0,{p}
    Gates.signs[#Gates.signs+1] = p
end

-- Both ends of a loop get a gate. The beach club shapes the east end of Net Loft Road itself.
-- Plots planned later leave the footprints free.
function Gates.assign(index)
    local beacon,reach,loft,belmont = lane("Beacon Point"),lane("South Reach"),lane("Net Loft Road"),lane("Belmont Drive")
    gate(index,street,"Beacon Point",beacon,16,1)
    gate(index,street,"Beacon Point",beacon,154,-1)
    gate(index,street,"South Reach",reach,121,1)
    gate(index,street,"South Reach",reach,361,-1)
    gate(index,street,"Net Loft",loft,15,1)
    gate(index,foot,"Crown Walk",path,11,1)
    gate(index,foot,"Crown Walk",path,298,-1)
    sign("The Breakers",belmont,20,7.6,-25)
    sign("The Breakers",belmont,390,-8.4,-20)
    for _,list in ipairs({Gates.list,Gates.signs}) do
        for _,p in ipairs(list) do
            for _,b in ipairs(p.parts) do Parcels.reserve(index,b) end
        end
    end
end

return Gates
