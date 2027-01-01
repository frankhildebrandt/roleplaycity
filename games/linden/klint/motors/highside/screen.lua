local P = require("games.linden.klint.motors.highside.palette")
local M = require("games.linden.scenery.materials")
local height,sill = 2.7,0.92

local function frame(k,w)
    k:box(0,0.45,0,w,0.9,0.14,P.slate)
    k:box(0,0.62,0,w+0.002,0.05,0.146,P.orange)
    k:box(0,(height+sill)/2,0,w,height-sill,0.02,M.pane+0xd9e6e6)
    k:box(0,sill,0,w+0.06,0.05,0.2,P.iron)
    k:box(0,height,0,w+0.06,0.08,0.12,P.iron)
    k:box(0,2.05,0,w,0.045,0.07,P.iron)
    local n = math.ceil(w/1.25)
    for i=0,n do k:box((i/n-0.5)*w,(height+sill)/2,0,0.055,height-sill,0.09,P.iron) end
end

-- A glazed screen between workshop and shop. It runs along Z and blocks the way over its full height.
return function(b,x,z,length)
    b:part(function(k,u,v) if k.detail<=1 then frame(k:at(u,0,v,90),length) end end,x,z)
    b:solid(x,height/2,z,0.16,height,length)
end
