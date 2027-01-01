-- Shared roofs with a door. Facade and colliders take their pieces from the same plan, so whoever steps out bumps into
-- exactly what the neighbour sees from above.
local Kinds = require("games.linden.klint.homes.kinds")
local Programmes = require("games.linden.klint.rooftops.programmes")
local Rooftops = require("games.linden.scenery.rooftops")
local solids = require("games.linden.scenery.rooftops.solids")
local board = require("games.linden.klint.rooftops.boards")
local Terrace = {}
local landing = {w=1.9,d=2.6}

-- The stair head, the way out of its door and the feet of an advertisement stay free.
local function standing(b,plan)
    local list = {board(b)}
    for _,s in ipairs(plan.spaces) do
        if not Kinds[s.kind].outdoor then
            list[#list+1] = {x=(s.x1+s.x2)/2,z=(s.z1+s.z2)/2,w=s.x2-s.x1+0.5,d=s.z2-s.z1+0.5}
        end
    end
    for _,d in ipairs(plan.doors) do list[#list+1] = {x=d.x,z=d.z,w=2*landing.w,d=2*landing.d} end
    return list
end

local function layout(b)
    if b.roofscape then return b.roofscape end
    local field = {x=0,z=0,w=b.w-0.3,d=b.d-0.3}
    local programme,roofing = Programmes.terrace(b.site.kind=="hotel" and "hotel" or b.style,b.seed,b.w*b.d)
    b.roofscape = {field=field,roofing=roofing,list=Rooftops.plan(field,standing(b,b.plans[b.top]),programme,b.seed)}
    return b.roofscape
end

-- A hotel furnishes its terrace itself.
function Terrace.open(b)
    return b.storeys[b.top].open and not b.decor
end

function Terrace.draw(k,b,wall)
    if not Terrace.open(b) then return end
    local r = layout(b)
    Rooftops.draw(k,r.field,b.heights[b.top],r.list,r.roofing,{wall=wall,trim=wall},b.seed)
end

function Terrace.solids(level)
    local b = level.building
    if level.number~=b.top or not Terrace.open(b) then return end
    for _,p in ipairs(layout(b).list) do
        for _,s in ipairs(solids(p)) do level:solid(s.x,level.y+s.y,s.z,s.w,s.h,s.d) end
    end
end

return Terrace
