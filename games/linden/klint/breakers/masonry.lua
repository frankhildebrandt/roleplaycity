local M = require("games.linden.scenery.materials")
local dressed = M.wear
-- Rendered garden walls, arches and name stones of The Breakers share one coping and one plinth.
-- Dressed stone keeps a crisp line, like the slab edges of the houses.
local Masonry = {coping=dressed+0xd2c7b1,plinth=dressed+0xa99f8d,brass=M.lacquer+0x9a7a45,lamp=0x18ffd9a0}
local iron = M.lacquer+0x24282a

function Masonry.wall(k,w,h,d,color)
    k:box(0,h/2-0.2,0,w,h+0.4,d,M.plaster+color)
    k:box(0,h+0.045,0,w+0.08,0.09,d+0.14,Masonry.coping)
    if k.detail<2 then k:box(0,0.1,0,w+0.05,0.3,d+0.06,Masonry.plinth) end
end

-- Low garden wall with a pier at each end, a little deeper than the coping between them.
function Masonry.fence(k,w,h,color)
    Masonry.wall(k,w,h-0.16,0.3,color)
    for s=-1,1,2 do Masonry.wall(k:at(s*(w/2-0.22),0,0),0.44,h+0.14,0.45,color) end
end

local function lantern(k,y,z)
    k:box(0,y,z+0.1,0.2,0.46,0.18,Masonry.lamp)
    if k.detail>1 then return end
    for s=-1,1,2 do k:box(0,y+s*0.25,z+0.11,0.27,0.05,0.25,iron) end
    for s=-1,1,2 do k:box(s*0.11,y,z+0.19,0.025,0.46,0.025,iron) end
end

local function pier(k,p)
    local w,h = p.pier,p.top
    k:box(0,h/2-0.2,0,w,h+0.4,w,M.plaster+p.color)
    k:box(0,0.14,0,w+0.12,0.68,w+0.12,Masonry.plinth)
    k:box(0,p.spring,0,w+0.14,0.16,w+0.14,Masonry.coping)
    for s=0,1 do lantern(k:at(0,0,0,s*180),p.spring*0.68,w/2) end
end

-- Each step gives the underside of the arch at both of its ends.
function Masonry.steps(p)
    local n,list = 14,{}
    for i=1,n do
        local a,c = math.pi*(i-1)/n,math.pi*i/n
        list[i] = {u1=-p.half*math.cos(a),y1=p.spring+p.rise*math.sin(a),u2=-p.half*math.cos(c),y2=p.spring+p.rise*math.sin(c)}
    end
    return list
end

local function face(k,q,z,low1,low2,high1,high2,color)
    k:tri(q.u1,low1,z,q.u2,low2,z,q.u2,high2,z,color)
    k:tri(q.u1,low1,z,q.u2,high2,z,q.u1,high1,z,color)
end

-- A small lamp below the coping washes down over the name.
local function picture(k,size)
    k:box(0,-0.1,0.24,size*0.9,0.05,0.07,Masonry.lamp)
    if k.detail<2 then k:box(0,-0.05,0.22,size,0.06,0.16,iron) end
end

-- The curved opening between both piers. A raised ring follows the edge of the arch.
function Masonry.arch(k,kind,color)
    local p = setmetatable({color=color},{__index=kind})
    local wall,half,ring = M.plaster+color,p.depth/2,p.ring
    for s=-1,1,2 do pier(k:at(s*(p.half+p.pier/2),0,0),p) end
    for _,q in ipairs(Masonry.steps(p)) do
        for s=0,1 do
            local side = k:at(0,0,0,s*180)
            local u = s==0 and q or {u1=-q.u2,y1=q.y2,u2=-q.u1,y2=q.y1}
            face(side,u,half,u.y1,u.y2,p.top,p.top,wall)
            if k.detail<2 then face(side,u,half+0.035,u.y1,u.y2,u.y1+ring,u.y2+ring,Masonry.coping) end
        end
        k:tri(q.u1,q.y1,-half,q.u2,q.y2,-half,q.u2,q.y2,half,wall)
        k:tri(q.u1,q.y1,-half,q.u2,q.y2,half,q.u1,q.y1,half,wall)
    end
    local w = 2*(p.half+p.pier)
    k:box(0,p.top+0.06,0,w+0.2,0.16,p.pier+0.24,Masonry.coping)
    k:box(0,p.top+0.24,0,w-0.3,0.2,p.depth,wall)
    k:box(0,p.top+0.37,0,w-0.16,0.08,p.depth+0.16,Masonry.coping)
    for s=-1,1 do picture(k:at(s*p.text*2.4,p.top,half),p.text) end
end

return Masonry
