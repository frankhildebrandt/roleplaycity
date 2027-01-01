local Flight = require("games.linden.klint.homes.flight")
local Kinds = require("games.linden.klint.homes.kinds")
local M = require("games.linden.scenery.materials")
local Walls = require("games.linden.klint.homes.walls")
local linen = require("games.linden.klint.homes.facade.linen")
local Deck = {}
local iron,zinc = M.iron+0x2f3637,M.iron+0x7a817f
local slab = M.exterior(M.concrete)+0x9a958a
local styles = {
    luxury={slab=M.concrete+0xc6b79f,rail=iron,bars=true},
    estate={slab=slab,rail=iron,panel=M.iron+0x7d8580},
    quay={slab=slab,rail=iron,bars=true},
    gallery={slab=slab,rail=zinc,bars=true},
    motel={slab=slab,rail=M.lacquer+0x2f6f70,bars=true},
}

local function holds(e,d)
    local inside,along = Walls.holds(e,d)
    return inside and along
end

local function along(k,e,from,to,y,h,thick,color)
    if to-from<0.02 then return end
    local middle = (from+to)/2
    if e.upright then k:box(e.at,y+h/2,middle,thick,h,to-from,color)
    else k:box(middle,y+h/2,e.at,to-from,h,thick,color) end
end

local function balustrade(k,e,y,style)
    along(k,e,e.from,e.to,y+1.02,0.06,0.07,style.rail)
    if style.panel then along(k,e,e.from,e.to,y+0.14,0.76,0.03,style.panel)
    else along(k,e,e.from,e.to,y+0.1,0.04,0.04,style.rail) end
    if k.detail>0 then return end
    local span = e.to-e.from
    local count = math.max(1,math.ceil(span/(style.panel and 1.2 or 0.14)))
    for i=0,count do
        local at = e.from+0.02+(span-0.04)*i/count
        along(k,e,at-0.012,at+0.012,y+0.02,1.02,0.024,style.rail)
    end
end

-- Where two parapets meet, the one along the street fills the whole corner and the other one ends at its face.
local function corner(plan,e,at)
    for _,o in ipairs(plan.walls) do
        if o.kind=="rail" and o.upright~=e.upright and math.abs(o.at-at)<0.01
            and (math.abs(o.from-e.at)<0.01 or math.abs(o.to-e.at)<0.01) then return e.upright and -1 or 1 end
    end
    return 0
end

local function parapet(k,plan,e,y,wall,cap)
    local from,to = corner(plan,e,e.from),corner(plan,e,e.to)
    along(k,e,e.from-0.1*from,e.to+0.1*to,y,1.02,0.2,wall)
    along(k,e,e.from-0.15*from,e.to+0.15*to,y+1.02,0.09,0.3,cap)
end

-- Solid parapets surround the roof, open railings everything else.
local function edge(k,b,plan,e,style,roof,cap)
    local a,c = e.a,e.b
    for _,s in ipairs({a or c,c or a}) do
        if s.kind=="solid" or s.kind=="garden" or s.kind=="landing" then return end
    end
    for _,d in ipairs(plan.doors) do if holds(e,d) then return end end
    local y = b.heights[plan.level]
    if roof then
        parapet(k,plan,e,y,roof,cap or slab)
    else
        balustrade(k,e,y,style)
        if k.detail==0 and plan.level==1 and not e.upright and not c and a.kind=="balcony" and e.at>0 then
            linen(k,e,y+1.08)
        end
    end
end

function Deck.style(b)
    return styles[b.skin=="motel" and "motel" or b.layout=="gallery" and "gallery" or b.style] or styles.estate
end

-- Balconies, walkways and outer stairs exactly where the floor plan has them. The parapet of a roof takes the colour of
-- its wall and, where the house has one, of its coping.
function Deck.draw(k,b,level,roof,cap)
    local plan,style = b.plans[level],Deck.style(b)
    local y = b.heights[level]
    for _,s in ipairs(plan.spaces) do
        if (s.kind=="balcony" or s.kind=="gallery") and level>0 then
            k:box((s.x1+s.x2)/2,y-0.1,(s.z1+s.z2)/2,s.x2-s.x1,0.2,s.z2-s.z1,style.slab)
        end
    end
    if k.detail>1 then return end
    if level>0 then
        for _,e in ipairs(plan.walls) do
            if e.kind=="rail" then edge(k,b,plan,e,style,roof,cap) end
        end
    end
    for _,f in ipairs(plan.flights) do
        if b.exterior[f] then
            Flight.draw(function(x,h,z,w,t,d,color) k:box(x,h,z,w,t,d,color) end,b,f,true)
            Deck.stringers(k,b,f)
        end
    end
end

-- A mesh fence follows the outer edge of a steel stair over its full height.
function Deck.stringers(k,b,f)
    local low,high = b.heights[f.lower],b.heights[f.upper]
    local x1,x2,back = f.x-f.half-0.11,f.x+f.half+0.11,f.z-f.side*(f.length-0.04)
    for _,x in ipairs({x1,x2}) do
        for i=0,6 do
            local z = f.z-f.side*(0.04+(f.length-0.08)*i/6)
            k:box(x,(low+high)/2+0.5,z,0.05,high-low+1,0.05,iron)
        end
        for i=1,3 do k:box(x,low+(high-low+1)*i/3,(f.z+back)/2,0.03,0.04,f.length,zinc) end
    end
    for i=1,3 do k:box(f.x,low+(high-low+1)*i/3,back,x2-x1,0.04,0.03,zinc) end
end

-- The stair head and the lift room stand on the roof as small houses of their own.
function Deck.heads(k,b,level,wall)
    local plan,y = b.plans[level],b.heights[level]
    local h = b:ceiling(level)+0.2
    for _,e in ipairs(plan.walls) do
        if e.kind=="wall" and not (Walls.indoor(e.a) and Walls.indoor(e.b)) then
            local out = Walls.indoor(e.a) and 1 or -1
            local face = {at=e.at+out*0.02,upright=e.upright}
            local at = e.from
            for _,d in ipairs(plan.doors) do
                local x = holds(e,d)
                if x then
                    along(k,face,at,x-d.width/2,y,h,0.05,wall)
                    along(k,face,x-d.width/2,x+d.width/2,y+2.12,h-2.12,0.05,wall)
                    at = x+d.width/2
                end
            end
            along(k,face,at,e.to,y,h,0.05,wall)
        end
    end
    for _,s in ipairs(plan.spaces) do
        local x,z,w,d = (s.x1+s.x2)/2,(s.z1+s.z2)/2,s.x2-s.x1,s.z2-s.z1
        if s.kind=="solid" then k:box(x,y+h/2,z,w,h,d,wall) end
        if not Kinds[s.kind].outdoor then k:box(x,y+h+0.06,z,w+0.24,0.13,d+0.24,M.asphalt+0x3c4243) end
    end
end

return Deck
