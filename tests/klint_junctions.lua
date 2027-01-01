local Plan = require("games.linden.klint.plan")
local roads, nodes = {}, {}

-- Check both rays at every bend and every named intersection. A snapped endpoint
-- used to double back on its approach, leaving two roads on the same asphalt.
local function arm(name,a,b)
    local dx,dz = b.x-a.x,b.z-a.z
    local length = math.sqrt(dx*dx+dz*dz)
    assert(length>0,name)
    local key = ("%.4f:%.4f"):format(a.x,a.z)
    local arms = nodes[key] or {}
    dx,dz = dx/length,dz/length
    for _,other in ipairs(arms) do
        local minimum = other.name==name and other.vertex==a and 110 or 35
        assert(dx*other.dx+dz*other.dz<=math.cos(math.rad(minimum)),
            ("%s / %s at %s"):format(name,other.name,key))
    end
    arms[#arms+1] = {name=name,vertex=a,dx=dx,dz=dz}
    nodes[key] = arms
end

for _,lane in ipairs(Plan.lanes) do
    local points = lane.points
    roads[lane.name] = points
    for i=2,#points do
        arm(lane.name,points[i-1],points[i])
        arm(lane.name,points[i],points[i-1])
    end
end

local function joins(point,street)
    for _,p in ipairs(roads[street]) do
        if point.x==p.x and point.z==p.z then return end
    end
    error(("Missing junction on %s at %.2f / %.2f"):format(street,point.x,point.z))
end

local cut,approach = roads["Dock Cut"],roads["Approach Road"]
joins(cut[1],"Dry Dock Lane")
joins(cut[1],"South Mill Road")
joins(cut[#cut],"Ballast Street")
joins(approach[1],"Ballast Street")
joins(approach[#approach],"Ballast Street")
assert(approach[#approach].x-approach[1].x>30,"The two airport junctions need separate mouths")

require("tests.klint_street_spacing")
require("tests.klint_pavement")
