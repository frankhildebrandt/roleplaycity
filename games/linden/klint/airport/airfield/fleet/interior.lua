local M = require("games.linden.scenery.materials")
local Parts = require("games.linden.klint.airport.airfield.fleet.parts")
local vinyl,plastic,cloth = 0x2b2c2d,0x34393a,M.wear+0x59666a

local function seat(k,x)
    k:box(x,1.5,2.96,0.52,0.4,0.54,vinyl)
    Parts.block(k,x,2.0,2.7,0.5,0.66,0.15,vinyl,0.05)
    if k.detail>0 then return end
    k:bevel(x,2.43,2.69,0.28,0.18,0.1,vinyl,0.035)
    k:box(x,1.703,2.97,0.36,0.014,0.38,cloth)
    k:box(x,2.03,2.777,0.32,0.46,0.008,cloth)
end

-- Seats, dashboard and a flat steering wheel stand behind the clear panes.
return function(k)
    for side=-1,1,2 do seat(k,side*0.62) end
    Parts.block(k,0,1.84,3.92,2.2,0.24,0.4,plastic,0.05)
    if k.detail>0 then return end
    k:box(0,1.55,3.98,2.1,0.42,0.24,Parts.dark)
    k:rod(0.62,1.76,3.78,0.62,2.02,3.5,0.03,Parts.dark,5)
    k:loop(0.62,2.03,3.48,0.22,0.2,0.016,Parts.seal,false,10)
    for side=-1,1,2 do k:rod(0.62,2.02,3.49,0.62+side*0.2,2.03,3.48,0.018,Parts.dark,3) end
    k:box(0.62,1.98,3.88,0.42,0.09,0.12,Parts.dark)
end
