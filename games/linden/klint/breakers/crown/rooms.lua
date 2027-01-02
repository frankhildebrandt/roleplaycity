local Rooms = require("games.linden.placements.eigenheim.rooms")
local ceiling = 3.01

local function lounge(place)
    place("motel_fussmatte_en",-0.15,5.81,0,0,1.3)
    place("eigenheim_deckenlicht",0,4.35,0,ceiling)
    place("klint_kamin_crown",-8.14,-1.62,90,0,0.97)
    place("klint_teppich_crown",-5.46,-1.63,90,0,1.13)
    place("klint_wohn_leinensofa",-3.33,-1.62,-90)
    place("klint_wohn_couchtisch",-5.43,-1.61,0,0.01)
    place("krankenhaus_zeitschrift",-5.53,-1.58,-24,0.494)
    place("klint_wohn_sessel",-6.83,0.61,141)
    place("klint_wohn_sessel",-6.68,-3.93,34)
    place("klint_wohn_beistelltisch",-7.75,0.67)
    place("klint_wohn_tischlampe",-7.75,0.67,0,0.57)
    place("klint_wohn_korbleuchte",-5.42,-1.61,0,ceiling,1.12)
    place("krankenhaus_gruenpflanze",-7.86,-5.7,30,0,1.3)
    place("eigenheim_konsole",-5.94,4.38,180)
    place("krankenhaus_blumen",-6.48,4.3,0,0.932)
    place("klint_bild_viadukt",-5.97,4.61,180,1.46,0.82)
    place("eigenheim_deckenlicht",-5.5,2.95,0,ceiling)
    place("eigenheim_samtsofa",0.26,-5.48)
    place("klint_teppich_rund",0.26,-4.26,0,0,0.85)
    place("eigenheim_deckenlicht",0.25,-4.57,0,ceiling)
    place("krankenhaus_gruenpflanze",3.64,-5.8)
end

local function dining(place)
    place("eigenheim_wandkueche",8.01,2.79,-90)
    place("polizei_kaffeeautomat",8.03,1.3,-90,0.916)
    place("polizei_becher",7.842,1.3,-90,0.997)
    place("eigenheim_kochinsel",5.92,2.79,-90)
    place("eigenheim_obstschale",5.8,3.55,0,0.92)
    place("restaurant_brett",5.93,2.22,-78,0.92)
    place("restaurant_zitrone",5.9,2.31,0,0.964)
    for i=-1,1 do
        place("eigenheim_pendel",5.92,2.79+i*0.94,0,ceiling,0.68)
    end
    place("eigenheim_tafel",2.57,3.54)
    for i=-1,1 do
        local x = 2.57+0.836*i
        for sign=-1,1,2 do
            local yaw = sign==1 and 180 or 0
            place("restaurant_stuhl",x,3.54+sign*0.99,yaw)
            Rooms.dinner(place,x,3.54+sign*0.266,yaw,0.766)
        end
    end
    Rooms.flowers(place,2.57,3.54,0.766)
    place("klint_wohn_korbleuchte",2.57,3.54,0,ceiling)
    place("krankenhaus_gruenpflanze",7.94,5.76)
end

local function bedrooms(place)
    place("eigenheim_polsterbett",-5.92,-5.01)
    for _,x in ipairs({-7.34,-4.5}) do Rooms.bedside(place,x,-5.88) end
    place("klint_bild_horizont",-5.92,-6.18,0,1.57,0.7)
    place("klint_teppich_rund",-5.9,-2.62,0,0,0.79)
    place("eigenheim_ankleide",-6.63,-0.23,180)
    place("klint_wohn_korbleuchte",-5.92,-3.25,0,ceiling)
    place("klint_wohn_sessel",-7.61,-2.14,116)
    place("eigenheim_kojenbett",1.91,-4.48,90)
    Rooms.bedside(place,1.04,-3.48,90)
    place("eigenheim_schrank",1.11,-2.27,90)
    place("ton_gitarre",3.9,-5.38,-33)
    place("eigenheim_deckenlicht",2.5,-3.21,0,ceiling)

    place("eigenheim_wanne",-1.1,-5.53)
    place("eigenheim_dusche",-2.24,-0.37,90,0,0.9)
    place("polizei_wc",0.09,-3.94,-90)
    place("eigenheim_waschtisch",-2.39,-3.04,90)
    place("motel_handtuchhalter",0.54,-2.01,-90,1.41)
    place("eigenheim_deckenlicht",-1.08,-3.31,0,ceiling)

    -- Both reading chairs look through the clear bay beside the stone pier.
    place("eigenheim_buecherwand",-6.86,0.52,0,0,0.79)
    place("klint_teppich_rund",-6.19,2.13,0,0,0.96)
    place("klint_wohn_sessel",-6.93,1.79,60,0.008)
    place("klint_wohn_sessel",-5.35,1.52,46,0.008)
    place("klint_wohn_beistelltisch",-6.11,1.98,0,0.008)
    place("motel_gaestebuch_en",-6.11,1.98,-17,0.565)
    place("klint_wohn_beistelltisch",-7.78,1.94)
    place("klint_wohn_tischlampe",-7.78,1.94,0,0.557)
    place("krankenhaus_gruenpflanze",-7.83,3.8,28,0,1.16)
    place("eigenheim_deckenlicht",-3.2,2.22,0,ceiling)
    place("krankenhaus_gruenpflanze",7.42,3.53)
    place("eigenheim_terrassensessel",-2.5,5.39,14)
    place("eigenheim_terrassensessel",-0.78,5.39,-14)
    place("klint_wohn_beistelltisch",-1.64,5.52)
    place("kneipe_windlicht",-1.64,5.52,0,0.56)
end

local function studio(place)
    place("eigenheim_buecherwand",-2.71,-4.2,90)
    place("eigenheim_buecherwand",-2.71,-1.93,90)
    place("eigenheim_schreibtisch",0.68,-2.95,180)
    place("eigenheim_flechtstuhl",0.68,-3.9)
    place("polizei_schreibtischlampe",0.14,-2.95,164,0.76)
    place("klint_laptop",0.74,-2.95,180,0.76)
    place("polizei_becher",1.17,-2.94,18,0.76)
    place("klint_wohn_korbleuchte",0.7,-3.05,0,ceiling)
    place("krankenhaus_gruenpflanze",3.58,-5.35,0,0,1.25)
    place("eigenheim_samtsofa",3.01,-1.06)
    place("klint_teppich_rund",3.01,0.14,0,0,0.74)
    place("klint_wohn_couchtisch",3.01,0.38,0,0.01)
    place("motel_gaestebuch_en",3.12,0.35,21,0.494)
    place("eigenheim_deckenlicht",3.12,0.21,0,ceiling)
    place("eigenheim_terrassensessel",-1.97,3.38,24)
    place("eigenheim_terrassensessel",4.87,3.5,-12)
end

return function(groups)
    for n,furnish in ipairs({function(p) lounge(p) dining(p) end,bedrooms,studio,
            require("games.linden.klint.breakers.crown.roof")}) do
        local function place(id,x,z,yaw,lift,scale)
            groups[n-1]:place(id,{x=x,z=z,yaw=yaw,lift=lift,scale=scale})
        end
        furnish(place)
        if n<4 then place("eigenheim_deckenlicht",5.91,-0.24,0,ceiling) end
    end
end
