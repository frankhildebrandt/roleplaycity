local M = require("games.linden.scenery.materials")
local Planting = require("games.linden.klint.planting")
local Species = require("games.linden.scenery.nature.species")
local Trees = require("games.linden.scenery.nature.trees")
local Lot = {}
local edging,steel = M.concrete+0x8d8980,M.iron+0x374245

-- A gate for pedestrians divides one side bed. Spans run from the rear to the front.
local function spans(p,s)
    local z,gate = p.d/2,p.gate
    if not gate or gate.side~=s then return {{-z,z}} end
    return {{-z,gate.back},{gate.front,z}}
end

local function gateway(b,gate,x)
    local u,v,d = gate.side*(x+10.8)/2,(gate.back+gate.front)/2,gate.front-gate.back
    b:box(u,0.005,v,x-10.8,0.01,d,M.flags+0xa39c8c)
    b:wall(gate.side*11.1,0.5,v,0.14,1,0.14,steel)
end

-- Keep the central aisle clear all the way to the rear turning space.
function Lot.build(b)
    local p = b.site
    local x,z = p.w/2,p.d/2
    b.trees = {}
    b:box(0,-0.105,0,p.w,0.21,p.d,M.asphalt+0x51534f)
    b:wall(0,0.25,-z+0.16,p.w,0.5,0.32,edging)
    for s=-1,1,2 do
        b:wall(s*(x+6)/2,0.27,z-0.18,x-6,0.54,0.36,edging)
        local u,v = s*(x-0.72),s*(z-2.1)
        b:wall(u,2.62,v,0.16,5.24,0.16,steel)
        b:box(u-s*1.25,5.18,v,2.57,0.135,0.13,steel)
        b:box(u-s*2.52,5.15,v,0.91,0.17,0.56,steel)
        b:box(u-s*2.52,5.056,v,0.84,0.042,0.48,0x18ffefcf)
        b:light(u-s*2.52,4.91,v,14,0xffe6bf,1.6)
        for _,r in ipairs(spans(p,s)) do
            local v,d = (r[1]+r[2])/2,r[2]-r[1]
            b:wall(s*(x-0.14),0.25,v,0.28,0.5,d,edging)
            b:wall(s*(x+10.81)/2,0.21,v-0.02,x-11.37,0.42,d-0.68,M.soil+0x56493a)
            b:wall(s*11,0.24,v,0.18,0.48,d-0.7,edging)
        end
        if p.w>=32 then
            local form = p.pairs==8 and Species.alder or Species.birch
            for i=-1,1,2 do
                local seed = (p.x+s*3+i*5)%form.count
                local tree = {x=s*(x+11)/2,z=i*z*0.49,h=6.9+seed*0.22,variant=form.first+seed,yaw=seed}
                b.trees[#b.trees+1] = tree
                b:solid(tree.x,0.42+tree.h/2,tree.z,0.31,tree.h,0.31)
            end
        end
    end
    if p.gate then gateway(b,p.gate,x) end
    b:wall(5.83,1.55,z-0.26,0.1,3.1,0.1,steel)
    b:box(5.83,2.68,z-0.24,1,1.09,0.12,M.backlit+0x13569a)
    b:sign("P",5.83,2.68,z-0.16,0.77,0)
end

function Lot.plant(k,b)
    for _,tree in ipairs(b.trees) do
        local root = k:at(tree.x,0.42,tree.z)
        Trees.broadleaf(k.g,root.x,root.y,root.z,tree,k.detail)
    end
    if k.detail>1 then return end
    local p = b.site
    for s=-1,1,2 do
        local r = spans(p,s)[1]
        local border = k:at(s*(p.w/2+11)/2,0.42,(r[1]+r[2])/2,90*s)
        Planting.border(border,r[2]-r[1]-1.7,p.pairs+s,true)
    end
end

return Lot
