local Parcels = require("games.linden.klint.oldtown.parcels")
local Plan = require("games.linden.klint.plan")
local Gates = require("games.linden.klint.breakers.gates")
local Beach = require("games.linden.klint.beach.path")
local Tides = require("games.linden.klint.tides.plan")
local Lots = {aside=3,thick=0.84}
local sqrt,min,max = math.sqrt,math.min,math.max
-- Distance from the middle of the street to the front hedge, just behind the pavement.
local verge = 5.95
local tall,low = 1.75,0.95
local court = 3.8

-- Passengers wait here, so no garden may close the front of the bus stop.
local shelter = {x=834,z=12744.2}

-- The beach club plans these plots itself.
local club = {["7 Net Loft Road"]=true,["9 Net Loft Road"]=true,["11 Net Loft Road"]=true,
    ["13 Net Loft Road"]=true}

local lanes = {}
for _,lane in ipairs(Plan.lanes) do
    if lane.style=="residential" then
        for i=2,#lane.points do lanes[#lanes+1] = {lane.points[i-1],lane.points[i]} end
    end
end

local function street(x,z)
    local gap = math.huge
    for _,e in ipairs(lanes) do
        local a,b = e[1],e[2]
        local dx,dz = b.x-a.x,b.z-a.z
        local u,v = x-a.x,z-a.z
        local t = max(0,min(1,(u*dx+v*dz)/(dx*dx+dz*dz)))
        gap = min(gap,(u-t*dx)^2+(v-t*dz)^2)
    end
    return sqrt(gap)
end

local function world(b,u,v)
    return b.x+u*b.cos+v*b.sin,b.z-u*b.sin+v*b.cos
end

-- Depth in front of the house where the hedge meets the pavement at this width.
local function front(b,u)
    local v = b.d/2+b.path.d-1.1
    for _=1,4 do v = v+street(world(b,u,v))-verge end
    return v
end

-- Garden walls in the colour of the gates mark the houses inside. South Reach begins beyond Breaker Street.
local function enclave(b)
    for name,color in pairs(Gates.colors) do
        if b.address:find(name,1,true) and (name~="South Reach" or b.z>12860) then return color end
    end
end

-- A box between two points of the plot. It lies in the frame of the house and knows its place in the world.
local function run(b,u1,v1,u2,v2,h)
    local du,dv = u2-u1,v2-v1
    local w = sqrt(du*du+dv*dv)
    local c,s = du/w,-dv/w
    local x,z = world(b,(u1+u2)/2,(v1+v2)/2)
    local box = Parcels.box(x,z,w,Lots.thick,c*b.cos-s*b.sin,c*b.sin+s*b.cos)
    box.u,box.v,box.width,box.h,box.turn = (u1+u2)/2,(v1+v2)/2,w,h,math.deg(math.atan2(s,c))
    return box
end

-- Privet or a garden wall follows the pavement on both sides of the drive. A tall hedge turns back beside one side wall,
-- so each gap between two houses gets one row.
local function hedges(b)
    local p,list,wall = b.path,{},enclave(b)
    local left,right = -b.w/2-0.8,b.w/2+Lots.aside
    local a,c = p.center-p.w/2-0.7,p.center+p.w/2+0.7
    if a-left>1.6 then list[1] = run(b,left,front(b,left),a,front(b,a),low) end
    local corner = front(b,right)
    if right-c>1.6 then list[#list+1] = run(b,c,front(b,c),right,corner,low) end
    for _,box in ipairs(list) do box.wall = wall end
    if corner-b.d/2>2 then list[#list+1] = run(b,right,corner-0.3,right,b.d/2,tall) end
    list[#list+1] = run(b,right,b.d/2,right,-b.d/2,tall)
    if not b.cliff then list[#list+1] = run(b,right,-b.d/2,right,-b.d/2-court,tall) end
    return list
end

-- Both boardwalks to the beach climb between two plots. Their banks keep the dune grass.
local function level(box)
    for i=-2,2 do
        local u = i*box.w/4
        local x,z = box.x+u*box.cos,box.z-u*box.sin
        if Tides.walkway(x,z)<5.5 or Beach.nearest(x,z)<5.5 then return false end
    end
    return true
end

local function free(index,list)
    local kept = {}
    for _,box in ipairs(list) do
        if level(box) and Parcels.clear(index,box) then kept[#kept+1] = box end
    end
    return kept
end

-- The paving starts at the rear wall. Only the strip beyond the clearance of the house itself can meet a neighbour.
local function sheet(index,b)
    local function slab(from,to)
        local v = -b.d/2-(from+to)/2
        local x,z = world(b,0,v)
        local box = Parcels.box(x,z,b.w-0.6,to-from,b.cos,b.sin)
        box.v,box.top = v,0.12
        return box
    end
    local strip = slab(0.5,court)
    return level(strip) and Parcels.clear(index,strip) and slab(0,court) or nil
end

-- Flowering shrubs cover the foot of both side walls behind the chimney.
local function borders(b)
    local from,to = -b.d/2+0.6,b.d/2-4.7
    if to-from<2 then return {} end
    local list = {}
    for s=-1,1,2 do
        local u = s*(b.w/2+0.56)
        local box = run(b,u,from,u,to,0.85)
        if level(box) then list[#list+1] = box end
    end
    return list
end

-- Plan the gardens once every house and drive stands. The houses below the cliff keep the rock behind them.
function Lots.assign(index,houses)
    local homes = {}
    for _,b in ipairs(houses) do
        if b.path then Parcels.reserve(index,b.path) end
        if b.setback and not club[b.address] then homes[#homes+1] = b end
    end
    Gates.assign(index)
    Parcels.reserve(index,Parcels.box(shelter.x,shelter.z,11,7,1,0))
    for _,b in ipairs(homes) do
        b.cliff = b.z<12625 and b.x<840 and b.cos>0
        local terrace = not b.cliff and sheet(index,b) or nil
        b.lot = {hedges=free(index,hedges(b)),borders=borders(b),terrace=terrace}
        b.yard = {terrace}
        for _,list in ipairs({b.lot.hedges,b.lot.borders}) do
            for _,box in ipairs(list) do b.yard[#b.yard+1] = box end
        end
        for _,box in ipairs(b.yard) do Parcels.reserve(index,box) end
    end
end

return Lots
