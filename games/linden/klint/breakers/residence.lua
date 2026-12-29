local villa = require("games.linden.klint.breakers.villa")
local apartments = require("games.linden.klint.breakers.apartments")
local M = require("games.linden.scenery.materials")
local stone = M.flags+0xa19a8c

local function garden(k,b)
    local p = b.palette
    local depth = b.path.d
    local f = b.d/2
    local side = b.seed%2==1 and 1 or -1
    local width,center = b.path.w,b.path.center
    k:box(center,-0.165,f+depth/2,width,0.54,depth,stone)
    if k.detail>0 then return end
    for i=1,math.floor(depth/1.32) do
        k:box(center,0.108,f+i*1.32,width,0.006,0.019,p.metal)
    end
    for i=-1,1,2 do
        if not b.garage or i==side then
            local w = b.w*0.31
            local x,z = i*(b.w/2-w/2-0.4),f+1.15
            k:bevel(x,0.18,z,w,0.56,0.85,p.stone,0.04)
            for j=-2,2 do
                k:ball(x+j*w*0.18,0.61,z,0.44,M.leaves+0x3c5636,0.47+(j+3)%3*0.11)
            end
            k:box(x-i*(w/2+0.18),0.49,z,0.16,1.04,0.16,p.metal)
            k:box(x-i*(w/2+0.18),0.93,z,0.17,0.08,0.17,0x18ffcd85)
        end
    end
end

return function(k,b)
    if b.interior and k.detail<2 then b.interior.draw(k)
    elseif b.home=="villa" then villa(k,b) else apartments(k,b) end
    if k.detail<2 then garden(k,b) end
end
