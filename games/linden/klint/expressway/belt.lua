local Buckets = require("engine.world.buckets")
local Belt = {name="Klint Beltway",spans={},length=0}
local index,owners = Buckets.new(48),Buckets.new(48)
local abs,pi = math.abs,math.pi
local x,z = -76,11688

-- Tangent 92 m bends join the four avenues. All seams share a mitre, including the last one.
local function to(u,v,open)
    local dx,dz = u-x,v-z
    local len = math.sqrt(dx*dx+dz*dz)
    local p = {x=(u+x)/2,y=0,z=(v+z)/2,length=len,c=dx/len,s=-dz/len,yaw=math.atan2(-dz,dx),open=open}
    x,z = u,v
    Belt.spans[#Belt.spans+1] = p
    owners:add(p,p.x+24,p.z+24,p.x+24,p.z+24)
    index:add(p,p.x-24,p.z-24,p.x+24,p.z+24)
    p.lamp = (Belt.length+len)%48 < Belt.length%48
    Belt.length = Belt.length+len
end

local function straight(u,v,opening)
    local n = math.ceil(math.sqrt((u-x)^2+(v-z)^2)/16)
    for i = n,1,-1 do to(x+(u-x)/i,z+(v-z)/i,opening) end
end

local function bend(cx,cz,start)
    for i = 1,20 do
        local t = (start+i/20)*pi/2
        to(cx+92*math.cos(t),cz+92*math.sin(t))
        if i==8 or i==13 then Belt.spans[#Belt.spans].column = 0 end
    end
end

-- In clockwise order the outer edge is always negative in the local road frame.
local function side(cx,dir)
    local a,b = dir > 0 and 1 or 7,dir > 0 and 7 or 1
    local cuts = {11780,11890,11912,11944,11966,11986,12008,12076}
    for i = a,b,dir do
        local edge = (i == 2 or i == 4) and -dir or i == 6 and dir or nil
        straight(cx,cuts[dir > 0 and i+1 or i],edge)
    end
end

straight(358.6,11688)
straight(376,11688,-1)
straight(440,11688)
straight(457.4,11688,-1)
straight(892,11688)
bend(892,11780,-1)
side(984,1)
bend(892,12076,0)
straight(398,12168)
straight(376,12168,"both")
straight(124,12168)
for _,dx in ipairs({70.15,31.05,19.6,-19.6,-31.05,-70.15,-100}) do
    local opening = (dx==70.15 or dx==-100) and -1 or (dx==19.6 or dx==-31.05) and 1 or nil
    straight(24+dx,12168,opening)
end
bend(-76,12076,1)
side(-168,-1)
bend(-76,11780,2)

local prev = Belt.spans[#Belt.spans]
for _,p in ipairs(Belt.spans) do
    p.left = math.tan((prev.yaw-p.yaw)/2)
    prev.right = -p.left
    if math.abs(p.c)==1 or math.abs(p.s)==1 then
        local horizontal = math.abs(p.c)==1
        local pos = horizontal and p.x or p.z
        local station = math.floor(pos/48+0.5)*48
        if station>=pos-p.length/2 and station<pos+p.length/2 then
            if not horizontal or station>=144 and station<=672 then
                p.column = (station-pos)*(horizontal and p.c or -p.s)
            elseif station==768 or station==816 or p.z==11688 and (station==0 or station==48) then
                p.pier = true
            end
        end
    end
    prev = p
end

function Belt.at(cell)
    return owners:at(cell.x,cell.z)
end

function Belt.height(x,z)
    if z<11680 or z>12176 or x< -176 or x>992 then return end
    local list = index:at(x,z)
    if not list then return end
    for _,p in ipairs(list) do
        local dx,dz = x-p.x,z-p.z
        local u,v = p.c*dx-p.s*dz,p.s*dx+p.c*dz
        if abs(v)<=7.8 and u>=-p.length/2+p.left*v-0.01 and u<=p.length/2+p.right*v+0.01 then
            return 9
        end
    end
end

return Belt
