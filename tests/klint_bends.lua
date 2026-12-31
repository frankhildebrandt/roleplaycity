local Roads = require("games.linden.klint.lanes.roads")

local function heading(a,b)
    return math.atan2(b.z-a.z,b.x-a.x)
end

-- Distance from the legs between the surveyed points, along which the houses stand.
local function drift(points,p)
    local best = math.huge
    for i=2,#points do
        local a,b = points[i-1],points[i]
        local dx,dz = b.x-a.x,b.z-a.z
        local t = math.max(0,math.min(1,((p.x-a.x)*dx+(p.z-a.z)*dz)/(dx*dx+dz*dz)))
        best = math.min(best,math.sqrt((p.x-a.x-t*dx)^2+(p.z-a.z-t*dz)^2))
    end
    return best
end

local sharpest,widest,bends = 0,0,0
for _,lane in ipairs(Roads.lanes) do
    local path = lane.path
    for i=2,#path-1 do
        local turn = (heading(path[i],path[i+1])-heading(path[i-1],path[i])+math.pi)%(2*math.pi)-math.pi
        turn = math.abs(math.deg(turn))
        assert(turn<16,("%s turns %.1f degrees at %.1f, %.1f"):format(lane.name,turn,path[i].x,path[i].z))
        sharpest = math.max(sharpest,turn)
        if turn>1 then bends=bends+1 end
        local away = drift(lane.points,path[i])
        assert(away<1.2,("%s leaves its houses by %.2f m at %.1f, %.1f"):format(lane.name,away,path[i].x,path[i].z))
        widest = math.max(widest,away)
    end
end
assert(bends>500)
print(("Klint · %d gentle bends, at most %.1f degrees each and %.2f m off the survey"):format(bends,sharpest,widest))
