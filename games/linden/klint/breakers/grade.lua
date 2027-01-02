local curve = require("games.linden.island.paths").curve
local Buckets = require("engine.world.buckets")
local smooth = require("games.linden.ease")
local min,max,abs = math.min,math.max,math.abs
local Grade = {}
-- Steepest rise of the bluff behind the gardens below. It stays walkable and leaves no spikes between two houses.
local slope = 0.85

-- Crown Walk climbs from the bridge landing and rejoins Beacon Point between numbers 3 and 5.
Grade.path = curve({
    701.6,12642.28, 701.1,12639.8, 692,12630, 681,12611, 664,12595, 675,12584,
    691,12582, 735,12584, 758,12581, 782,12574, 808,12562,
    834,12550, 860,12537, 877,12539, 880,12554, 880,12567,
},false,2)
-- Leave a full paving course for the transition to the raised sidewalk.
table.remove(Grade.path,2)

-- Project the ground grid onto the path. Keep a shoulder on both sides of the paving.
local segments = Buckets.new(16)
local distance = 0
Grade.path[1].y = 0
for i=2,#Grade.path do
    local a,b = Grade.path[i-1],Grade.path[i]
    local dx,dz = b.x-a.x,b.z-a.z
    local size = dx*dx+dz*dz
    distance = distance+math.sqrt(size)
    b.y = max(0,min((distance-12)/9,6+(b.x-682)/12,10,10-(b.x-758)/12))
    segments:add({x=a.x,z=a.z,y=a.y,dy=b.y-a.y,dx=dx,dz=dz,size=size},min(a.x,b.x)-14,min(a.z,b.z)-14,
        max(a.x,b.x)+14,max(a.z,b.z)+14)
end

local function nearest(x,z)
    local gap,h = 14^2,0
    for _,p in ipairs(segments:at(x,z) or {}) do
        local u,v = x-p.x,z-p.z
        local t = min(1,max(0,(u*p.dx+v*p.dz)/p.size))
        local d = (u-t*p.dx)^2+(v-t*p.dz)^2
        if d<gap then gap,h = d,p.y+p.dy*t end
    end
    return math.sqrt(gap),h
end

-- Blend each foundation into the cliff. Keep the lower street and bridge bed at datum.
function Grade.sample(x,z,d,plots,base)
    if x<639 or x>900 or z>12648 then return base end
    local clear,pad,cap = 14,0,12
    for _,b in ipairs(plots:at(x,z) or {}) do
        local u,v = x-b.x,z-b.z
        local gap = max(abs(u*b.cos-v*b.sin)-b.w/2,abs(u*b.sin+v*b.cos)-b.d/2)
        if b.y>0 then
            pad = max(pad,b.y*smooth((12-gap)/11))
            cap = min(cap,b.y+max(0,gap-1.1)*0.45)
        else
            clear = min(clear,gap)
        end
    end
    local gap,y = nearest(x,z)
    local h = max(base,pad)
    -- Leave a bedding layer under the uphill edge of the paving.
    h = h+(max(0,y-0.045)-h)*smooth((11-gap)/7)
    h = min(h,cap+max(0,4-gap)*0.3)
    return min(h*smooth((d-0.8)/6),max(0,clear-2.7)*slope)
end

function Grade.onWalk(x,z)
    return x>650 and x<890 and z>12530 and z<12645 and nearest(x,z)<2
end

function Grade.clear(x,z,r)
    if x<625 or x>900 or z>12655 then return true end
    if x>651 and x<840 and z<12588-max(0,x-748)*0.38 then return false end
    return nearest(x,z)>r+2.6
end

return Grade
