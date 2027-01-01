local Kinds = require("games.linden.klint.homes.kinds")
local Walls = require("games.linden.klint.homes.walls")
local Glazing = {}
local bay,post = 2.2,0.06
local full = {living=true,bed=true,hall=true,stair=true,kitchen=true,study=true,spa=true}

-- Every piece of outer wall belongs to one room. The recessed storeys have more than four faces.
function Glazing.outline(b,level)
    b.outlines = b.outlines or {}
    if b.outlines[level] then return b.outlines[level] end
    local list = {}
    for i,e in ipairs(b.plans[level].walls) do
        local a,c = Walls.indoor(e.a),Walls.indoor(e.b)
        if e.kind=="wall" and not (a and c) then
            list[#list+1] = {name="face"..i,at=e.at,upright=e.upright or nil,from=e.from,to=e.to,
                space=a and e.a or e.b,out=a and 1 or -1}
        end
    end
    b.outlines[level] = list
    return list
end

local function free(plan,face,stone)
    local spans,at = {},face.from+post
    local taken = {}
    for _,d in ipairs(plan.doors) do
        local on,along = d.upright and d.x or d.z,d.upright and d.z or d.x
        if (d.upright or nil)==face.upright and math.abs(on-face.at)<0.01 and along>face.from and along<face.to then
            taken[#taken+1] = {along-d.width/2,along+d.width/2}
        end
    end
    taken[#taken+1] = stone
    table.sort(taken,function(p,q) return p[1]<q[1] end)
    for _,t in ipairs(taken) do
        if t[2]>face.from and t[1]<face.to then
            spans[#spans+1] = {at,t[1]}
            at = math.max(at,t[2])
        end
    end
    spans[#spans+1] = {at,face.to-post}
    return spans
end

-- Where stone stands before the wall there is no glass: beside the open frame, at the pier and behind the fireplace.
local function hidden(b,level,face)
    local form = b.form
    if face.upright then
        if form.name=="frame" then return {face.from,face.to} end
        if level==0 and face.space.kind=="living" then return {b.hearth-1.55,b.hearth+1.55} end
    elseif form.name=="pier" and level==1 then return {form.blocks[1].x1,form.blocks[1].x2} end
end

local function add(plan,face,from,to,low,high)
    plan.openings[#plan.openings+1] = {face=face.name,line=face.at,upright=face.upright,at=(from+to)/2,
        width=to-from,low=low,high=high,space=face.space}
end

-- Storey-high panes in even bays. Bathrooms only get a band of glass below the ceiling.
function Glazing.fit(b,plan)
    local y = b.heights[plan.level]
    for _,face in ipairs(Glazing.outline(b,plan.level)) do
        local kind = face.space.kind
        local entrance = kind=="hall" and plan.level==0
        if (full[kind] or kind=="bath") and not entrance and Kinds[kind] then
            for _,span in ipairs(free(plan,face,hidden(b,plan.level,face))) do
                local size = span[2]-span[1]
                if kind=="bath" and size>1.4 then
                    add(plan,face,span[1]+0.45,span[2]-0.45,y+1.8,y+b.glass-0.2)
                elseif kind~="bath" and size>0.45 then
                    local count = math.max(1,math.ceil(size/bay))
                    for i=1,count do
                        add(plan,face,span[1]+size*(i-1)/count,span[1]+size*i/count,y+0.02,y+b.glass)
                    end
                end
            end
        end
    end
end

return Glazing
