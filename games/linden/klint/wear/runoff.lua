local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")

-- A ragged tide line climbs the pier directly behind the outlet. The dry crust
-- shares the wet edge, so neither surface lies over the other.
return function(k,x,y,z,seed,finish)
    local layer = finish-finish%0x1000000
    local damp,rim = M.concrete+0x534f44,M.concrete+0x9a8f76
    if layer==M.iron then
        damp,rim = M.iron+0x51382b,M.iron+0x885738
    elseif layer==M.exterior(M.brick) then
        damp,rim = M.concrete+0x512f25,M.concrete+0x967358
    end
    local step = 0.045+math.floor(seed/11)%5*0.003
    local a,b = x-3*step,y
    for i=-2,3 do
        local u = x+i*step
        local lift = 0.029+((seed+i*3+i*i)%7)*0.005
        local v = y+(3-math.abs(i))*lift
        k:tri(x,y,z, u,v,z, a,b,z,damp)
        if (seed+i)%3~=0 then
            k:tri(a,b,z, u,v,z, (a+u)/2,(b+v)/2+0.013,z,rim)
        end
        a,b = u,v
    end
    local side = seed%2==0 and 1 or -1
    Paint.face(k,x+2.25*step*side,y+0.103,z,0.023,0.017,rim,26*side)
end
