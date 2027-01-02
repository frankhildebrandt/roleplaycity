local Build = require("games.linden.klint.hospital.build")
local OnCall = {}
local x,z = 16.5,40

-- Two bunks on each side. They join the world after every other building, so older beds keep their numbers.
function OnCall.install(objects)
    local b = Build.new(5)
    for s=-1,1,2 do
        for _,v in ipairs({-1.9,1.9}) do b:prop("eigenheim_kojenbett",x+s*4.15,z+v,-s*90) end
    end
    b:install(objects)
end

-- Curtains part the bunks. Lockers, phone and coffee wait beside the door.
function OnCall.furnish(b,_,_,wall)
    for s=-1,1,2 do
        b:prop("krankenhaus_trennwand",x+s*4,z)
        for _,v in ipairs({-3.05,3.05}) do
            b:prop("krankenhaus_nachttisch",x+s*4.95,z+v,-s*90)
            b:prop("polizei_schreibtischlampe",x+s*5,z+v,-s*90,0.797)
        end
    end
    b:prop("krankenhaus_tisch",x,z+0.6)
    b:prop("krankenhaus_zeitschrift_en",x+0.12,z+0.68,24,0.537)
    b:prop("krankenhaus_becher",x-0.2,z+0.45,0,0.537)
    for s=-1,1,2 do b:prop("krankenhaus_wartestuhl",x+s,z+0.6,-90*s) end
    for i=0,2 do b:prop("polizei_schliessfach",x+2.1+i*0.61,35.5) end
    b:prop("krankenhaus_wasserspender",x-2.2,35.5)
    b:prop("krankenhaus_gruenpflanze",x,44.2)
    wall:prop("krankenhaus_uhr",0,2.3)
end

return OnCall
