local Furnish = require("games.linden.klint.homes.furnish")
local dining = require("games.linden.klint.homes.dining")
local Terrace = require("games.linden.klint.homes.hotel.terrace")
local rooms = {}
local views = {"klint_bild_horizont","klint_bild_viadukt","klint_bild_reede","klint_bild_gezeiten"}

-- Two sofas and two armchairs around one table on a large rug.
local function circle(place,x,z)
    place("klint_teppich_crown",x,z)
    place("klint_wohn_couchtisch",x,z,0,0.01)
    for side=-1,1,2 do
        place("klint_wohn_leinensofa",x,z+side*1.55,side==1 and 180 or 0)
        place("klint_wohn_sessel",x+side*2.05,z,side==1 and -90 or 90)
    end
    place("krankenhaus_zeitschrift",x-0.12,z+0.08,-24,0.494)
end

-- The desk stands with its back to the wall beside the entrance and sees everybody who comes in.
local function reception(place,r)
    local x,z = r.x1+2,(r.z1+r.z2)/2
    for side=-1,1,2 do
        place("polizei_drehstuhl",x-0.95,z+side*1.6,90)
        place("klint_wohn_tischlampe",x,z+side*2.9,90,1.085)
    end
    for i=-1,1 do place("tresenmodul",x,z+i*2.13,90) end
    place("motel_glocke",x+0.15,z-0.5,90,1.085)
    place("motel_gaestebuch",x+0.05,z+0.35,90,1.085)
    place("autohaus_terminal",x-0.1,z-1.4,90,1.085)
    place("motel_schluesselbrett",r.x1+0.14,z,90,1.5)
    for side=-1,1,2 do place("krankenhaus_gruenpflanze",r.x1+0.7,z+side*3.25) end
end

-- West of the entrance guests check in, east of it they wait for the next flight.
function rooms.lobby(place,r)
    if r.x1<0 then
        reception(place,r)
        circle(place,r.x2-3.3,r.z2-3.3)
        return
    end
    for i=0,1 do circle(place,r.x1+2.9+i*5.5,r.z2-3.3) end
    place("eigenheim_kochinsel",r.x2-1.1,r.z1+2.4,-90)
    place("polizei_kaffeeautomat",r.x2-1.1,r.z1+1.7,-90,0.92)
    place("eigenheim_obstschale",r.x2-1.1,r.z1+3,0,0.92)
    for side=-1,1,2 do place("zitrusbaum",side==1 and r.x2-1 or r.x1+0.7,r.z2-0.9) end
end

-- Suitcases wait beside the door, the way to the lift stays free.
function rooms.entrance(place,r)
    for side=-1,1,2 do place("motel_kuebel",(r.x1+r.x2)/2+side*1.62,r.z2-0.75) end
    place("motel_koffer",r.x1+0.4,r.z1+0.6,80)
end

-- Breakfast is served in both rooms at the quiet side, the buffet stands at the wall without windows.
function rooms.lounge(place,r,seed)
    local long = r.x2-r.x1>9
    local count = long and 2 or 1
    for i=1,count do dining(place,r.x1+(r.x2-r.x1)*(i-0.5)/count,(r.z1+r.z2)/2-0.4,true) end
    local west = r.x1<0
    place("eigenheim_konsole",west and r.x2-0.17 or r.x1+0.17,r.z1+2.2,west and -90 or 90)
    place(views[seed%#views+1],r.x2-0.13,(r.z1+r.z2)/2,-90,1.3,0.85)
    place("krankenhaus_gruenpflanze",west and r.x1+0.75 or r.x2-0.75,r.z1+0.85)
end

-- Arrange a room of the hotel's ground floor or its terrace. Suites keep the furniture of every other home.
return function(level,objects,space)
    local arrange = level.number==0 and rooms[space.kind] or space.kind=="terrace" and Terrace.furnish
    if not arrange then return false end
    arrange(function(id,x,z,yaw,lift,scale)
        Furnish.put(level,objects,id,x,z,math.rad(yaw or 0),lift,scale,space)
    end,space,level.building.seed)
    return true
end
