local Rooms = require("games.linden.placements.eigenheim.rooms")
local ceiling = 2.896

local function bedrooms(place)
    place("eigenheim_polsterbett",-5.41,-5.14)
    for _,x in ipairs({-6.83,-3.99}) do Rooms.bedside(place,x,-6) end
    place("klint_bild_gezeiten",-5.41,-6.32,0,1.5,0.68)
    place("eigenheim_ankleide",-6.4,-2.14,180)
    place("klint_teppich_rund",-5.41,-3.42,0,0,0.72)
    place("klint_wohn_korbleuchte",-5.41,-3.98,0,ceiling)
    place("eigenheim_kojenbett",-1.87,-5.14)
    Rooms.bedside(place,-0.87,-6)
    place("eigenheim_schrank",-2.26,-2.14,180)
    place("ton_gitarre",0.98,-5.67,-28)
    place("klint_teppich_rund",-0.3,-3.88,0,0,0.77)
    place("eigenheim_deckenlicht",-0.78,-4.11,0,ceiling)
end

local function bath(place)
    place("eigenheim_dusche",-6.87,0.82,90)
    place("eigenheim_waschtisch",-7.21,2.28,90)
    place("polizei_wc",-5.14,0.57)
    place("polizei_papierhalter",-4.63,0.115,0,0.67)
    place("eigenheim_wanne",-5.74,3.33,180)
    place("motel_handtuchhalter",-4.235,2.69,-90,1.36)
    place("eigenheim_deckenlicht",-5.91,2.03,0,ceiling)
end

local function gallery(place)
    place("eigenheim_deckenlicht",-3.04,-0.84,0,ceiling)
    place("eigenheim_deckenlicht",2.4,0.4,0,ceiling)
    place("eigenheim_deckenlicht",5.89,0.31,0,3.43)
    place("eigenheim_buecherwand",-6.34,4.28)
    place("klint_wohn_sessel",-4.93,4.9,42)
    place("klint_wohn_beistelltisch",-5.86,5.01)
    place("restaurant_buch",-5.86,5.01,-20,0.56)
    place("eigenheim_samtsofa",-1.55,3.14)
    place("klint_teppich_rund",-1.55,4.3,0,0,0.9)
    place("klint_wohn_couchtisch",-1.55,4.68,0,0.01)
    place("kneipe_windlicht",-1.55,4.68,0,0.495)
    place("klint_wohn_korbleuchte",-1.55,4.28,0,ceiling)
    place("krankenhaus_gruenpflanze",0.84,5.33,18,0,1.17)
    for side=-1,1,2 do place("eigenheim_terrassensessel",3.28+side*0.91,4.31,-side*18) end
    place("klint_wohn_beistelltisch",3.28,4.58)
    place("kneipe_windlicht",3.28,4.58,0,0.56)
    place("eigenheim_duenenbeet",7.71,4.27,90,0,0.92)
end

local function deck(place)
    place("eigenheim_duenenbeet",3.39,-5.28,0,0,0.54)
    place("eigenheim_terrassensessel",3.37,-3.86,-7)
    place("klint_wohn_beistelltisch",4.09,-3.18)
    place("kneipe_windlicht",4.09,-3.18,0,0.56)
    place("eigenheim_terrassensessel",6.79,0.36,-23)
    for _,x in ipairs({2.73,7.23}) do
        place("eigenheim_wegleuchte",x,1.92)
        place("baudi_hof_lavendel",x,1.25,0,0,0.68)
    end
end

return {
    [0]=require("games.linden.klint.breakers.flint.living"),
    function(place)
        bedrooms(place)
        bath(place)
        gallery(place)
    end,
    deck,
}
