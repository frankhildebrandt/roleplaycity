local Surface = require("games.linden.klint.airport.airfield.surface")
local Hull = {}

-- The outline of a body seen from above. It runs counterclockwise from the right rear, with an outward normal per point.
-- Stations add points to the straight flanks. An open plan ends at the rear, a closed one has four round corners.
function Hull.plan(width,rear,front,radius,steps,stations,closed)
    local w,plan = width/2,{}
    local function add(x,z,nx,nz) plan[#plan+1] = {x=x,z=z,nx=nx,nz=nz} end
    local function corner(side,z,first)
        for i=0,steps do
            local a = (first+i/steps)*math.pi/2
            local c,s = math.cos(a),math.sin(a)
            add(side*(w-radius)+radius*c,z+radius*s,c,s)
        end
    end
    if closed then corner(1,rear+radius,-1) else add(w,rear,1,0) end
    for _,z in ipairs(stations) do add(w,z,1,0) end
    corner(1,front-radius,0)
    corner(-1,front-radius,1)
    for i=#stations,1,-1 do add(-w,stations[i],-1,0) end
    if closed then
        corner(-1,rear+radius,2)
        plan[#plan+1] = plan[1]
    else
        add(-w,rear,-1,0)
    end
    return plan
end

-- Wrap a section around a plan. The section lists offsets along the normal and heights, from the bottom up.
function Hull.wrap(k,plan,section,colors)
    local rows = {}
    for i,p in ipairs(plan) do
        local row = {}
        for j,q in ipairs(type(section)=="function" and section(p) or section) do
            row[j] = {p.x+q[1]*p.nx,q[2],p.z+q[1]*p.nz}
        end
        rows[i] = row
    end
    Surface.smooth(k,38,function() Surface.skin(k,rows,colors) end)
end

-- One opening above one or two wheels, with a flat top between their hubs.
function Hull.arch(rear,front,edge,hub,clear)
    local arch,first = {},math.asin((edge-hub)/clear)
    local function reach(z) return z<rear and rear-z or z>front and z-front or 0 end

    -- Lower edge of the flank at this place.
    function arch.low(z)
        local d = reach(z)
        return d<clear and math.max(edge,hub+math.sqrt(clear^2-d^2)) or edge
    end

    -- Points on the opening from the front to the rear, with the direction away from the wheels.
    function arch.points(steps)
        local points = {}
        for _,part in ipairs({{front,first,math.pi/2},{rear,math.pi/2,math.pi-first}}) do
            for i=0,steps do
                local a = part[2]+(part[3]-part[2])*i/steps
                if not (i==0 and part[1]==rear and rear==front) then
                    points[#points+1] = {z=part[1]+clear*math.cos(a),y=hub+clear*math.sin(a),dz=math.cos(a),dy=math.sin(a)}
                end
            end
        end
        return points
    end

    function arch.stations(steps)
        local list,points = {},arch.points(steps)
        for i=#points,1,-1 do list[#list+1] = points[i].z end
        return list
    end
    return arch
end

-- Sweep a section along the points of an arch: X and the distance from its edge.
-- It starts at the outer rim and turns inwards on the right side of the vehicle.
function Hull.sweep(k,points,side,section,colors)
    local rows = {}
    for i,p in ipairs(points) do
        rows[i] = {}
        for j,q in ipairs(section) do rows[i][j] = {side*q[1],p.y+q[2]*p.dy,p.z+q[2]*p.dz} end
    end
    Surface.smooth(k,38,function() Surface.skin(k,rows,colors,side<0) end)
end

return Hull
