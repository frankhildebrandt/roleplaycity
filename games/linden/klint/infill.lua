local Projects = require("games.linden.klint.projects")
local Addresses = require("games.linden.klint.houses.addresses")
local Buckets = require("engine.world.buckets")
local Parcels = require("games.linden.klint.oldtown.parcels")
local Old = require("games.linden.klint.oldtown")
local Plan = require("games.linden.klint.plan")
local Gates = require("games.linden.klint.breakers.gates")
local Infill = {houses = {}, plots = Parcels.index()}
local bins = Buckets.new(48)

-- Keep the ground in front of a freight door on the quay free.
local function forecourt(b)
    local off = b.d/2+1.5
    Parcels.reserve(Infill.plots,Parcels.box(b.x+off*b.sin,b.z+off*b.cos,b.w,3,b.cos,b.sin))
end

-- Level ground continues on all sides of a gate, so no slope buries its walls and no tree hides them.
local function level(box,sight)
    Parcels.reserve(Infill.plots,Parcels.box(box.x,box.z,box.w+6,box.d+2*sight,box.cos,box.sin))
end

for _, b in ipairs(Old.houses) do
    Parcels.reserve(Infill.plots,b)
    if b.berth then forecourt(b) end
    if b.path then
        b.path.y = b.y
        Parcels.reserve(Infill.plots,b.path)
    end
    if b.garden then Parcels.reserve(Infill.plots,b.garden) end
    for _, box in ipairs(b.yard or {}) do Parcels.reserve(Infill.plots,box) end
end
for _, list in ipairs({Gates.list,Gates.signs}) do
    for _, p in ipairs(list) do
        for _, box in ipairs(p.parts) do level(box,p.kind and p.kind.sight or 3) end
    end
end

local function register(b)
    Parcels.reserve(Infill.plots,b)
    Infill.houses[#Infill.houses+1] = b
    bins:add(b, b.x+24-b.rx, b.z+24-b.rz, b.x+24+b.rx, b.z+24+b.rz)
end

-- Fit full apartment slabs first, then narrower infill on the older back lots.
local function add(x,z,size)
    local seed = (x*89 + z*71 + x*z*3)%7919
    local b = Parcels.box(x,z,size,size-2,1,0)
    if not Parcels.clear(Infill.plots,b) then return end
    local _, style = Plan.district(x,z)
    if z > 12500 then style = seed%3 == 0 and "loft" or "estate" end
    if b.wharf and style ~= "mill" then style = "quay" end
    local high = size >= 20 and style ~= "mill" and not b.wharf
    if high and seed%5 == 0 then style = "finance" end
    b.kind, b.seed, b.style = "block", seed, style
    b.facing = seed%2 == 0 and 1 or -1
    b.h = high and 36+seed%42 or 14+math.floor(seed/19)%15
    if style == "finance" then b.h = 54+seed%46 end
    register(b)
end

for _, size in ipairs({24,17,13}) do
    local step = size+3
    for z = 11520,13032,step do
        for x = -456,z > 12500 and 213 or 1250,step do
            if not Plan.block(x,z) and Plan.shore(x,z) > size/2 then add(x,z,size) end
        end
    end
end

-- The airport reservation excludes procedural lots. Its public edge faces the two
-- waterfront access roads and leaves a five-metre patrol path along the fence.
local function frontage(x,front,w,d,h,style)
    local b = Parcels.box(x,front+d/2,w,d,1,0)
    b.kind, b.seed, b.style = "block", (x*89+front*71)%7919, style
    b.facing, b.h = -1,h
    register(b)
end

frontage(-346,13037,32,14,12,"mill")
frontage(-314,13039,23,11,9,"quay")
frontage(-281,13037,25,14,17,"loft")
frontage(-240,13038,29,13,11,"mill")
frontage(-205,13037,23,12,16,"quay")
frontage(-173,13037,22,14,10,"loft")
frontage(-143,13030,22,21,24,"tenement")
frontage(-101,13028,32,22,19,"loft")
frontage(-70,13032,22,18,10,"mill")
frontage(-45,13028,19,23,27,"tenement")
frontage(-10,13030,28,20,16,"quay")
frontage(19,13035,22,16,14,"estate")
frontage(146,13037,22,14,10,"quay")
frontage(211,13037,24,14,9,"mill")

-- The landing at Mist Wharf is paved from wall to wall. Reserve it after the houses, so none of them moves.
Parcels.reserve(Infill.plots,Parcels.box(408,11536,42,29,1,0))

function Infill.populate(cell)
    local list = bins:at(cell.x, cell.z)
    if not list then return end
    for _, b in ipairs(list) do
        if not b.address then Addresses.assign(b) end
        if not Projects.claim(b) then cell.solids[#cell.solids+1] = b end
        local x,z = b.x-cell.x,b.z-cell.z
        if x >= -24 and x < 24 and z >= -24 and z < 24 then
            cell.houses[#cell.houses+1] = b
        end
    end
end

return Infill
