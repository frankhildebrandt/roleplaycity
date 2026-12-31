-- The outline that the body, the cab and the wheels of the tug share. The nose points along local -X.
local Shape = {
    front=-0.84, rear=0.74, radius=0.31, clear=0.36, hub=0.331, sill=0.27, breadth=0.715,
    cowl=-0.98, back=0.27, waist=0.98, floor=0.44, door={-0.455,0.2}, hitch={x=1.25,y=0.37},
}

local function between(points,x)
    for i=2,#points do
        local a,b = points[i-1],points[i]
        if x<=b[1] then return a[2]+(b[2]-a[2])*math.max(0,x-a[1])/(b[1]-a[1]) end
    end
    return points[#points][2]
end

local widths = {{-1.28,0.6},{-1.25,0.66},{-1.2,0.695},{-1.1,0.715},{1.09,0.715},{1.14,0.7},{1.17,0.665}}
local nose = {{-1.28,0.83},{-1.25,0.865},{-1.2,0.887},{-0.98,0.98}}

function Shape.width(x) return between(widths,x) end

-- Height of the shoulder. The rear deck lies lower than the waist of the cab in front of it.
function Shape.belt(x,deck)
    if deck then return 0.815 end
    return x<=Shape.cowl and between(nose,x) or Shape.waist
end

local function reach(x)
    return math.min(math.abs(x-Shape.front),math.abs(x-Shape.rear))
end

-- The shell ends flat at the nose and at the tail, so its top meets the closing panels there.
function Shape.crown(x)
    return x>-1.28 and x<1.17 and 0.012 or 0
end

-- Both overhangs clear the ground by a little more than the sill between the axles.
local function edge(x)
    return (x<Shape.front or x>Shape.rear) and 0.36 or Shape.sill
end

-- Lower edge of the flank, which follows the wheel arches.
function Shape.low(x)
    local d = reach(x)
    if d>=Shape.clear then return edge(x) end
    return math.max(edge(x),Shape.hub+math.sqrt(Shape.clear^2-d^2))
end

-- Moulded lips stand proud of the panel around both wheels.
function Shape.flare(x)
    return reach(x)<Shape.clear-0.004 and 0.022 or 0.006
end

-- Points on one wheel arch from the front to the rear.
function Shape.arch(axle,detail)
    local steps,points = detail==0 and 12 or 6,{}
    local first = math.pi-math.asin((edge(axle-0.01)-Shape.hub)/Shape.clear)
    local last = math.asin((edge(axle+0.01)-Shape.hub)/Shape.clear)
    for i=0,steps do
        local a = first+(last-first)*i/steps
        points[i+1] = {axle+Shape.clear*math.cos(a),Shape.hub+Shape.clear*math.sin(a)}
    end
    return points
end

-- Cross sections of the nose, the open cab and the rear deck. Both sides of each cut share one section.
function Shape.stations(detail)
    local all = {-1.28,-1.25,-1.2,-1.1,Shape.cowl,Shape.back,1.14,1.17}
    if detail==0 then for i=-3,1 do all[#all+1] = i*0.12 end end
    for _,axle in ipairs({Shape.front,Shape.rear}) do
        for _,p in ipairs(Shape.arch(axle,detail)) do all[#all+1] = p[1] end
    end
    table.sort(all)
    local parts,last = {{},{},{}}
    for _,x in ipairs(all) do
        if not last or x-last>1e-4 then
            if x<=Shape.cowl then table.insert(parts[1],x) end
            if x>=Shape.cowl and x<=Shape.back then table.insert(parts[2],x) end
            if x>=Shape.back then table.insert(parts[3],x) end
            last = x
        end
    end
    return unpack(parts)
end

return Shape
