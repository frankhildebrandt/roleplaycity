-- The terraces of a tower: the podium, every setback and the strip around the crown. Whatever rises from a terrace and
-- the cut corners of its plan stay free.
local Crowns = require("games.linden.klint.towers.crowns")
local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.towers.plan")
local Programmes = require("games.linden.klint.rooftops.programmes")
local Rooftops = require("games.linden.scenery.rooftops")
local Tiers = {}
local lids = {M.gravel+0xb3afa2,M.asphalt+0x4b5053,M.pavers+0x9d9586,M.asphalt+0x3f4447}
local coping = 0.9
-- How much of the highest roof each crown covers.
local share = {plant=0.84,screen=0.74,louvres=1,wedge=0.86,lantern=0.7,pyramid=0.94,temple=0.78,tanks=0.84}

local function box(plan,grow)
    local left,right,back,front = math.huge,-math.huge,math.huge,-math.huge
    for _,p in ipairs(plan) do
        left,right,back,front = math.min(left,p[1]),math.max(right,p[1]),math.min(back,p[2]),math.max(front,p[2])
    end
    return {x=(left+right)/2,z=(back+front)/2,w=right-left+grow,d=front-back+grow}
end

-- How much the plan leaves out at each corner of its box.
local function corners(plan,field,list)
    local x,z = field.w/2,field.d/2
    for _,p in ipairs(plan) do
        if math.abs(math.abs(p[2]-field.z)-field.d/2)<0.01 then x = math.min(x,field.w/2-math.abs(p[1]-field.x)) end
        if math.abs(math.abs(p[1]-field.x)-field.w/2)<0.01 then z = math.min(z,field.d/2-math.abs(p[2]-field.z)) end
    end
    if x<0.1 or z<0.1 then return end
    for a=-1,1,2 do
        for b=-1,1,2 do
            list[#list+1] = {x=field.x+a*(field.w-x)/2,z=field.z+b*(field.d-z)/2,w=x+2*coping,d=z+2*coping}
        end
    end
end

local function covered(plan,part)
    local b = box(plan,0)
    return Plan.rect(b.w*part,b.d*part,b.x,b.z)
end

-- The plans of what stands on this terrace, the roof itself behind its parapet and the pieces between them.
function Tiers.draw(k,plan,y,standing,programme,seed,style)
    Crowns.parapet(k,plan,y,style.trim,lids[seed%#lids+1])
    local field,blocked = box(plan,0),{}
    corners(plan,field,blocked)
    for _,other in ipairs(standing) do blocked[#blocked+1] = box(other,0.5) end
    field.w,field.d = field.w-2*coping,field.d-2*coping
    Rooftops.draw(k,field,y,Rooftops.plan(field,blocked,programme,seed),nil,{wall=style.wall,trim=style.trim,screen=style.bars},seed)
end

-- A tower stands in the middle of its podium. Every tier carries those that begin at its roof or pass it.
function Tiers.tower(k,plan,y,tiers,top,crown,seed,style)
    local function above(high)
        local list = {}
        for _,t in ipairs(tiers) do
            if t.high>high+0.1 then list[#list+1] = t.plan end
        end
        return list
    end
    Tiers.draw(k,plan,y,above(y),Programmes.setback,seed,style)
    for i,t in ipairs(tiers) do
        local summit = t==top
        Tiers.draw(k,t.plan,t.high,summit and {covered(t.plan,share[crown])} or above(t.high),
            summit and Programmes.summit or Programmes.setback,seed+13*i,style)
    end
end

return Tiers
