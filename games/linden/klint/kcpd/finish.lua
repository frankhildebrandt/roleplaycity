local F = require("games.linden.klint.kcpd.lobby.fittings")
local Ceiling = require("games.linden.klint.fitout.ceiling")
local Finish = {}

local function lay(k,r)
    Ceiling.grid(k,-r.w/2,-r.d/2,r.w/2,r.d/2,0)
end

-- Lay-in ceiling with a supply register, a detector and two sprinklers between four walls.
function Finish.ceiling(b,left,back,right,front)
    local x,z,w,d = (left+right)/2,(back+front)/2,right-left,front-back
    b:part(lay,x,F.ceiling,z,0,{w=w,d=d})
    b:part(Ceiling.diffuser,x+w*0.3,F.ceiling-0.01,z+d*0.28,0)
    b:part(Ceiling.detector,x-w*0.2,F.ceiling-0.01,z-d*0.3,0)
    for s=-1,1,2 do b:part(Ceiling.sprinkler,x+s*w*0.28,F.ceiling-0.01,z-s*d*0.16,0) end
end

-- Carpet or sheet flooring inside a darker border.
function Finish.floor(b,left,back,right,front,color,border)
    local x,z,w,d = (left+right)/2,(back+front)/2,right-left,front-back
    b:box(x,0.003,z,w,0.006,d,border)
    b:box(x,0.005,z,w-0.5,0.008,d-0.5,color)
end

-- Sprinklers, detectors and speakers alternate along the smooth ceiling of a gallery.
function Finish.gallery(b,from,to)
    local kinds = {Ceiling.sprinkler,Ceiling.detector,Ceiling.sprinkler,Ceiling.speaker}
    for i=0,math.floor((to-from)/3) do
        for s=-1,1,2 do b:part(kinds[i%4+1],s*2.3,F.slab,from+i*3,0) end
    end
end

return Finish
