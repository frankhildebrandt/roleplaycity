-- Loose things people carry up to a roof, shared by the places in life.lua.
local M = require("games.linden.scenery.materials")
local shrub = require("games.linden.scenery.planter.shrub")
local Furniture = {}
local iron,timber,planks = M.iron+0x343b3c,M.exterior(M.planks)+0x7a5c41,M.exterior(M.planks)+0x94765a
local soil,glow = M.soil+0x493729,0x18ffd59a
local leaves = M.palette(M.leaves,{0x394524,0x506334,0x69813c,0x82984a,0xa3b063})
Furniture.fabrics = {M.wear+0xc8b48c,M.wear+0x3f6a72,M.wear+0xa5523c,M.wear+0xd8d2c0,M.wear+0x5c6f4a}

function Furniture.lounger(s,x,z,color)
    s:box(x,0.3,z+0.25,0.66,0.1,1.3,color)
    s:quad({x-0.33,0.34,z-0.4},{x+0.33,0.34,z-0.4},{x+0.33,0.78,z-0.95},{x-0.33,0.78,z-0.95},color)
    s:quad({x+0.33,0.3,z-0.42},{x-0.33,0.3,z-0.42},{x-0.33,0.74,z-0.97},{x+0.33,0.74,z-0.97},timber)
    if s.detail>0 then return end
    for b=-1,1,2 do s:box(x,0.13,z+0.2+b*0.5,0.58,0.26,0.05,timber) end
end

-- The lid stays as a cone on every level, it is the spot of colour of the whole roof.
function Furniture.parasol(s,x,y,z,color)
    s:tube(x,y+2.05,z,x,y+2.55,z,1.35,0.05,8,color)
    if s.detail<2 then s:tube(x,y,z,x,y+2.1,z,0.035,0.035,5,iron) end
end

local function seat(s,x,z,turn,color)
    s:box(x,0.42,z,0.44,0.06,0.44,color)
    s:box(x-turn*0.2,0.68,z,0.04,0.5,0.42,color)
    if s.detail==0 then s:box(x,0.2,z,0.34,0.4,0.34,iron) end
end

function Furniture.meal(s,x,z,color)
    s:box(x,0.72,z,0.85,0.05,0.85,planks)
    s:tube(x,0,z,x,0.7,z,0.05,0.05,5,iron)
    for side=-1,1,2 do seat(s,x+side*0.8,z,-side,color) end
end

-- Small lamps hang on a taut wire from corner to corner between slim posts.
function Furniture.festoon(s,w,d)
    if s.detail>1 then return end
    local corners = {{-w/2,d/2},{w/2,d/2},{w/2,-d/2},{-w/2,-d/2}}
    for i,a in ipairs(corners) do
        local b = corners[i%4+1]
        s:tube(a[1],0,a[2],a[1],2.5,a[2],0.035,0,5,iron)
        s:tube(a[1],2.45,a[2],b[1],2.45,b[2],0.012,0.012,3,iron)
        local count = math.floor((math.abs(b[1]-a[1])+math.abs(b[2]-a[2]))/0.7)
        for j=1,count do
            local t = j/(count+1)
            local x,z = a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t
            s:tube(x,2.33,z,x,2.45,z,0.06,0,4,glow)
        end
    end
end

-- Raised beds full of herbs and low shrubs.
function Furniture.bed(s,x,z,w,d,roll)
    s:box(x,0.24,z,w,0.48,d,timber)
    if s.detail>1 then return s:flat(x,0.5,z,w-0.14,d-0.14,M.grass+0x5d7038) end
    s:flat(x,0.5,z,w-0.14,d-0.14,soil)
    for i=1,math.floor(w/0.7) do
        local u,y,v = s:world(x-w/2+0.35+(i-1)*0.7,0.5,z)
        shrub(s.k.g,u,y,v,0.34,0.4+0.35*roll(),40*roll(),leaves,5,s.detail==0 and 9 or nil)
    end
end

function Furniture.floor(s,w,d,color)
    s:box(0,0.06,0,w,0.12,d,color)
    if s.detail>0 then return end
    for i=1,math.floor(w/0.9)-1 do s:joint(-w/2+i*0.9,0.124,0,0.03,d-0.1,0.5) end
end

return Furniture
