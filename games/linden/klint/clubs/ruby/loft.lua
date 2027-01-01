-- The upper floor of Ruby Rooms in metres from the entrance: a lounge for VIPs behind glass over the bar, a landing and
-- a gallery along the east wall. Everything west of the gallery stays open to the hall. Drawing and collision share it.
local Loft = {y=3.9,under=3.72,top=6.95,front=-0.23,edge=-6.2,back=-14,west=-6.95,east=6.95,void=2.8,lounge=0.82}
local thick = 0.12
-- Two lanes climb beside the entrance. The first leads east to a half landing, the second returns to the west.
local stair = {x=2.7,run=3,turn=5.7,count=11,first={-0.25,-1.42},second={-1.5,-2.62}}
stair.rise,stair.tread = Loft.y/(2*stair.count),stair.run/stair.count
Loft.stair = stair

-- Floors give their edges west, east, back and front.
Loft.floors = {
    {Loft.west,stair.x,Loft.edge,Loft.front},
    {stair.x,Loft.east,Loft.edge,-2.62},
    {Loft.void,Loft.east,Loft.back,Loft.edge},
}

-- Each wall gives its centre, width, depth, height and lower edge, as in the plan of the ground floor. The front wall
-- covers the piers of the facade.
local high = Loft.top-Loft.y
Loft.walls = {
    {0,-0.22,14,0.14,high,Loft.y}, {0,-14.06,14,thick,Loft.top-Loft.under,Loft.under},
    {-7.03,-7.1,thick,14.1,Loft.top-Loft.under,Loft.under}, {7.03,-7.1,thick,14.1,Loft.top-Loft.under,Loft.under},
    {Loft.lounge,-1.665,thick,2.87,high,Loft.y}, {Loft.lounge,-5.25,thick,1.9,high,Loft.y},
    {Loft.lounge,-3.7,thick,1.2,high-2.45,Loft.y+2.45},
}
Loft.glass = {x=(Loft.west+Loft.lounge)/2,z=Loft.edge,w=Loft.lounge-Loft.west}

-- Balustrades give their centre, length and turn in degrees.
Loft.rails = {
    {(Loft.lounge+Loft.void)/2+0.03,Loft.edge,Loft.void-Loft.lounge-0.06,0},
    {Loft.void,(Loft.edge+Loft.back)/2,Loft.edge-Loft.back,90},
    {(stair.x+Loft.east)/2,-2.68,Loft.east-stair.x,0},
    {stair.x,-0.835,1.17,90},
}
-- The wall between the lanes steps down with the second one.
Loft.divider = {{3,-1.46,1.4,4.85},{4.2,-1.46,1,4.3},{5.2,-1.46,1,3.65}}

-- Benches give their place, the direction they face in degrees and their width. Guests look down at the show or sit
-- around a table along the walls.
Loft.benches = {
    {3.52,-7.5,-90,1.8},{3.52,-10,-90,1.8},{3.52,-12.5,-90,1.8},
    {6.6,-4.5,-90,2.2},{6.6,-8.75,-90,2.2},{6.6,-11.6,-90,2.2},
    {-5.65,-5.2,180,1.8},{-3.07,-5.2,180,1.8},{-0.5,-5.2,180,1.8},
    {-6.6,-2.2,90,2.2},{-3.4,-0.64,180,2.2},
}

local function inside(f,x,z) return x>=f[1] and x<=f[2] and z>=f[3] and z<=f[4] end
local function within(lane,z) return z<=lane[1] and z>=lane[2] end

-- Both lanes and the landing belong to the ground floor. The last tread reaches over the closed counter, so the step
-- up still finds a surface.
function Loft.ground(x,z)
    local upper = z<(stair.first[2]+stair.second[1])/2
    if x<=stair.x-(upper and 0.4 or 0) or x>Loft.east or z>Loft.front or z<stair.second[2] then return end
    local step = math.max(0,math.min(stair.count,(x-stair.x)/stair.tread))
    return (upper and 2*stair.count-math.floor(step) or math.ceil(step))*stair.rise
end

-- The upper floor lends the first tread of the return lane, so the step across still finds a surface.
function Loft.height(x,z)
    for _,f in ipairs(Loft.floors) do
        if inside(f,x,z) then return Loft.y end
    end
    if x>stair.x and x<stair.x+stair.tread and within(stair.second,z) then return Loft.y end
end

-- Change floors on the top edge of the return lane.
function Loft.advance(floor,x,z,previousX)
    if not within(stair.second,z) then return floor end
    if floor==0 and previousX>stair.x and x<=stair.x then return 1 end
    if floor==1 and previousX<=stair.x and x>stair.x then return 0 end
    return floor
end

-- The slab ends short of the stairs, where its edge would stop a walker on the last treads.
function Loft.solids(solid)
    for _,w in ipairs(Loft.walls) do solid(unpack(w)) end
    for _,f in ipairs(Loft.floors) do
        local east = f[2]==stair.x and stair.x-0.36 or f[2]
        solid((f[1]+east)/2,(f[3]+f[4])/2,east-f[1],f[4]-f[3],Loft.y-Loft.under-0.02,Loft.under)
    end
    for _,d in ipairs(Loft.divider) do solid(d[1],d[2],d[3],0.08,d[4]) end
    for _,r in ipairs(Loft.rails) do solid(r[1],r[2],r[3],0.08,1,Loft.y,math.rad(r[4])) end
    solid(Loft.glass.x,Loft.glass.z,Loft.glass.w,0.08,high,Loft.y)
    for _,b in ipairs(Loft.benches) do solid(b[1],b[2],b[4],0.6,0.96,Loft.y,math.rad(b[3])) end
end

-- Two guests share a bench.
function Loft.seats(seat)
    for _,b in ipairs(Loft.benches) do
        local a = math.rad(b[3])
        local c,s = math.cos(a),math.sin(a)
        for t=-1,1,2 do
            local u,v = t*0.24*b[4],0.11
            seat(b[1]+u*c+v*s,b[2]+v*c-u*s,b[3]+180)
        end
    end
end

return Loft
