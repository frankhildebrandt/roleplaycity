local curve = require("games.linden.island.paths").curve
local min,max,abs,sqrt = math.min,math.max,math.abs,math.sqrt
local Path = {half=1.2,deck={x=879.5,z=12990,w=16,d=7,y=0.92}}
local deck = Path.deck

-- Height of the boards by metres from the pavement. The first board tucks in below the edge stone.
local profile = {{0,0.16},{4,0.16},{34,deck.y}}

-- The walk leaves South Reach between numbers 16 and 18. A ramp leads on from the sun deck to the sand.
Path.walk = curve({862,12948, 862,12960, 863,12973, 876,12979, 882,12984, 882,12987},false,2)
Path.ramp = {{x=882,z=deck.z+deck.d/2-0.5},{x=882,z=13002.5}}

local function level(distance)
    for i=2,#profile do
        local a,b = profile[i-1],profile[i]
        if distance<=b[1] then return a[2]+(b[2]-a[2])*(distance-a[1])/(b[1]-a[1]) end
    end
    return deck.y
end

Path.length = 0
for i,p in ipairs(Path.walk) do
    local q = Path.walk[i-1]
    if q then Path.length = Path.length+sqrt((p.x-q.x)^2+(p.z-q.z)^2) end
    p.y,p.along = level(Path.length),Path.length
end
Path.ramp[1].y,Path.ramp[2].y = deck.y,0.24

Path.segments = {}
for _,points in ipairs({Path.walk,Path.ramp}) do
    for i=2,#points do
        local a,b = points[i-1],points[i]
        local dx,dz = b.x-a.x,b.z-a.z
        Path.segments[#Path.segments+1] = {a=a,b=b,dx=dx,dz=dz,size=dx*dx+dz*dz}
    end
end

function Path.near(x,z)
    return x>840 and x<910 and z>12940 and z<13012
end

-- Distance from the edge of the boards, negative on them, and the height of the closest board.
function Path.nearest(x,z)
    local gap = max(abs(x-deck.x)-deck.w/2,abs(z-deck.z)-deck.d/2)
    local y = deck.y
    if gap<=0 then return gap,y end
    for _,s in ipairs(Path.segments) do
        local u,v = x-s.a.x,z-s.a.z
        local t = min(1,max(0,(u*s.dx+v*s.dz)/s.size))
        local d = sqrt((u-t*s.dx)^2+(v-t*s.dz)^2)-Path.half
        if d<gap then gap,y = d,s.a.y+(s.b.y-s.a.y)*t end
    end
    return gap,y
end

return Path
