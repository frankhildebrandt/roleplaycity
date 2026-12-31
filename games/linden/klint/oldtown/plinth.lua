local Height = require("games.linden.klint.lanes.height")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local mend = require("games.linden.klint.wear.masonry")
local runoff = require("games.linden.klint.wear.runoff")
local wet = {0.92,0.77,1.08,0.85,1.04,0.72,1,0.94}
local stains = M.palette(M.flags,{0x56574c,0x646157,0x5d5c51})
local blades = M.palette(M.leaves,{0x40562f,0x61743c,0x768843,0x92a053})

-- Use world coordinates even when the mesh is relative to the owning tile.
local function paved(b,u,v)
    local y = Height.lift(b.x+u*b.cos+v*b.sin,b.z-u*b.sin+v*b.cos)
    return math.abs(y-0.172)<0.001
end

-- Two sloping facets turn a thin flake over the lip. The broken face sits
-- 2 mm inside the rough outer edge and stays clear of the original stone.
local function chip(k,x,z,seed)
    local a,b = x-0.056-seed%5*0.012,x+0.079
    local y,h = 0.444,0.417-math.floor(seed/5)%5*0.005
    local u,v = x+0.012,x+0.003
    local front,top = z-0.002,z-0.006
    k:tri(a,y,z, u,h,z, u,0.439,front,M.concrete+0x6a5d50)
    k:tri(u,0.439,front, u,h,z, b,y,z,M.concrete+0x817361)
    k:tri(a,y,z, u,0.439,front, v,y,top,M.concrete+0x91816d)
    k:tri(v,y,top, u,0.439,front, b,y,z,M.concrete+0x786b59)
    k:tri(a,y,z, v,y,top, x-0.026,y,z-0.047,M.concrete+0x857867)
    k:tri(v,y,top, b,y,z, x-0.026,y,z-0.047,M.concrete+0x978972)
end

-- The corner pier is 42 cm wide. Root the shoots in the next joint, on lots
-- that did not get a planter or a full clump from oldtown.planting.
local function shoots(k,b,x,z)
    if not paved(b,x,z) or not paved(b,x-0.085,z-0.052) or not paved(b,x+0.085,z-0.052) then return end
    k:tri(x-0.085,0.176,z-0.052, x,0.176,z+0.019, x+0.085,0.176,z-0.052,M.soil+0x534e3f)
    local root = k:at(x,0.172,z)
    local h = 0.087+b.seed%5*0.009
    k.g:plant(root.x,root.y,root.z,h,4)
    k.g:grass(root.x,root.y,root.z,b.seed%37/37,h,3+b.seed%2,unpack(blades))
    k.g:still()
end

-- Leave dry outlets on some facades and reject a mark that would cross a step.
local function splash(k,b,p,x,z)
    local seed = b.seed
    local raised = paved(b,x,z+0.29)
    for s=-1,1,2 do
        if paved(b,x+s*0.172,z+0.195)~=raised then return end
    end
    runoff(k,x,raised and 0.172 or 0,z+0.195,seed,p.pier)
    if not raised or math.floor(seed/23)%4==0 then return end
    for s=-1,1,2 do
        if not paved(b,x+s*0.16,z+0.2) or not paved(b,x+s*0.16,z+0.52) then return end
    end
    local depth = 0.097+math.floor(seed/5)%5*0.013
    local width = 0.08+math.floor(seed/17)%5*0.017
    Paint.spot(k,x,0.176,z+0.201+depth,width,depth,stains[seed%3+1],wet)
end

-- Match the service post in portals.street and stay opposite the side door.
return function(k,b,p)
    if k.detail~=0 or b.shop then return end
    local seed,half,z = b.seed,b.w/2,b.d/2
    local side = seed%2==0 and -1 or 1
    -- Keep the original courtyard work. The quay foundation covers the bottom 48 cm.
    local keep = b.wharf or b.address:sub(-5)==" Rear"
    local clear = p.entrance~="workshop" or half-2.04>b.w*0.29+0.82
    if seed%7<2 and (keep or clear) then
        local dir = p.entrance=="side" and side or -side
        mend(k,dir*(half-1.42),0.234,z+0.069,seed,2,not keep and p.base)
    end
    if keep then return end
    if math.floor(seed/19)%4<2 then chip(k,side*(half-0.62-seed%6*0.014),z+0.071,seed) end
    if math.floor(seed/13)%5>=3 then shoots(k,b,side*(half-0.55),z+0.12) end
    if seed%4~=1 then splash(k,b,p,side*(half-0.23),z) end
end
