local Site = require("games.linden.klint.tides.site")
local Plan = require("games.linden.klint.tides.plan")
local Solids = {}
local bed = -6

local function box(u,v,w,d,y,h,angle)
    local x,z = Site.point(u,v)
    local yaw = Site.turn+(angle or 0)
    Solids[#Solids+1] = {x=x,y=y,z=z,w=w,d=d,h=h,cos=math.cos(yaw),sin=math.sin(yaw),volume=true}
end

-- Six crossed slabs fill the round deck down to the sea bed. Nobody swims or walks below the boards.
local vows = Site.vows
local apothem = vows.r-0.15
for i=0,5 do
    box(0,vows.v,2*apothem,2*apothem*math.tan(math.rad(15)),bed,vows.y-bed,math.rad(30*i))
end

-- The ramp is closed below as well. Every piece ends at its lower edge.
local ramp = Site.ramp
local first,count = ramp.v1+1.6,10
local depth = (ramp.v2-first)/count
for i=1,count do
    local v = first+depth*(i-0.5)
    local top = Plan.slope(v+depth/2)
    box(0,v,2*ramp.half-0.3,depth,bed,top-bed)
end

-- The rope rail leaves only the way to the ramp.
Solids.rail = {r=vows.r-0.3,step=math.rad(11.25),h=0.92}
local rail = Solids.rail
for i=1,30 do
    local a = math.pi+rail.step*(i+0.5)
    local r = rail.r*math.cos(rail.step/2)
    box(r*math.sin(a),r*math.cos(a),2*rail.r*math.sin(rail.step/2),0.08,vows.y,rail.h,a)
end

-- The masts of the festoon stand on the rim of the feast.
Solids.masts = {}
for i=0,7 do
    local a = math.rad(22.5+45*i)
    local u,v = 9.05*math.sin(a),Site.feast.v+9.05*math.cos(a)
    Solids.masts[i+1] = {u=u,v=v}
    box(u,v,0.14,0.14,Site.feast.y,4.3)
end

return Solids
