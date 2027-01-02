local Equipment = require("games.linden.klint.hospital.equipment")
local Furnish = {}
local oak,white = 0xa97c4d,0xe6e6de

-- Patient lockers close the back of a bed wall.
function Furnish.lockers(k)
    for i=-1,1 do
        k:box(i*0.7,1.16,0.01,0.67,2.02,0.02,oak)
        if k.detail==0 then
            k:box(i*0.7+0.25,1.16,0.03,0.02,0.22,0.025,0xaab0ad)
            k:box(i*0.7,1.9,0.022,0.14,0.05,0.004,white)
        end
    end
end

-- Visitors borrow a wheelchair beside the entrance and return it there.
local function wheelchairs(b)
    for i=0,2 do
        local x = 37.3+i*0.82
        b:part(Equipment.wheelchair,x,0,43.95,180)
        b:solid(x,0.48,43.95,0.62,0.95,0.9)
    end
end

function Furnish.lobby(b)
    wheelchairs(b)
    b:prop("autohaus_prospektstaender_en",22.34,37.2,90)
    b:prop("klint_bild_gezeiten",22.12,40,90,1.45)
end

-- Two rows of seats back to back in the middle of the hall, clear of both walking lines.
function Furnish.waiting(b)
    for s=-1,1,2 do
        for i=-2,2 do b:prop("krankenhaus_wartestuhl",24+i*0.82,30.9+s*0.44,90-s*90) end
        b:prop("krankenhaus_gruenpflanze",24+s*2.35,30.9)
    end
end

return Furnish
