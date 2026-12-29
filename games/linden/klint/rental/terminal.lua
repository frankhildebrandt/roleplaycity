local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local key = require("games.linden.klint.rental.key")
local steel,iron,ochre = M.iron+0x9b9b91,M.iron+0x303738,M.iron+0x9d672f
local black,green = 0x14191c,0x0173d6b3

local function reader(k)
    k:bevel(0,1.34,0.249,0.593,0.423,0.078,black,0.022)
    Paint.face(k,0,1.34,0.29,0.52,0.352,0x01213e42)
    Paint.face(k,0,1.49,0.292,0.52,0.047,0xce914b)
    Paint.face(k,0,1.216,0.292,0.43,0.042,green)
    for i=0,3 do Paint.face(k,0.077,1.416-i*0.041,0.293,0.224,0.012,0xbbcec3) end
    key(k:at(-0.141,1.36,0.301),0.29)
    k:bevel(0,1.02,0.264,0.54,0.126,0.099,steel,0.022)
    Paint.face(k,0,1.02,0.316,0.407,0.051,black)
    k:box(0,1.058,0.327,0.419,0.009,0.04,green)
    k:bevel(0,0.606,0.226,0.581,0.5,0.045,iron,0.014)
    k:bevel(0,0.606,0.25,0.544,0.466,0.021,steel,0.008)
    for i=1,5 do Paint.face(k,0,0.422+i*0.023,0.263,0.35,0.01,black) end
    for s=-1,1,2 do
        k:rod(s*0.221,0.785,0.26,s*0.221,0.785,0.276,0.016,iron,10)
    end
end

local function kiosk(k)
    k:bevel(0,0.118,0,0.844,0.176,0.61,M.concrete+0x757570,0.039)
    k:bevel(0,1.04,0,0.758,1.708,0.47,iron,0.052,nil,true)
    k:bevel(0,1.805,0.051,0.847,0.206,0.629,ochre,0.05,nil,true)
    k:box(0,1.693,0.286,0.62,0.019,0.112,0x18ffeaaf)
    if k.detail>1 then return end
    for s=-1,1,2 do k:box(s*0.338,1.071,0.228,0.034,1.175,0.018,ochre) end
    reader(k)
end

-- Angle the lockbox towards the driver and keep the illuminated blade facing the street.
return function(k)
    if k.detail==3 then return end
    kiosk(k:at(0,0,0,30))
    k:post(0,1.897,-0.107,0.081,1.467,iron)
    k:bevel(1.11,3.073,-0.107,3.11,0.63,0.218,ochre,0.05,nil,true)
    if k.detail>1 then return end
    key(k:at(-0.016,3.073,0.023))
    k:box(1.124,2.757,-0.107,2.49,0.021,0.132,0x18ffedbd)
    k:rod(0,2.251,-0.107,0.906,2.784,-0.107,0.053,steel,8)
    for s=-1,1,2 do
        k:post(0,2.227+s*0.167,-0.107,0.089,0.058,steel)
    end
end
