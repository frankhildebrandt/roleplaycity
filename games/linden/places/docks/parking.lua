local C = require("games.linden.scenery.traces.palette")
local Paint = require("games.linden.scenery.traces.paint")
local Parking = {}
local berth, spacing = -12.64, 4.42

-- Four pull-through bays for the trucks that players bring.
function Parking.build(site)
    site:box(-29.59,3.85,9.95, 0.26,7.7,0.26,C.coal)
    site:label("P",-29.59,3.4,10.22, 0.98,C.cream)
    site:light(-28.14,7.36,9.95, 14,0xffdbac,1.38,true)
end

function Parking.draw(k)
    k:box(-28.67,7.64,9.95, 2.14,0.146,0.23,C.coal)
    if k.detail > 2 then return end
    k:box(-28.14,7.49,9.95, 1.09,0.22,0.58,0x18ffedac)
    k:box(-29.59,3.4,10.132, 1.18,1.39,0.112,C.blue)
    for i = 0, 4 do
        local x = berth + (0.5-i)*spacing
        Paint.sheet(k,x,0.042,0, 0.147,17.92,C.cream)
        for side = -1, 1, 2 do Paint.sheet(k,x,0.043,side*8.95, 1.4,0.141,C.cream) end
    end
    if k.detail > 0 then return end
    for i = 0, 3 do
        local x = berth - i*spacing
        Paint.stroke(k,0.038,0.16,C.cream,{x-0.64,7.9, x,7.3, x+0.64,7.9})
        Paint.sheet(k,x,0.037,8.05, 0.158,1.49,C.cream)
    end
end

return Parking
