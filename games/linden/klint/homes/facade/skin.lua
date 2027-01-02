local Sills = require("games.linden.klint.homes.facade.sills")
local M = require("games.linden.scenery.materials")
local Openings = require("games.linden.klint.homes.openings")
local Pictures = require("games.linden.klint.homes.pictures")
local Rooms = require("games.linden.klint.window_rooms")
local Paints = require("games.linden.klint.houses.front.paints")
local curtain = require("games.linden.klint.houses.front.curtain")
local Skin = {}
local shops = Rooms.plan({style="quay"})
local iron = M.iron+0x343b3c

local function display(b,plan,face,list)
    if plan.level~=0 or face.upright then return end
    for _,s in ipairs(plan.spaces) do
        if s.kind=="solid" and math.abs(s[face.key]-face.at)<0.01 then
            local bays = math.max(1,math.floor((s.x2-s.x1)/2.7+0.5))
            local gap = (s.x2-s.x1)/bays
            for i=1,bays do
                local at = s.x1+(i-0.5)*gap
                list[#list+1] = {from=at-gap/2+0.32,to=at+gap/2-0.32,low=0.62,high=2.96,display=true}
            end
        end
    end
end

-- Windows, doors and shop bays of one storey on one face, from left to right.
function Skin.holes(b,level,face,shop)
    local plan,y,list = b.plans[level],b.heights[level],{}
    for _,o in ipairs(plan.openings) do
        if o.face==face.name then list[#list+1] = {from=o.at-o.width/2,to=o.at+o.width/2,low=o.low,high=o.high,space=o.space} end
    end
    for _,d in ipairs(plan.doors) do
        local on,along = d.upright and d.x or d.z,d.upright and d.z or d.x
        if d.upright==(face.upright or false) and math.abs(on-face.at)<0.01 then
            local half = (d.wide or d.width)/2
            list[#list+1] = {from=along-half,to=along+half,low=y,high=y+(d.height or 2.12),door=d}
        end
    end
    if not shop then display(b,plan,face,list) end
    table.sort(list,function(p,q) return p.from<q.from end)
    return list
end

local function put(k,face,from,to,low,high,color,out)
    if to-from<0.01 or high-low<0.01 then return end
    local at = face.at+(face.at<0 and -1 or 1)*(out or 0)
    local middle = (from+to)/2
    if face.upright then k:panel(at,(low+high)/2,middle,to-from,high-low,color,true)
    else k:panel(middle,(low+high)/2,at,to-from,high-low,color) end
end
Skin.panel = put

local function trim(k,face,o,color)
    local out = face.at<0 and -1 or 1
    local function bar(from,to,low,high,depth)
        local w,x,z = to-from,(from+to)/2,face.at+out*depth/2
        if face.upright then k:box(z,(low+high)/2,x,depth,high-low,w,color)
        else k:box(x,(low+high)/2,z,w,high-low,depth,color) end
    end
    bar(o.from-0.1,o.to+0.1,o.high,o.high+0.14,0.09)
    if o.door then return end
    bar(o.from-0.12,o.to+0.12,o.low-Sills.height,o.low,Sills.depth)
end

-- From afar lintel and sill are flat.
local function flat(k,face,o,color)
    put(k,face,o.from-0.1,o.to+0.1,o.high,o.high+0.14,color,0.05)
    if not o.door then put(k,face,o.from-0.12,o.to+0.12,o.low-Sills.height,o.low,color,0.05) end
end

local function frame(k,face,o,color)
    if k.detail<2 then trim(k,face,o,color) elseif k.detail==2 then flat(k,face,o,color) end
end

-- Walled-up windows divide a long stretch of wall without rooms behind it, where the colours name their bricks.
local function blind(k,b,face,from,to,colors)
    if not colors.blind or face.name=="front" then return end
    local count = math.floor((to-from)/2.9)
    for i=1,count do
        local at,y = from+(i-0.5)*(to-from)/count,b.heights[0]
        local o = {from=at-0.6,to=at+0.6,low=y+0.86,high=y+2.24}
        put(k,face,o.from,o.to,o.low,o.high,colors.blind,0.02)
        frame(k,face,o,colors.trim)
    end
end

local function pane(k,b,level,face,o,index)
    put(k,face,o.from,o.to,o.low,o.high,o.display and Rooms.tint(shops,b.seed+index*7+math.floor(face.at*3))
        or Pictures.tint(b,level,o.space))
    if k.detail>2 then return end
    local middle = (o.from+o.to)/2
    put(k,face,middle-0.03,middle+0.03,o.low,o.high,iron,0.02)
    if k.detail>1 then return end
    put(k,face,o.from,o.to,o.high-0.62,o.high-0.57,iron,0.02)
end

-- Three in five shops below ordinary flats have closed for the day, with its rollers down or halfway.
local function closing(k,b,face,o,index)
    local seed = b.seed+index*23
    if k.detail>2 or face.at<0 or b.shared or b.style=="luxury" or seed%5<2 then return end
    local low = seed%5==2 and o.low+1.05 or o.low
    curtain(k,{seed=seed,curtain=Paints.curtain[b.seed%#Paints.curtain+1]},(o.from+o.to)/2,face.at+0.01,low,o.high,o.to-o.from,0)
end

-- A strip of wall around the openings that the floor plan has on this face.
-- Close by a doorway is a real hole, from afar it is a painted door.
function Skin.face(k,b,level,face,low,high,colors,shop)
    local at,half = face.from or -face.span/2,face.to or face.span/2
    local wall = colors.wall
    for i,o in ipairs(Skin.holes(b,level,face,shop)) do
        put(k,face,at,o.from,low,high,wall)
        blind(k,b,face,at,o.from,colors)
        put(k,face,o.from,o.to,low,math.max(low,o.low),wall)
        put(k,face,o.from,o.to,o.high,high,wall)
        if not o.door then
            pane(k,b,level,face,o,level*13+i)
            if o.display then closing(k,b,face,o,i) end
        elseif k.detail>1 then put(k,face,o.from,o.to,math.max(low,o.low),o.high,o.door.style=="terrace" and M.glass+0x3a474c or iron) end
        frame(k,face,o,colors.trim)
        at = o.to
    end
    put(k,face,at,half,low,high,wall)
    blind(k,b,face,at,half,colors)
    if k.detail==0 and level==0 and face.name=="front" and not b.host then Sills.draw(k,b,colors) end
end

function Skin.storey(k,b,level,low,high,colors,shop)
    for _,face in ipairs(Openings.faces(b,level)) do
        if not (b.shared and b.shared[face.name]) then
            Skin.face(k,b,level,face,low,high,colors,shop and face.name=="front")
        end
    end
end

return Skin
