local M = require("games.linden.scenery.materials")
local Shower = {}
local stone,teak,steel = M.concrete+0xb9b1a2,M.wear+0xa4845d,0xb9bfc0

-- One pillar serves two guests back to back on a tray of pale stone.
Shower.parts = {{0,0,0.2,0.2,2.28,0}}
Shower.tray = {w=2.9,d=1.3,y=0.16}

function Shower.draw(k)
    local tray = Shower.tray
    k:box(0,tray.y-0.14,0,tray.w,0.28,tray.d,stone)
    k:box(0,1.14,0,0.2,2.28,0.2,teak)
    if k.detail>1 then return end
    k:box(0,2.29,0,0.23,0.025,0.23,steel)
    for side=-1,1,2 do
        k:rod(side*0.1,2.14,0,side*0.58,2.14,0,0.016,steel,7)
        k:post(side*0.58,2.1,0,0.115,0.025,steel,0.115,12)
        k:post(side*0.112,1.08,0,0.033,0.05,steel,0.033,8)
        k:box(side*0.78,tray.y+0.003,0,0.52,0.006,0.05,0x4d5152)
    end
end

return Shower
