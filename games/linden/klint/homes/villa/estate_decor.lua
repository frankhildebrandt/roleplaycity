local dining = require("games.linden.klint.homes.dining")
local day,night,sky = {},{},{}
local outer,inner = 0.27,0.07
local cream,dark = "klint_teppich_crown","klint_teppich_flint"

local function lamp(place,u,z)
    place("klint_wohn_beistelltisch",u,z)
    place("klint_wohn_tischlampe",u,z,0,0.557)
end

-- A bed against the wall at U, seen from the given side, with a lamp on each side and a rug before its foot.
local function sleeping(place,u,z,side)
    place(cream,u+side*2.1,z,90)
    place("eigenheim_polsterbett",u+side*1.14,z,side*90)
    for s=-1,1,2 do lamp(place,u+side*0.4,z+s*1.42) end
end

-- Daybeds and planters line the edge of a deck that runs along the facade.
local function loungers(place,z,list)
    for _,u in ipairs(list) do
        for s=-1,1,2 do place("suedkap_sonnenliege",u+s*0.72,z,180) end
        place("klint_wohn_beistelltisch",u,z+0.1)
        place("kneipe_windlicht",u,z+0.1,0,0.56)
    end
end

function day.hall(place,r)
    place("eigenheim_konsole",r.u1+inner,5.5,90)
    place("klint_bild_horizont",r.u2-inner,3.6,-90,1.25,0.8)
    place(dark,(r.u1+r.u2)/2,4.2,90)
    place("krankenhaus_gruenpflanze",r.u1+0.65,7,0,0,1.1)
    place("krankenhaus_gruenpflanze",r.u2-0.6,5.1,40)
end

-- The fire burns on the wall of the spa. A second group looks over the pool.
function day.living(place,r)
    local z = -3.9
    place("klint_kamin_crown",r.u1+inner+0.3,z,90,0,0.92)
    place(cream,r.u1+2.9,z,90)
    place("klint_wohn_leinensofa",r.u1+4.7,z,-90)
    place("klint_wohn_couchtisch",r.u1+2.9,z,0,0.01)
    place("krankenhaus_zeitschrift",r.u1+2.82,z+0.05,-24,0.494)
    place("klint_wohn_sessel",r.u1+2.7,z+2.1,160)
    place("klint_wohn_sessel",r.u1+2.7,z-2.1,20)
    place("krankenhaus_gruenpflanze",r.u1+0.75,-6.9,0,0,1.2)
    place("klint_teppich_rund",2.5,-3.3)
    place("eigenheim_samtsofa",2.5,-2,180)
    place("klint_wohn_couchtisch",2.5,-3.4,0,0.01)
    place("klint_wohn_sessel",1.1,-4.3,40)
    place("klint_wohn_sessel",3.9,-4.3,-40)
    place("story_fernrohr",3.3,-6.6,180)
    place("klint_bild_reede",3.3,r.z2-inner,180,1.2,0.8)
    place("zitrusbaum",-0.9,-6.9)
end

-- The family cooks at the back wall, guests sit at the island and eat with a view of the terrace.
function day.kitchen(place,r)
    local u = 9.6
    place("eigenheim_wandkueche",u,r.z2-inner-0.37,180)
    place("polizei_kaffeeautomat",u-1.41,r.z2-inner-0.37,180,0.916)
    place("eigenheim_kochinsel",u,-1.5,0)
    place("eigenheim_obstschale",u+0.9,-1.5,0,0.92)
    place("restaurant_brett",u-0.5,-1.5,10,0.92)
    for i=-1,1 do
        place("eigenheim_pendel",u+i*0.94,-1.5,0,r.clear,0.68)
        place("kneipe_barhocker",u+i*0.8,-2.4)
        place("eigenheim_pendel",6.2+i*0.94,-4.9,0,r.clear,0.68)
    end
    dining(place,6.2,-4.9)
    place("pizzeria_weinregal",5.35,r.z2-inner-0.26,180)
    place("zitrusbaum",r.u2-0.9,-6.8)
end

-- Sauna, shower and whirlpool stand around the daybeds.
function day.spa(place,r)
    place("suedkap_sauna",r.u1+1.55,r.z2-1.14,180)
    place("eigenheim_dusche",r.u1+3.5,r.z2-inner-0.62,180,0,0.95)
    place("suedkap_whirlpool",r.u1+1.34,-5.2,0,0,0.9)
    for i=0,1 do place("suedkap_sonnenliege",r.u2-1.2,-2.3-i*1.5,-90) end
    place("klint_wohn_beistelltisch",r.u2-0.6,-3.05)
    place("krankenhaus_gruenpflanze",r.u2-0.6,-5.2,0,0,1.1)
    place("krankenhaus_gruenpflanze",r.u1+0.9,-2.6,60)
end

-- Two rows look at the screen and leave an aisle on the right. The projector hangs above them.
function day.cinema(place,r)
    local u = r.u1+2.2
    place("suedkap_kinoleinwand",u,r.z2-outer,180)
    place("fanlounge_beamer",u,3.6,0,r.clear)
    place("fanlounge_partybox",r.u1+0.55,7,150)
    place(dark,u,5.4)
    place("klint_wohn_leinensofa",r.u1+1.6,4.4)
    place("klint_wohn_sessel",r.u1+3.55,4.5,-12)
    for i=0,2 do place("klint_wohn_sessel",r.u1+0.75+i*1.05,2.7) end
    place("klint_bild_viadukt",r.u1+inner,4.6,90,1.2,0.75)
    place("klint_bild_nacht",r.u2-inner,4.6,-90,1.2,0.75)
end

-- The guests have a wing of their own behind the dressing room.
function day.bed(place,r)
    sleeping(place,r.u1+inner,5.5,1)
    place("klint_wohn_sessel",r.u2-0.95,2.1,-50)
    place("krankenhaus_gruenpflanze",r.u2-0.75,3.3)
end

function day.dressing(place,r)
    place("eigenheim_ankleide",r.u1+inner+0.3,2.72,90)
end

function day.bath(place,r)
    place("eigenheim_dusche",r.u1+0.72,r.z2-0.72,180)
    place("motel_wc",r.u2-0.45,r.z2-0.45,180)
    place("eigenheim_waschtisch",r.u2-inner-0.31,5.35,-90)
end

-- The bathroom at the western window has room for both tub and shower. The others take the usual fittings.
function night.bath(place,r)
    if r.u1<7 then return false end
    place("eigenheim_wanne",r.u1+1.1,r.z2-0.72,180)
    place("eigenheim_dusche",r.u2-0.72,r.z2-0.72,180,0,0.95)
    place("motel_wc",r.u1+inner+0.36,3.5,90)
    place("eigenheim_waschtisch",r.u2-inner-0.31,2.5,-90)
end

function night.bed(place,r)
    if r.u1<-6 then
        sleeping(place,r.u2-inner,-2.35,-1)
        place("klint_wohn_sessel",r.u1+1.75,-3.8,20)
        place("klint_bild_gezeiten",-4.2,r.z2-inner,180,1.3,0.75)
        place("klint_wohn_beistelltisch",r.u1+0.75,-4)
        return
    end
    sleeping(place,r.u1+inner,-2.2,1)
    if r.u2<8 then place("eigenheim_ankleide",r.u2-inner-0.3,-2.5,-90)
    else
        place("eigenheim_ankleide",10.1,r.z2-inner-0.3,180)
        place("krankenhaus_gruenpflanze",r.u2-0.5,-2.1)
    end
end

function night.living(place,r)
    place("eigenheim_buecherwand",r.u2-inner-0.2,-2.5,-90)
    place("klint_teppich_rund",0.7,-2.5)
    place("eigenheim_samtsofa",r.u1+inner+0.48,-2.5,90)
    place("klint_wohn_couchtisch",0.7,-2.5,90,0.01)
    place("krankenhaus_gruenpflanze",r.u2-0.5,-4.1)
end

function night.dressing(place,r)
    for s=-1,1,2 do place("eigenheim_ankleide",s<0 and r.u1+inner+0.3 or r.u2-inner-0.3,3.9,-s*90) end
    place("shop_hocker",(r.u1+r.u2)/2,4.9)
end

function night.study(place,r)
    place(dark,5.7,3.6)
    place("eigenheim_schreibtisch",5.7,3.6,180)
    place("polizei_drehstuhl",5.7,4.4,180)
    place("polizei_schreibtischlampe",6.2,3.6,180,0.76)
    place("eigenheim_buecherwand",r.u1+inner+0.2,3.4,90)
    place("klint_wohn_sessel",r.u2-0.85,4.8,-140)
    place("krankenhaus_gruenpflanze",r.u2-0.7,2)
end

-- The long deck looks over the pool, the corner above the garage catches the evening sun.
function night.balcony(place,r)
    if r.z2<0 then
        loungers(place,-6.5,{-7.6,2.7,7.6})
        for _,u in ipairs({-10.9,-5.3,0.6,5.3,10.9}) do place("zitrusbaum",u,-7) end
        for _,u in ipairs({-9.7,-1.4,9.7}) do place("eigenheim_wegleuchte",u,-7.2) end
        return
    end
    place("eigenheim_sonnensegel",-9.05,1.6,90,0,0.72)
    place("eigenheim_lattentisch",-8.85,1.6,90)
    place("klint_wohn_leinensofa",-10.75,1.6,90)
    for s=-1,1,2 do
        place("eigenheim_terrassensessel",-9+s*0.1,1.6+s*1.9,s==1 and 180 or 0)
        place("zitrusbaum",-10.9,1.6+s*3.2)
    end
    place("kneipe_windlicht",-8.85,1.9,0,0.42)
    place("eigenheim_wegleuchte",-7.2,4.8)
end

-- The bar leans on the wall of the stair, its guests look over the roof to the sea.
function sky.living(place,r)
    for i=0,1 do place("pizzeria_weinregal",r.u1+inner+0.26,2.4+i*1.9,90) end
    place("eigenheim_kochinsel",r.u1+1.95,3.3,90)
    for i=-1,1 do
        place("kneipe_barhocker",r.u1+2.85,3.3+i*0.8,-90)
        place("eigenheim_pendel",r.u1+1.95,3.3+i*0.94,0,r.clear,0.68)
    end
    place("eigenheim_obstschale",r.u1+1.95,4.1,0,0.92)
    place("fanlounge_partyfass",r.u1+1.95,2.5,120,0.92)
    place("klint_wohn_sessel",r.u2-0.85,4.7,-130)
    place("klint_wohn_sessel",r.u2-0.9,3.1,-80)
    place("klint_wohn_beistelltisch",r.u2-0.75,3.9)
    place("krankenhaus_gruenpflanze",r.u2-0.75,-1)
end

local terraces = {}

-- Tables for two, telescope and citrus trees stand at the balustrade towards the sea.
function terraces.rear(place)
    for _,u in ipairs({0.9,3.6}) do
        place("bistrotisch",u,-3.7)
        place("kneipe_windlicht",u,-3.7,0,0.78)
        for s=-1,1,2 do place("eigenheim_flechtstuhl",u+s*0.86,-3.7,-s*90) end
    end
    place("story_fernrohr",-2.2,-3.9,180)
    loungers(place,-3.35,{8.1})
    for _,u in ipairs({-6,-3.6,5.7,10.6}) do place("zitrusbaum",u,-4) end
    for _,u in ipairs({-0.9,6.5}) do place("eigenheim_wegleuchte",u,-4.1) end
end

-- The whirlpool lies behind the privacy of the bar.
function terraces.left(place)
    place("suedkap_whirlpool",-4.35,3.5,0,0,0.95)
    place("suedkap_sonnenliege",-5.6,0.3,90)
    place("klint_wohn_beistelltisch",-5,1.15)
    for _,z in ipairs({-1.3,1.9}) do place("eigenheim_wegleuchte",-6.15,z) end
    place("zitrusbaum",-2.2,4.9)
end

function terraces.right(place)
    place("eigenheim_sonnensegel",8.9,2.6,0,0,0.78)
    place("eigenheim_lattentisch",8.9,2.6)
    place("klint_wohn_leinensofa",8.9,4.3,180)
    for s=-1,1,2 do
        place("eigenheim_terrassensessel",8.9+s*0.85,0.9,0)
        place("zitrusbaum",8.9+s*1.75,5)
    end
    place("kneipe_windlicht",9.2,2.6,0,0.42)
    place("eigenheim_wegleuchte",10.7,-0.5)
end

function sky.terrace(place,r)
    terraces[r.u2>r.u1+10 and "rear" or r.u1<0 and "left" or "right"](place)
end

local storeys = {[0]=day,night,sky}

-- Furnish one room of the estate. Rooms without an arrangement take the usual furniture.
return function(place,level,kind,r)
    local arrange = storeys[level][kind]
    return arrange~=nil and arrange(place,r)~=false
end
