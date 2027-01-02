local M = require("games.linden.scenery.materials")
local onto = require("games.linden.klint.homes.masonry").onto
-- The central stair of a tower. One return stair climbs from the street to the roof, past storeys without rooms. Every
-- level carries one full turn of it: a near landing, the lane up, a far landing and the lane back to the next near one.
-- So the height follows from level and place alone, and nobody needs to know more about a person than the level.
local Ascent = {width=2.9,landing=1.6}
-- People change the level this far before the landing, where no wall of the storey below can stop them.
local change = 0.55
local spine,slab,pitch = 0.1,0.18,0.172
local concrete,tread = M.concrete+0xa39d90,M.concrete+0x8c877b
local dark,enamel,warm = M.iron+0x30383a,M.lacquer+0x56625f,0x01ffe2b4

-- W runs from the near to the far landing, S is positive on the lane that climbs away from the near one.
local function locate(a,x,z) return (x-a.x)*a.dir,(z-a.z)*a.side end

local function place(a,w,s) return a.x+w*a.dir,a.z+s*a.side end

local function inside(a,w,s)
    return w>=-Ascent.landing and w<=a.run+Ascent.landing and math.abs(s)<=Ascent.width/2
end

local function steps(a,from,to) return math.max(1,math.floor((to-from)/pitch+0.5)) end

function Ascent.space(a)
    local x1,x2 = a.x-Ascent.landing*a.dir,a.x+(a.run+Ascent.landing)*a.dir
    return math.min(x1,x2),math.max(x1,x2),a.z-Ascent.width/2,a.z+Ascent.width/2
end

-- The middle of a landing along the street.
function Ascent.landingX(a,far) return (place(a,far and a.run+Ascent.landing/2 or -Ascent.landing/2,0)) end

-- The walking height inside the stairwell. Elsewhere the storey is level.
function Ascent.height(b,n,x,z)
    local a = b.ascent
    local w,s = locate(a,x,z)
    if not inside(a,w,s) then return end
    local near,far,after = a.near[n],a.far[n],a.near[n+1]
    if w<=0 or s<0 and w<=change and n==0 then return near end
    if w>=a.run or s<0 and w>change and not after then return far end
    local from,to,t = near,far,w/a.run
    if s<0 then
        t = 1-t
        if w>change then from,to = far,after else from,to = a.far[n-1],near end
    end
    local count = steps(a,from,to)
    return from+math.ceil(t*count)*(to-from)/count
end

-- The level changes near the upper end of the lane back. Both levels have the same height there.
function Ascent.advance(b,n,x,z,previousX,previousZ)
    local a = b.ascent
    local w,s = locate(a,x,z)
    local before = locate(a,previousX,previousZ)
    if s>=0 or not inside(a,w,s) or not inside(a,before,s) then return end
    if before>change and w<=change and a.near[n+1] then return n+1 end
    if before<=change and w>change and a.near[n-1] then return n-1 end
end

-- Both neighbours of a level show in the well.
function Ascent.around(b,x,z)
    local x1,x2,z1,z2 = Ascent.space(b.ascent)
    return x>x1-3 and x<x2+3 and z>z1-3 and z<z2+3
end

local function lane(level,a,from,to,back)
    local count = steps(a,from,to)
    local deep,rise = a.run/count,(to-from)/count
    for i=1,count do
        local w = (i-0.5)*deep
        local x,z = place(a,back and a.run-w or w,(back and -1 or 1)*(Ascent.width/4+spine/4))
        local y = from+i*rise
        level:part(x,y-0.02,z,deep+0.03,0.04,Ascent.width/2-spine/2,tread)
        level:part(x,y-0.04-slab/2,z,deep+0.005,slab,Ascent.width/2-spine/2,concrete)
        if i%2==1 then
            local u,v = place(a,back and a.run-i*deep or i*deep,0)
            level:part(u,y+0.35,v,2*deep+0.005,1.16,spine,concrete)
        end
    end
end

local function landing(level,a,y,far)
    local x,z = place(a,far and a.run+Ascent.landing/2 or -Ascent.landing/2,0)
    level:part(x,y-slab/2-0.005,z,Ascent.landing,slab,Ascent.width,concrete)
    level:part(x,y-0.002,z,Ascent.landing,0.004,Ascent.width,tread)
end

-- The walls of the well go on where the storey of this level ends.
local function walls(level,a,low,high)
    local top = level.y+level.clear
    for _,e in ipairs(level.plan.walls) do
        if e.kind=="wall" and (e.a and e.a.kind=="ascent" or e.b and e.b.kind=="ascent") then
            local beside = e.a and e.a.kind=="stair" or e.b and e.b.kind=="stair"
            local top = beside and level.rising or top
            for _,part in ipairs({{low-0.3,level.y},{top,high}}) do
                if part[2]-part[1]>0.01 then
                    onto(level,e,e.from,e.to,part[1],part[2],e.near,e.far,"part",concrete)
                    onto(level,e,e.from,e.to,part[1],part[2]+(part[1]==top and 2.2 or 0),e.near,e.far,"solid")
                end
            end
        end
    end
end

-- A steel door that nobody opens. The storey behind it has no tenant.
local function sealed(level,a,y,far)
    local x = Ascent.landingX(a,far)
    local out = a.door>a.z and -1 or 1
    local z = a.door+out*0.061
    level:part(x,y+1.04,z+out*0.02,0.94,2.06,0.04,enamel)
    for side=-1,1,2 do level:part(x+side*0.51,y+1.07,z+out*0.03,0.08,2.14,0.06,dark) end
    level:part(x,y+2.11,z+out*0.03,1.1,0.08,0.06,dark)
    level:part(x,y+1.02,z+out*0.075,0.72,0.05,0.05,dark)
    level:part(x,y+0.14,z+out*0.045,0.86,0.22,0.01,dark)
end

local function lamp(level,a,y,far)
    local w = far and a.run+Ascent.landing-0.12 or -Ascent.landing+0.12
    local x,z = place(a,w,0)
    level:part(x,y+2.3,z,0.1,0.16,0.9,warm)
    level:part(x,y+2.3,z,0.13,0.2,0.94,dark)
    level.lamps[#level.lamps+1] = {x=x+(far and -1 or 1)*a.dir*0.3,y=y+2.3,z=z,space=level.plan.ascent,range=6.5,bracket=true}
end

-- Steps, landings and walls of the turn that belongs to this level.
function Ascent.build(level)
    local b,n = level.building,level.number
    local a = b.ascent
    if not a then return end
    local near,far,after = a.near[n],a.far[n],a.near[n+1]
    local top = after or level.y+level.clear
    lane(level,a,near,far)
    landing(level,a,near)
    landing(level,a,far,true)
    local x,z = place(a,a.run/2,0)
    level:solid(x,near,z,a.run,(after or far)+1-near,spine)
    if after then lane(level,a,far,after,true)
    else
        local u,v = place(a,a.run-0.05,-Ascent.width/4)
        level:part(u,far+0.55,v,0.08,1.1,Ascent.width/2,concrete)
        level:solid(u,far,v,0.1,1.15,Ascent.width/2)
        local x1,x2,z1,z2 = Ascent.space(a)
        level:part((x1+x2)/2,top+0.03,(z1+z2)/2,x2-x1,0.06,z2-z1,concrete)
    end
    if n==0 then
        local u,v = place(a,0.05,-Ascent.width/4)
        local high = after-near-0.35
        level:part(u,near+high/2,v,0.1,high,Ascent.width/2,concrete)
        level:solid(u,near,v,0.1,high,Ascent.width/2)
    end
    walls(level,a,near,top)
    for _,free in ipairs(a.free) do
        if free.level==n then sealed(level,a,free.far and far or near,free.far) end
    end
    lamp(level,a,near)
    lamp(level,a,far,true)
end

-- Handrails follow both lanes along the outer walls.
function Ascent.rails(k,level)
    local a,n = level.building.ascent,level.number
    local near,far,after = a.near[n],a.far[n],a.near[n+1]
    local function rail(from,to,side)
        local s = side*(Ascent.width/2-0.16)
        local x1,z1 = place(a,0.1,s)
        local x2,z2 = place(a,a.run-0.1,s)
        k:rod(x1,from+0.92,z1,x2,to+0.92,z2,0.024,dark,6)
        for i=0,4 do
            local t = i/4
            local x,y,z = x1+(x2-x1)*t,from+(to-from)*t+0.9,z1
            k:box(x,y-0.03,z+side*a.side*0.05,0.03,0.03,0.12,dark)
        end
    end
    rail(near,far,1)
    if after then rail(after,far,-1) end
end

-- The number of the storey, painted beside each door of the stairwell.
function Ascent.label(font,level)
    local b,n = level.building,level.number
    local a = b.ascent
    if not a then return end
    local out = a.door>a.z and -1 or 1
    local function paint(text,y,far)
        local x,z = b:point(Ascent.landingX(a,far)+(far and -1 or 1)*a.dir*0.68,a.door+out*0.075)
        font:sign(text,x,b.y+y+1.55,z,0.2,b.yaw+(out<0 and math.pi or 0),0x3e4a4b,0.02)
    end
    for _,free in ipairs(a.free) do
        if free.level==n then paint(free.name,free.far and a.far[n] or a.near[n],free.far) end
    end
    paint(b.names[n],level.y,a.far[n]==level.y)
end

return Ascent
