local Buckets = require("engine.world.buckets")
local Parcels = require("games.linden.klint.oldtown.parcels")
local Terrain = require("games.linden.island.terrain")
local Chimney = require("games.linden.klint.breakers.chimney")
local Yard = require("games.linden.klint.breakers.yard")
local Gardens = {}
local solids = Buckets.new(48)

local function reserve(box)
    solids:add(box,box.x+24-box.rx,box.z+24-box.rz,box.x+24+box.rx,box.z+24+box.rz)
end

-- Follow both long edges of the rotated footing on the same triangles as the lawn.
local function footing(b,u,v,w,d,top,sample)
    local x,z = b.x+u*b.cos+v*b.sin,b.z-u*b.sin+v*b.cos
    local box = Parcels.box(x,z,w,d,b.cos,b.sin)
    local base = b.y
    if b.y>0 then
        local n = math.ceil(w/0.4)
        for i=0,n do
            local a = w*(i/n-0.5)
            for side=-1,1,2 do
                local c = side*d/2
                base = math.min(base,sample(x+a*b.cos+c*b.sin,z-a*b.sin+c*b.cos))
            end
        end
    end
    box.y,box.volume = base-0.12,true
    box.h = b.y+top-box.y
    reserve(box)
    return box.y-b.y
end

local function layout(b,sample)
    local side = b.seed%2==1 and 1 or -1
    local w,z = b.w*0.31,b.d/2+1.15
    b.beds = {}
    for i=-1,1,2 do
        if not b.garage or i==side then
            local x = i*(b.w/2-w/2-0.4)
            local lamp = x-i*(w/2+0.18)
            b.beds[#b.beds+1] = {
                x=x,z=z,w=w,lamp=lamp,seed=b.seed+i,
                base=footing(b,x,z,w,0.85,0.46,sample),
                foot=footing(b,lamp,z,0.28,0.28,1.01,sample),
            }
        end
    end
end

local function place(b,u,v,w,d,y,h)
    local box = Parcels.box(b.x+u*b.cos+v*b.sin,b.z-u*b.sin+v*b.cos,w,d,b.cos,b.sin)
    box.y,box.h,box.volume = y,h,true
    reserve(box)
end

-- Hedges, walls, shrubs, chimneys and garden furniture collide where they are drawn.
local function yard(b)
    for _,list in ipairs({b.lot.hedges,b.lot.borders}) do
        for _,run in ipairs(list) do
            reserve(setmetatable({y=-0.2,h=run.h+0.2,volume=true},{__index=run}))
        end
    end
    local c = Chimney.of(b)
    if c then place(b,c.u,c.v,c.w,c.d,-0.4,c.h+0.4) end
    if not b.lot.terrace then return end
    for _,p in ipairs(Yard.furniture(b)) do place(b,p[1],-b.d/2-p[2],p[3],p[4],b.lot.terrace.top,p[5]) end
end

-- Survey after the house and path footprints have shaped the hillside.
local sample = Terrain.sampler(true)
for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
    if b.home then layout(b,sample) end
    if b.lot then yard(b) end
end

function Gardens.populate(cell)
    local list = solids:at(cell.x+24,cell.z+24)
    if not list then return end
    for _,box in ipairs(list) do cell.solids[#cell.solids+1] = box end
end

return Gardens
