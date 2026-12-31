local Cushion = require("games.linden.klint.expressway.cushion")
local Lane = require("games.linden.klint.expressway.auxiliary")
local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local draw = require("games.linden.klint.expressway.clover.mesh")
local Width = require("games.linden.klint.expressway.width")
-- Each loop meets the harbour spur in its outer lane.
local Clover = {paths = {}, fork = 6.5}
local cx,cz = 24,12168
local origin,horizon = {x=cx,y=0,z=cz,yaw=0},{x=0,z=0}
local bins,spans = Buckets.new(48),{}
local abs,pi,sin,cos = math.abs,math.pi,math.sin,math.cos
local turns = {
    {centre=96,start=96,r=96-Lane.centre,sign=-1,step=pi/60,count=30},
    {centre=14+Clover.fork,start=Lane.loop,r=14,sign=1,step=pi/24,count=36},
}

local function shoulder(t,i)
    return Width.taper((t.sign==1 and i or math.min(i,t.count-i))*t.step*t.r)
end

-- A bus following the 14 m loop with its rear axle needs space for the front overhang.
local function overhang(t,i)
    if t.sign<0 then return 0 end
    if i<=3 then
        return (Lane.loop-Lane.edge)/cos(i*t.step)-t.r-shoulder(t,i)
    end
    return Width.overhang
end

-- The first and last six panels share their grade with the adjacent carriageway.
local function height(turn,i)
    local f = (i-6)/(turn.count-12)
    if f <= 0 then return 9 end
    if f >= 1 then return 2 end
    return 9-7*f
end

function Clover.height(x,z)
    local u,v = abs(x-cx),abs(z-cz)
    local inner = Clover.fork-Width.half-0.01
    if u > 100.001 or v > 100.001 or u < inner-Width.overhang or v < inner then return end
    local t = turns[z<cz and 2 or 1]
    local dx,dz = (u-t.centre)*t.sign,t.start-v
    local r2 = dx*dx+dz*dz
    if r2 >= (t.r-Width.half-0.04)^2 and r2 <= (t.r+Lane.nose)^2 then
        local angle = math.atan2(dx,dz)
        if angle < -0.00001 then angle = angle+2*pi end
        local i = angle/t.step
        local half = shoulder(t,i)
        if i<=t.count+0.0001 and r2>=(t.r-half-0.045)^2 and r2 <= (t.r+half+overhang(t,i)+0.015)^2 then
            return height(t,i)
        end
    end
end

local function build(t,sx,sz)
    local path = {}
    local forward = sx*t.sign == sz
    local prev
    for i = 0,t.count do
        local a = i*t.step
        local dx,dz = sx*t.sign*sin(a),-sz*cos(a)
        local x,z = sx*t.centre+t.r*dx,sz*t.start+t.r*dz
        local y = height(t,i)
        path[forward and i+1 or t.count+1-i] = {x=cx+x,z=cz+z,y=y}
        local half = shoulder(t,i)
        local p = {x=x,z=z,y=y,dx=dx,dz=dz,half=half,extra=overhang(t,i)}
        if prev then
            local u,v = (p.x+prev.x)/2,(p.z+prev.z)/2
            local a1,b1 = prev,p
            if not forward then a1,b1 = p,prev end
            local span = {
                a=a1,b=b1,clear=t.sign<0 or i>3,
                pier=t.sign==1 and (i==12 or i==24) or t.sign==-1 and (i==10 or i==15 or i==21),
                reflect=i%2==0,arrow=i==t.count/2,
            }
            if t.sign<0 then
                Width.terminal(span)
            elseif i==4 then
                -- Set the nose back from the swept path of the bus on the tight loop.
                span.cushion = Cushion.new(sx*(t.centre+Lane.nose),y,-Lane.edge+0.29,-sx,0)
            end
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
        local low = math.min(a.y,b.y)
        local x,z = cx+(a.x+b.x)/2,cz+(a.z+b.z)/2
        local extra = (a.extra+b.extra)/2
        local length = math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)
        Width.barriers(box,p,cx,cz)
        box(x+(a.dx+b.dx)*extra/4,z+(a.dz+b.dz)*extra/4,length+0.05,2*Width.half+extra,low-1.08,0.72,yaw,0.8)
        if p.pier then box(x,z,2.52,2.74,-16,low+14.9,yaw) end
    end
end

function Clover.draw(g,cell,detail)
    local list = bins:at(cell.x,cell.z)
    if not list then return end
    local k = Frame.new(g,detail==3 and horizon or cell,origin,detail)
    for _,p in ipairs(list) do draw(k,p) end
end

return Clover
