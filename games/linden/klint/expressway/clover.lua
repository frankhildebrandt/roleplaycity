local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local draw = require("games.linden.klint.expressway.clover.mesh")
local Clover = {paths = {}}
local cx,cz = 24,12168
local origin,horizon = {x=cx,y=0,z=cz,yaw=0},{x=0,z=0}
local bins,spans = Buckets.new(48),{}
local abs,pi,sin,cos = math.abs,math.pi,math.sin,math.cos
local turns = {
    {centre=100,r=94.4,sign=-1,step=pi/60,count=30},
    {centre=19.6,r=14,sign=1,step=pi/24,count=36},
}

-- The first and last six panels share their grade with the adjacent carriageway.
local function height(turn,i)
    local f = (i-6)/(turn.count-12)
    if f <= 0 then return 9 end
    if f >= 1 then return 2 end
    return 9-7*f
end

function Clover.height(x,z)
    local u,v = abs(x-cx),abs(z-cz)
    if u > 100.001 or v > 100.001 or u < 3.39 or v < 3.39 then return end
    local t = turns[z<cz and 2 or 1]
    local dx,dz = (u-t.centre)*t.sign,t.centre-v
    local r2 = dx*dx+dz*dz
    if r2 >= (t.r-2.23)^2 and r2 <= (t.r+2.21)^2 then
        local angle = math.atan2(dx,dz)
        if angle < -0.00001 then angle = angle+2*pi end
        if angle <= t.step*t.count+0.00001 then return height(t,angle/t.step) end
    end
end

local function build(t,sx,sz)
    local path = {}
    local forward = sx*t.sign == sz
    local prev
    for i = 0,t.count do
        local a = i*t.step
        local dx,dz = sx*t.sign*sin(a),-sz*cos(a)
        local x,z = sx*t.centre+t.r*dx,sz*t.centre+t.r*dz
        local y = height(t,i)
        path[forward and i+1 or t.count+1-i] = {x=cx+x,z=cz+z,y=y}
        local p = {x=x,z=z,y=y,dx=dx,dz=dz}
        if prev then
            local u,v = (p.x+prev.x)/2,(p.z+prev.z)/2
            local a1,b1 = prev,p
            if not forward then a1,b1 = p,prev end
            local span = {
                a=a1,b=b1,clear=i>6 and (t.sign==1 or i<=t.count-6),
                pier=t.sign==1 and (i==12 or i==24) or t.sign==-1 and (i==10 or i==15 or i==21),
                reflect=i%2==0,
            }
            spans[#spans+1] = span
            bins:add(span,cx+u+24,cz+v+24,cx+u+24,cz+v+24)
        end
        prev = p
    end
    Clover.paths[#Clover.paths+1] = path
end

for _, t in ipairs(turns) do
    for sx = -1,1,2 do
        build(t,sx,-t.sign)
    end
end

-- The closed edge nearest a through lane begins only after the ramp clears it.
function Clover.colliders(box)
    for _, p in ipairs(spans) do
        local a,b = p.a,p.b
        local yaw = math.atan2(a.z-b.z,b.x-a.x)
        local low,dy = math.min(a.y,b.y),abs(a.y-b.y)
        local function segment(offset,w,y,h)
            local u,v = a.x+a.dx*offset,a.z+a.dz*offset
            local x,z = b.x+b.dx*offset,b.z+b.dz*offset
            box(cx+(u+x)/2,cz+(v+z)/2,math.sqrt((x-u)^2+(z-v)^2)+0.05,w,y,h,yaw)
        end
        segment(-2,0.4,low,dy+1.08)
        if p.clear then segment(2,0.4,low,dy+1.08) end
        segment(0,4.4,low-1.08,0.72)
        if p.pier then
            box(cx+(a.x+b.x)/2,cz+(a.z+b.z)/2,2.52,2.74,-16,low+14.9,yaw)
        end
    end
end

function Clover.draw(g,cell,detail)
    local list = bins:at(cell.x,cell.z)
    if not list then return end
    local k = Frame.new(g,detail==3 and horizon or cell,origin,detail)
    for _,p in ipairs(list) do draw(k,p) end
end

return Clover
