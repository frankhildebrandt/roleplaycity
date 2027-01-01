local Safety = require("games.linden.klint.fitout.safety")
local Boards = require("games.linden.klint.fitout.boards")
local Equipment = require("games.linden.klint.hospital.equipment")

local steel,dark = 0x8f9a9c,0x2b3235

-- Steel cabinet with a keypad for the controlled drugs, a record book on its shelf.
local function safe(k)
    k:box(0,0.06,0,0.72,0.12,0.5,dark)
    k:box(0,0.86,0,0.76,1.48,0.54,steel)
    k:box(0,0.9,0.275,0.66,1.3,0.02,0xa5afb0)
    k:box(0.22,0.98,0.29,0.1,0.17,0.014,dark)
    k:rod(0.22,0.74,0.285,0.22,0.74,0.335,0.045,dark,10)
    k:box(-0.1,1.625,0,0.3,0.04,0.22,0x8c3b34)
    if k.detail>0 then return end
    for i=0,8 do k:box(0.19+i%3*0.03,1.01-math.floor(i/3)*0.035,0.299,0.02,0.02,0.006,0xd9dcd6) end
    k:box(0.22,1.045,0.299,0.07,0.014,0.004,0x01ff4b3a)
end

-- The ward nurses collect their rounds here. Vaccines stay cold and the controlled drugs are in the safe.
return function(b,x,z,wall)
    for i=0,3 do b:prop("krankenhaus_schrank",x-3.2+i*1.26,z-4.4) end
    b:prop("polizei_kuehlschrank",x+2.1,z-4.35)
    b:prop("polizei_kuehlschrank",x+2.9,z-4.35)
    b:part(safe,x-4.48,0,z+1.6,90)
    b:solid(x-4.48,0.8,z+1.6,0.54,1.6,0.76)
    for s=-1,1,2 do b:prop("krankenhaus_rollwagen",x+s*0.62-0.6,z+0.2,90-s*90) end
    b:prop("krankenhaus_schale",x-1.22,z+0.2,0,0.942)
    b:prop("krankenhaus_schrank",x-4.45,z-1.2,90)
    b:part(Equipment.linenCart,x-4.2,0,z+3.4,90,2)
    b:solid(x-4.2,0.75,z+3.4,0.56,1.5,1.08)
    wall:part(Safety.gloves,-1.6)
    wall:part(Boards.status,0.2,{w=1.9,h=1,color=b.color,seed=8})
    wall:part(Equipment.workstation,2,nil,0.45)
    wall:block(2,0.45,0.5,1.5,0.5)
end
