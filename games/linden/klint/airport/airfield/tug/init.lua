local M = require("games.linden.scenery.materials")
local Wheel = require("games.linden.klint.airport.airfield.wheel")
local Shape = require("games.linden.klint.airport.airfield.tug.shape")
local body = require("games.linden.klint.airport.airfield.tug.body")
local cab = require("games.linden.klint.airport.airfield.tug.cab")
local cockpit = require("games.linden.klint.airport.airfield.tug.cockpit")
local ochre,iron = M.iron+0xbd8a34,M.iron+0x353837

-- The same proportions as the full model, once its windows only cover a few pixels.
local function distant(k)
    k:box(-0.03,0.39,0,2.4,0.24,1,iron)
    k:box(-0.36,0.75,0,1.8,0.48,1.42,ochre)
    k:box(0.84,0.75,0,0.62,0.44,1.42,ochre)
    k:box(-0.32,1.37,0,1.06,0.8,1.27,M.glass+0x2b3a3d)
    k:box(-0.3,1.81,0,1.22,0.09,1.4,0xc6c1b1)
    k:post(0.02,1.855,0.36,0.05,0.09,0x18ef9f32,0.043,6)
end

return function(k)
    local wheel = Wheel.make(k,Shape.radius,0.17,5)
    for _,x in ipairs({Shape.front,Shape.rear}) do
        for side=-1,1,2 do wheel(k,x,side*0.612) end
    end
    if k.detail>1 then return distant(k) end
    body(k)
    cab(k)
    cockpit(k)
end
