local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local Paint = require("games.linden.scenery.traces.paint")
local Masonry = require("games.linden.klint.oldtown.masonry")
local slate = M.roof+0x40464b
local depth = 0.78
local Bay = {}

-- Middle and width of the bay window on the front.
function Bay.place(b)
    return (b.seed%2==0 and 1 or -1)*b.w*0.17,math.min(4.4,b.w*0.4)
end

-- A wooden or tin bay stands on a moulded foot and holds one sash per side and storey.
local function square(k,b,p,x,w,color)
    local z,mid,high = b.d/2,(3.95+b.h)/2,b.h-3.95
    k:box(x,mid,z+depth/2,w,high,depth,color)
    for i=2,b.floors do
        local y = 5.5+(i-2)*3.1
        Masonry.ledge(k,x,y-1.42,z+depth,w+0.1,0.24,0.14,p.trim)
        for j=-1,1 do
            local u = x+w*j*0.3
            Paint.face(k,u,y,z+depth+0.012,w*0.27,2.18,p.frame)
            k:panel(u,y,z+depth+0.03,w*0.27-0.13,2.02,Rooms.tint(Rooms.plan(b),b.seed+i*3+j))
            Paint.face(k,u,y+0.28,z+depth+0.052,w*0.27,0.087,p.frame)
        end
    end
    k:box(x,b.h,z+depth/2+0.06,w+0.36,0.37,depth+0.36,slate)
end

-- Three sides of an octagon run from the first floor to the roof.
local function canted(k,b,p,x,w,color)
    local z,mid,high = b.d/2,(3.95+b.h)/2,b.h-3.95
    local cheek = w*0.22
    local slope = math.sqrt(cheek^2+depth^2)
    local turn = math.deg(math.atan2(depth,cheek))
    local sides = {{k:at(x,0,z+depth),w-2*cheek,0}}
    for s=-1,1,2 do sides[#sides+1] = {k:at(x+s*(w-cheek)/2,0,z+depth/2,s*turn),slope,s} end
    for _,side in ipairs(sides) do
        local face,width,s = side[1],side[2],side[3]
        face.b,face.panel = k.b,k.panel
        Paint.face(face,0,mid,0,width,high,color)
        for i=2,b.floors do
            local y,open = 5.5+(i-2)*3.1,width-0.34
            Masonry.ledge(face,0,y-1.42,0,width+0.06,0.24,0.1,p.trim)
            Paint.face(face,0,y,0.012,open+0.14,2.12,p.frame)
            face:panel(0,y,0.03,open,1.98,Rooms.tint(Rooms.plan(b),b.seed+i*3+s))
            Paint.face(face,0,y+0.06,0.05,open,0.08,p.frame)
        end
    end
    local function lid(y,up,tint)
        local a,c,d = w/2+0.1,w/2-cheek+0.06,z+depth+0.12
        for _,t in ipairs({{-a,z,a,z,c,d},{-a,z,c,d,-c,d}}) do
            if up then k:tri(x+t[1],y,t[2],x+t[5],y,t[6],x+t[3],y,t[4],tint)
            else k:tri(x+t[1],y,t[2],x+t[3],y,t[4],x+t[5],y,t[6],tint) end
        end
    end
    lid(b.h+0.02,true,slate)
    lid(3.95,false,p.trim)
end

function Bay.draw(k,b,p)
    local x,w = Bay.place(b)
    local seed = math.floor(b.seed/31)
    local color = seed%3==0 and p.paint or p.trim
    if seed%2==0 then canted(k,b,p,x,w,color) else square(k,b,p,x,w,color) end
end

return Bay
