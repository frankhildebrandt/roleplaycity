local roads = require("games.linden.island.atlas").roads
local Collision = require("engine.world.collision")
local abs = math.abs

-- Centre-line crossings can be at either end of a lane, or anywhere along a smoothed road.
local function crossing(a, b, c, d)
    local u, v, s, t = b.x-a.x, b.z-a.z, d.x-c.x, d.z-c.z
    local det = u*t-v*s
    if abs(det) < 0.000001 then return end
    local x, z = c.x-a.x, c.z-a.z
    local p, q = (x*t-z*s)/det, (x*v-z*u)/det
    if p < 0 or p > 1 or q < 0 or q > 1 then return end
    return a.x+p*u, a.z+p*v
end

-- Walk ten metres along each real approach. Keep the driver's eye inside its lane.
local function approach(x, z, points, index, step)
    local reach, u, v = 10, x, z
    while points[index] do
        local p = points[index]
        local dx, dz = p.x-u, p.z-v
        local length = math.sqrt(dx*dx+dz*dz)
        if length >= reach then return u-x+dx*reach/length, v-z+dz*reach/length end
        reach = reach-length
        index, u, v = index+step, p.x, p.z
    end
end

local function sight(world, x, z, u, v, s, t)
    local a, b = {x=x+u+s*0.15, z=z+v+t*0.15}, {x=x+s+u*0.15, z=z+t+v*0.15}
    a.y, b.y = world:height(a.x,a.z)+1.16, world:height(b.x,b.z)+1.16
    world:solids(math.min(a.x,b.x), math.min(a.z,b.z), math.max(a.x,b.x), math.max(a.z,b.z), function(box)
        if box.garden and Collision.trace(box,a,b,0.16) < 1 then
            error(("Obstructed sight at %g, %g by %s %g,%g"):format(x,z,box.garden.kind,box.x,box.z))
        end
    end)
end

-- Disregard continuations of a single road and pairs running almost parallel.
local function corners(world, a, i, b, j, seen)
    local x, z = crossing(a[i], a[i+1], b[j], b[j+1])
    if not x then return end
    for p = -1, 1, 2 do
        local u, v = approach(x,z,a,p < 0 and i or i+1,p)
        for q = -1, 1, 2 do
            local s, t = approach(x,z,b,q < 0 and j or j+1,q)
            if u and s and abs(u*t-v*s) > 25 then
                sight(world,x,z,u,v,s,t)
                seen[("%.2f,%.2f"):format(x,z)] = true
            end
        end
    end
end

return function(world)
    local seen, count = {}, 0
    for k, road in ipairs(roads) do
        local a = road.points
        for n = 1, k-1 do
            local b = roads[n].points
            for i = 1, #a-1 do
                for j = 1, #b-1 do corners(world,a,i,b,j,seen) end
            end
        end
    end
    for _ in pairs(seen) do count = count+1 end
    return count
end
