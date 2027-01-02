local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local soot = M.concrete+0x4b443b
local Age = {}

-- Rain leaves the two ends of a sill first and draws soot down the wall below them.
function Age.runs(k,x,y,z,w,seed)
    for s=-1,1,2 do
        local u,h = x+s*(w/2+0.06),0.34+(seed+s*3)%7*0.11
        k:tri(u-0.07,y,z+0.012,u+(seed%3-1)*0.02,y-h,z+0.012,u+0.07,y,z+0.012,soot)
    end
end

-- A mason has closed a former crack with bricks of another batch. The patch keeps the steps of the bond.
function Age.patch(k,b,p,z)
    local seed = b.seed
    local side = seed%2==0 and 1 or -1
    local x,y = side*(b.w/2-1.3-seed%5*0.11),5.3+seed%math.max(1,b.floors-2)*3.1+1.55
    local color = M.exterior(M.brick)+(p.wall%0x1000000>0x909090 and 0x8a8478 or 0x6a5347)
    for i=0,2 do
        Paint.face(k,x+(i-1)*0.34*side,y-0.42+i*0.42,z+0.021,1.5-i*0.24,0.42,color)
    end
end

return Age
