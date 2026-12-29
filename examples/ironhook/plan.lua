-- Export the actual coastline, streets and named stops for the printed directory.
local plan = require("games.linden.klint.plan")
local function path(kind,points)
    io.write(kind)
    for _,p in ipairs(points) do io.write(" ",p.x," ",p.z) end
    io.write("\n")
end

for _,coast in ipairs(plan.coasts) do path("coast",coast) end
for _,b in ipairs(plan.blocks) do
    for x=b.left,b.right,96 do print("road",x,b.top,x,b.bottom) end
    for z=b.top,b.bottom,96 do print("road",b.left,z,b.right,z) end
end
for _,lane in ipairs(plan.lanes) do path("road",lane.points) end
for _,link in ipairs(plan.links) do path("bridge",{link.a,link.b}) end
for _,b in ipairs(plan.bridges) do print("bridge",b.x-96,b.z,b.x+96,b.z) end
for _,s in ipairs(plan.stops) do print("stop",s.x,s.z,s.name) end
for _,name in ipairs(require("games.linden.klint.airport.destinations")) do print("line",name) end
