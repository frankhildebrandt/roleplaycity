-- Ship plates on timbers, sorted by thickness. The top sheets slid apart when the magnet let go.
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local sheets = M.palette(M.iron,{0x6e4636,0x5f5a54,0x7a4c38,0x54504c})
local timber, chalk = M.planks+0x5b4836, M.chalk+0xc9c3b2
local Stock = {w=6.4, d=2.7, h=0.85}

function Stock.draw(k,seed)
    for i = -1,1 do k:box(i*2.4,0.09,0,0.2,0.18,2.6,timber) end
    if k.detail > 1 then return k:box(0,0.48,0,6.1,0.6,2.4,sheets[seed%4+1]) end
    for i = 0,5 do
        local slip = i > 3 and i*0.03 or 0
        local x,z = ((seed+i*5)%7-3)*0.02+slip,((seed+i*3)%5-2)*0.02-slip
        k:box(x,0.23+i*0.1,z,6.1,0.085,2.4,sheets[(seed+i)%4+1],i > 3 and (i-3)*0.8 or 0)
    end
    if k.detail > 0 then return end
    Paint.sheet(k,1.6,0.777,0.3,0.9,0.05,chalk,24)
    Paint.sheet(k,1.9,0.777,0.5,0.7,0.05,chalk,-52)
    for s = -1,1,2 do k:box(s*1.5,0.86,-0.7,0.16,0.14,0.24,M.iron+0x8b8f88,10) end
end

return Stock
