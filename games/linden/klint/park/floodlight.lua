local M = require("games.linden.scenery.materials")
local steel, housing, lens = M.iron+0x4b5550, M.iron+0x2e3634, 0x18fff0d2
local height, arm = 6.4, 1.3

-- A steel mast beside the ball court. Two flat lamps on a short arm look down at the painted ground.
local function draw(k)
    k:post(0,0,0, 0.2,0.35,M.concrete+0x7d7b72,0.17,k.detail < 2 and 10 or 5)
    k:post(0,0.3,0, 0.085,height-0.3,steel,0.055,k.detail < 2 and 8 or 4)
    k:rod(0,height-0.5,0, 0,height,arm-0.25, 0.03,steel,5)
    for side = -1, 1, 2 do
        k:box(side*0.34,height,arm, 0.5,0.1,0.38,housing)
        k:box(side*0.34,height-0.055,arm, 0.42,0.02,0.3,lens)
    end
    k:box(0,height,arm-0.2, 1.1,0.06,0.07,steel)
    if k.detail > 0 then return end
    k:box(0,1.25,-0.1, 0.16,0.42,0.1,housing)
    k:box(0,1.25,-0.155, 0.13,0.36,0.01,M.iron+0x5d6a64)
    for i = 0, 3 do k:at(0,0,0,45+i*90):post(0,0.35,0.13, 0.014,0.03,M.iron+0x76523a,0.014,6) end
end

return {0.4,0.4,height,draw = draw,light = {height-0.25,arm,12,0xffeccb,2.3}}
