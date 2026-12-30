local Rooms = require("games.linden.placements.eigenheim.rooms")
local ceiling = 3.004

local function kitchen(place)
    place("eigenheim_wandkueche",-7.55,-3.46,90)
    place("polizei_kaffeeautomat",-7.54,-2.05,90,0.916)
    place("polizei_becher",-7.35,-2.05,90,0.997)
    place("eigenheim_kochinsel",-5.3,-3.46,90)
    place("eigenheim_obstschale",-5.3,-4.26,0,0.92)
    place("restaurant_brett",-5.34,-2.96,80,0.92)
    place("restaurant_zitrone",-5.35,-2.85,0,0.964)
    for i=-1,1 do place("eigenheim_pendel",-5.3,-3.46+i*0.94,0,ceiling,0.68) end
    place("krankenhaus_gruenpflanze",-7.35,-5.97,0,0,1.05)
    place("eigenheim_konsole",-1.96,-4.24,-90)
    place("krankenhaus_blumen",-2.17,-4.7,0,0.932)
    place("eigenheim_deckenlicht",-3.14,-3.28,0,ceiling)
end

local function dining(place)
    place("eigenheim_tafel",-4.75,2.88)
    for i=-1,1 do
        local x = -4.75+i*0.85
        for sign=-1,1,2 do
            local yaw = sign==1 and 180 or 0
            place("restaurant_stuhl",x,2.88+sign,yaw)
            Rooms.dinner(place,x,2.88+sign*0.276,yaw,0.766)
        end
    end
    Rooms.flowers(place,-4.75,2.88,0.766)
    place("klint_wohn_korbleuchte",-4.75,2.88,0,ceiling,1.18)
    place("krankenhaus_gruenpflanze",-7.29,5.43,18,0,1.32)
    Rooms.curtains(place,"eigenheim_store",-4.98,6.51,180,2.83)
end

local function lounge(place)
    place("klint_kamin_flint",7.61,3.45,-90,0,0.97)
    place("klint_teppich_flint",5.21,3.45,90,0,1.15)
    place("klint_wohn_leinensofa",3.17,3.45,90)
    place("klint_wohn_couchtisch",5.21,3.45,0,0.01)
    place("krankenhaus_zeitschrift",5.2,3.47,18,0.495)
    place("klint_wohn_sessel",6.57,5.48,-138)
    place("klint_wohn_sessel",6.34,1.62,-32)
    place("klint_wohn_beistelltisch",5.6,5.64)
    place("klint_wohn_tischlampe",5.6,5.64,0,0.56)
    place("krankenhaus_gruenpflanze",7.53,6.05,0,0,0.88)
    place("klint_wohn_korbleuchte",5.21,3.45,0,ceiling)
    place("motel_fussmatte",-0.24,5.93,0,0,1.3)
    place("eigenheim_windrose",-0.24,3.54)
    place("eigenheim_deckenlicht",0,4.55,0,ceiling)
    place("eigenheim_deckenlicht",0.7,0.45,0,ceiling)
    place("eigenheim_deckenlicht",5.8,0.35,0,ceiling)
end

local function study(place)
    place("eigenheim_buecherwand",-1.49,-4.17,90)
    place("eigenheim_schreibtisch",0.85,-4.28,180)
    place("eigenheim_flechtstuhl",0.85,-5.2)
    place("polizei_notebook",0.87,-4.3,180,0.76)
    place("polizei_schreibtischlampe",0.29,-4.28,155,0.76)
    place("polizei_becher",1.33,-4.21,20,0.76)
    place("klint_wohn_korbleuchte",0.85,-4.26,0,ceiling)
    place("krankenhaus_gruenpflanze",-1.11,-5.81,0,0,1.04)
    place("klint_wohn_sessel",2.84,-3.03,-131)
    place("klint_bild_fassade",3.438,-4.42,-90,0.88)
    Rooms.curtains(place,"eigenheim_store",0.86,-6.54,0,2.24)
end

return function(place)
    kitchen(place)
    dining(place)
    lounge(place)
    study(place)
end
