local P = require("games.linden.klint.motors.highside.palette")
local M = require("games.linden.scenery.materials")
local Parts = require("games.linden.klint.motors.highside.parts")
local signet = require("games.linden.klint.motors.highside.signet")
local Counter = {width=3.5,height=1.05}
local w,h = Counter.width,Counter.height

-- Ribbed sheet steel on an orange foot, a thick oak top and a glazed case at the left end.
function Counter.draw(k)
    k:box(0,0.06,0,w-0.12,0.12,0.6,P.black)
    k:box(0,0.56,0,w,0.88,0.66,P.slate)
    k:box(0,0.145,0.335,w+0.01,0.05,0.02,P.orange)
    k:bevel(0.5,h-0.03,0.02,w-0.96,0.07,0.84,P.oak,0.014)
    k:bevel(-1.28,h-0.25,0.02,0.92,0.03,0.78,P.iron,0.006)
    for s=-1,1,2 do k:box(-1.28,h-0.02,0.02+s*0.38,0.92,0.44,0.012,M.pane+0xeaf1f0) end
    k:box(-1.734,h-0.02,0.02,0.012,0.44,0.76,M.pane+0xeaf1f0)
    k:box(-1.28,h+0.205,0.02,0.94,0.014,0.8,M.pane+0xf2f7f6)
    for s=-1,1,2 do
        for t=-1,1,2 do k:box(-1.28+s*0.46,h-0.02,0.02+t*0.385,0.022,0.46,0.022,P.iron) end
    end
    for i=0,40 do
        if k.detail==0 then k:rod(-w/2+0.05+i*0.085,0.18,0.334,-w/2+0.05+i*0.085,0.78,0.334,0.016,P.slate,6) end
    end
    if k.detail>0 then return end
    k:bevel(0.72,0.5,0.348,0.86,0.5,0.03,P.black,0.01)
    signet(k:at(0.69,0.47,0.375),0.3,P.ink,P.cream)
    k:box(-1.28,h+0.19,0.02,0.84,0.01,0.03,0x01ffe6c0)
    for i=0,2 do Parts.carburettor(k,-1.58+i*0.14,h-0.235,-0.1) end
    for i=0,3 do Parts.piston(k,-1.14+i*0.11,h-0.08,-0.16) end
end

return Counter
