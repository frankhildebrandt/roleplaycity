-- Flat roofs of the old town inside the stone edge of their walls. Chimney, timber tank and stepped gable stay free.
local top = require("games.linden.klint.rooftops")
local Oldtown = {}

local function chimney(b)
    return {x=b.w/4,z=-b.d/4,w=1.4,d=1.7}
end

function Oldtown.flat(k,b,color,p)
    local blocked = {chimney(b)}
    if p.fixture=="tank" then blocked[2] = {x=-b.w*0.21,z=b.d*0.14,w=3.6,d=3.6} end
    top(k,{x=0,z=0,w=b.w-0.3,d=b.d-0.3},b.h+0.18,"oldtown",b.seed,{wall=color,trim=p.trim},blocked)
end

-- The gable stands at the front. Its box ends at the height of the slab, which the horizon leaves out.
function Oldtown.stepped(k,b,color,p)
    top(k,{x=0,z=-0.3,w=b.w-0.1,d=b.d-0.9},k.detail<3 and b.h+0.445 or b.h,"oldtown",b.seed,{wall=color,trim=p.trim},{chimney(b)})
end

return Oldtown
