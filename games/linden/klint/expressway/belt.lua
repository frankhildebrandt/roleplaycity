local Buckets = require("engine.world.buckets")
local Lane = require("games.linden.klint.expressway.auxiliary")
local loop = 14+require("games.linden.klint.expressway.clover").fork
local Belt = {name="Klint Beltway",spans={},length=0}
local outer = Lane.edge+Lane.width
local index,owners = Buckets.new(48),Buckets.new(48)
local abs,pi = math.abs,math.pi
local x,z = -76,11688

-- Tangent 92 m bends join the four avenues. All seams share a mitre, including the last one.
local function to(u,v,open,from,finish)
    local dx,dz = u-x,v-z
    local len = math.sqrt(dx*dx+dz*dz)
    local p = {x=(u+x)/2,y=0,z=(v+z)/2,length=len,c=dx/len,s=-dz/len,yaw=math.atan2(-dz,dx),open=open,from=from,finish=finish}
    x,z = u,v
    Belt.spans[#Belt.spans+1] = p
    owners:add(p,p.x+24,p.z+24,p.x+24,p.z+24)
    index:add(p,p.x-24,p.z-24,p.x+24,p.z+24)
    p.lamp = (Belt.length+len)%48 < Belt.length%48
    Belt.length = Belt.length+len
end

local function straight(u,v,opening,from,finish)
    local n = math.ceil(math.sqrt((u-x)^2+(v-z)^2)/16)
    for i = n,1,-1 do
        local a,b
        if opening then
            a = from+(finish-from)*(n-i)/n
            b = from+(finish-from)*(n-i+1)/n
        end
        to(x+(u-x)/i,z+(v-z)/i,opening,a,b)
    end
end

local function bend(cx,cz,start)
    for i = 1,20 do
        local t = (start+i/20)*pi/2
        local u,v = cx+92*math.cos(t),cz+92*math.sin(t)
        if start==1 and i<=15 then
            local function width(j) return Lane.width*math.min(1,(15-j)/5) end
            to(u,v,-1,width(i-1),width(i))
        else
            to(u,v)
        end
        if i==8 or i==13 then Belt.spans[#Belt.spans].column = 0 end
    end
end

-- Closely spaced slip roads share a continuous weaving lane in each direction.
local function side(cx,dir)
    straight(cx,11928-dir*Lane.run/2)
    straight(cx,11928+dir*Lane.run/2,"both",Lane.width,Lane.width)
    straight(cx,11928+dir*148)
end

-- Traverse a full-width lane and its taper in the belt's clockwise build order.
local function horizontal(join,z,dir,side)
    local endRun = join+dir*Lane.run
    local tip = endRun+dir*Lane.taper
    local forward = (tip-join)*(z==11688 and 1 or -1)>0
    straight(forward and join or tip,z)
    straight(endRun,z,side,forward and Lane.width or 0,Lane.width)
    straight(forward and tip or join,z,side,Lane.width,forward and 0 or Lane.width)
end

horizontal(408-Lane.wharf,11688,-1,-1)
horizontal(408+Lane.wharf,11688,1,-1)
straight(892,11688)
bend(892,11780,-1)
side(984,1)
bend(892,12076,0)
horizontal(396,12168,-1,"both")
horizontal(120,12168,1,-1)
straight(24+loop+Lane.nose,12168)
straight(24+loop,12168,1,0,0)
straight(24-loop,12168,1,Lane.width,Lane.width)
straight(24-loop-Lane.nose,12168,1,0,0)
straight(-72,12168)
straight(-76,12168,-1,Lane.width,Lane.width)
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
for index,p in ipairs(Belt.spans) do
    if p.open and p.from+p.finish>0 then
        for s=-1,1,2 do
            if p.open=="both" or p.open==s then
                local lane = Lane.new(-p.length/2,p.length/2,p.left,p.right,s,p.from,p.finish,9,9)
                p[s] = lane
                if p.from==Lane.width and p.finish==Lane.width and p.length>6 then
                    local nextSpan = Belt.spans[index+s]
                    if nextSpan.from~=Lane.width or nextSpan.finish~=Lane.width then
                        lane.arrow = nextSpan.open and nextSpan.from~=nextSpan.finish and "merge" or "exit"
                    end
                end
            end
        end
    end
end

function Belt.at(cell)
    return owners:at(cell.x,cell.z)
end

function Belt.height(x,z)
    if z<11688-outer or z>12168+outer or x< -168-outer or x>984+outer then return end
    local list = index:at(x,z)
    if not list then return end
    for _,p in ipairs(list) do
        local dx,dz = x-p.x,z-p.z
        local u,v = p.c*dx-p.s*dz,p.s*dx+p.c*dz
        if u>=-p.length/2+p.left*v-0.01 and u<=p.length/2+p.right*v+0.01 then
            local lane = p[v<0 and -1 or 1]
            if abs(v)<=Lane.edge or lane and Lane.contains(lane,u,v) then return 9 end
        end
    end
end

return Belt
