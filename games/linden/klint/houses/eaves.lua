-- How the walls of the lower houses end at the sky. Every kind is the same from each distance, so the outline never changes.
local M = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Masonry = require("games.linden.klint.houses.masonry")
local Rooms = require("games.linden.klint.window_rooms")
local Wall = require("games.linden.scenery.buildings.wall")
local Crown = require("games.linden.klint.houses.gilt.crown")
local Eaves = {}
local louvres,felt = M.iron+0x3b4246,M.iron+0x3a4144
local kinds = {
    tenement={"cornice","stepped","cornice","parapet"}, estate={"parapet","cornice"}, loft={"stepped","parapet","cornice"},
    quay={"parapet","cornice","stepped"},
}

-- Four blocks around the roof. The ones along the street fill the corners.
local function ring(k,w,d,y,h,thick,color)
    for s=-1,1,2 do
        k:box(0,y+h/2,s*(d-thick)/2,w,h,thick,color)
        k:box(s*(w-thick)/2,y+h/2,0,thick,h,d-2*thick,color)
    end
end

function Eaves.parapet(k,b,color,trim,y,h)
    y,h = y or b.h,h or 0.95
    ring(k,b.w-0.08,b.d-0.08,y,h,0.4,color)
    ring(k,b.w+0.14,b.d+0.14,y+h,0.2,0.54,trim)
end

-- Paired houses stand 34 centimetres apart, so a narrow one keeps its cornice to the front and the rear.
function Eaves.cornice(k,b,color,trim)
    local reach = b.w<18 and 0.14 or 1.1
    ring(k,b.w+reach,b.d+1.1,b.h-0.34,0.58,1.2,trim)
    Eaves.parapet(k,b,color,trim,b.h+0.24,0.55)
end

-- A raised field in the middle and a post at each corner.
function Eaves.stepped(k,b,color,trim)
    Eaves.parapet(k,b,color,trim)
    local y = b.h+1.15
    for s=-1,1,2 do
        local z = s*(b.d/2-0.26)
        k:box(0,y+0.5,z,b.w*0.36,1,0.44,color)
        k:box(0,y+1.1,z,b.w*0.36+0.3,0.2,0.68,trim)
        for t=-1,1,2 do k:box(t*(b.w/2-0.5),y+0.3,z,1.1,0.6,0.64,trim) end
    end
end

-- One storey set back behind a terrace. Its panes show rooms only where nobody can walk in.
local function storey(k,b,color,trim,inset,y)
    local w,d,high = b.w-2*inset,b.d-2*inset,y+3.5
    local plan = (k.detail<2 or b.fine) and not b.residents and Rooms.plan(b)
    for s=-1,1,2 do
        for i,face in ipairs({Wall.new(k,w,s*d/2,color),Wall.new(Frame.turn(k),d,s*w/2,color)}) do
            local count = math.max(3,math.floor(face.half*2/3.4))
            local gap = 2*face.half/count
            face.bottom = y
            face:row(y+1.85,1.9,count,gap,gap*0.7,function(_,col)
                if b.residents then return louvres end
                local key = b.seed+math.floor(col*11+y)+s*19+i*43
                return plan and Rooms.tint(plan,key) or (key%3==0 and M.lit or M.glass)+0x3e4e53
            end)
            face:fill(high)
        end
    end
    k:box(0,high+0.13,0,w+0.9,0.26,d+0.9,trim)
    k:box(0,high+0.29,0,w+0.5,0.06,d+0.5,felt)
    return high+0.32
end

-- High houses end in one or two storeys that step back.
function Eaves.attic(k,b,color,trim)
    Eaves.parapet(k,b,color,trim)
    local y = storey(k,b,color,trim,2.7,b.h)
    return b.h>42 and b.w>=34 and b.d>=26 and storey(k,b,color,trim,5.4,y) or y
end

-- Gives the height on which the lift house and the tanks stand.
function Eaves.draw(k,b,color)
    if b.style=="luxury" then return Crown.draw(ring,k,b,color) end
    local list = kinds[b.style]
    if not list then return b.h end
    local tall = b.style=="estate" and b.h>34 and b.w>=20 and b.d>=17
    local kind = tall and "attic" or list[math.floor(b.seed/13)%#list+1]
    return Eaves[kind](k,b,color,Masonry.scheme(b).trim) or b.h
end

return Eaves
