local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.houses.front.plan")
local Storefront = require("games.linden.klint.houses.front.storefront")
local Hall = require("games.linden.klint.houses.front.hall")
local Walls = {}
local stone = M.exterior(M.concrete)+0x877b6b
local recesses = {shop=Storefront,hall=Hall}

-- Entrances that stand back behind the street wall, from left to right.
local function openings(plan)
    local list = {}
    for _,u in ipairs(plan.units) do
        local model = recesses[u.kind]
        if model then
            local left,right = model.recess(u)
            if left then list[#list+1] = {left,right,model.head} end
        end
    end
    table.sort(list,function(a,b) return a[1]<b[1] end)
    return list
end

-- The ground floor towards the street in its own paint, with a darker band below and holes for the recesses.
function Walls.street(face,b)
    local plan,k = Plan.of(b),face.kit
    face.color = plan.paint or face.color
    if k.detail>2 then return end
    local top,z,at,dado = 4.12,face.offset,-face.half,plan.dado
    local function strip(left,right,low,high)
        if right-left<0.01 then return end
        local edge = dado and math.min(high,math.max(low,dado.top)) or low
        if edge>low then k:panel((left+right)/2,(low+edge)/2,z,right-left,edge-low,dado.color) end
        k:panel((left+right)/2,(edge+high)/2,z,right-left,high-edge,face.color)
    end
    for _,o in ipairs(k.detail<2 and openings(plan) or {}) do
        strip(at,o[1],face.bottom,top)
        strip(o[1],o[2],o[3],top)
        at = o[2]
    end
    strip(at,face.half,face.bottom,top)
    face.bottom = top
end

-- The band runs on around both corners, the paint of the wall only towards a street.
function Walls.side(face,b,street)
    local plan = Plan.of(b)
    face.color = street and plan.paint or face.color
    if plan.dado and face.kit.detail<3 then face:fill(plan.dado.top,plan.dado.color) end
end

-- The stone base stands 4 cm proud of the wall and breaks off at every recess, just behind its jambs.
function Walls.base(k,b,plan)
    local holes = k.detail<2 and openings(plan) or {}
    local w,d = b.w-0.16,b.d-0.16
    if #holes==0 then return k:box(0,0.22,0,w,0.57,d,stone) end
    k:box(0,0.22,-0.5,w,0.57,d-1,stone)
    local at = -w/2
    local function piece(left,right) k:box((left+right)/2,0.22,d/2-0.5,right-left,0.57,1,stone) end
    for _,o in ipairs(holes) do
        piece(at,o[1]-0.01)
        at = o[2]+0.01
    end
    piece(at,w/2)
end

return Walls
