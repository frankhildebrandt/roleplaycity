local Site = require("games.linden.klint.breakers.estate.site")
local seating = require("games.linden.placements.seating")
local Lounge = require("games.linden.klint.breakers.estate.lounge")

-- Six wicker chairs at the long table in front of the kitchen.
local function meal(place)
    place("eigenheim_tafel",-8.2,3.6)
    for i=-1,1 do
        for s=-1,1,2 do place("eigenheim_flechtstuhl",-8.2+i*0.88,3.6+s*1,s==1 and 180 or 0) end
    end
    for s=-1,1,2 do place("kneipe_windlicht",-8.2+s*0.7,3.6,0,0.766) end
end

-- Sofas under the sail face the pool.
local function salon(place)
    place("eigenheim_sonnensegel",1.1,3.2,0)
    place("klint_wohn_leinensofa",1.1,1.5,0)
    place("eigenheim_lattentisch",1.1,3.1)
    place("kneipe_windlicht",1.4,3.1,0,0.42)
    for s=-1,1,2 do place("eigenheim_terrassensessel",1.1+s*1.95,3.1,-s*80) end
end

local function bar(place)
    place("eigenheim_kochinsel",5.1,7.2,-90)
    for i=-1,1 do place("kneipe_barhocker",4.1,7.2+i*0.8,90) end
    place("eigenheim_obstschale",5.1,7.9,0,0.92)
    place("restaurant_brett",5.1,6.7,-80,0.92)
end

local function pool(place)
    for i=0,1 do
        local u = -9.1+i*5.2
        for s=-1,1,2 do place("suedkap_sonnenliege",u+s*0.72,14.3,180) end
        place("klint_wohn_beistelltisch",u,14.1)
    end
    place("suedkap_whirlpool",9.1,3,0)
    place("eigenheim_paddelbrett",-14.5,13.5,-10)
end

-- Low armchairs circle the bowl. Its flames are those of the camp fire.
local function fire(place)
    local f = Site.fire
    place("suedkap_feuerschale",f.u,f.v)
    place("story_feuer",f.u,f.v,0,0.3,0.55)
    for i=0,4 do
        local a = math.rad(36+72*i)
        place("eigenheim_terrassensessel",f.u+2.1*math.sin(a),f.v+2.1*math.cos(a),math.deg(a)+180)
    end
end

-- The mesh fence closes the side of the neighbour. Heather frames the lawn and leaves the sea open.
local function planting(place)
    for i=0,9 do place("fanlounge_gitterzaun",19.75,2+i*2.5,90) end
    place("fanlounge_flagge",19.69,9.3,-90,1.16,0.9)
    for i=0,7 do place("eigenheim_heidehecke",-16.4,2+i*3,90) end
    for _,u in ipairs({-11.4,-4.9,4.3,6.6}) do place("zitrusbaum",u,5.1) end
    for _,p in ipairs({{-14,10},{16.6,21.6},{2.5,22.8}}) do place("eigenheim_strandkiefer",p[1],p[2],p[1]*40) end
    for _,p in ipairs({{-12.3,7},{-12.3,13.6},{2.6,6},{2.6,15.2},{8.9,7.9},{5,17.6},{-3,18},{-5.2,20.4}}) do
        place("eigenheim_wegleuchte",p[1],p[2])
    end
end

-- Lamps lead along the drive to the front door.
local function forecourt(place)
    for _,v in ipairs({-18.2,-21.2,-24.2}) do place("eigenheim_wegleuchte",1.9,v) end
    for _,u in ipairs({1.75,-2.2}) do place("zitrusbaum",u,-16.8) end
    place("eigenheim_strandkiefer",-9.5,-21.5,70)
end

-- Place everything that stands around the villa.
return function(objects)
    seating(objects, {"fanlounge_rattansessel", "fanlounge_rattansessel_braun", "fanlounge_klappsessel",
                      "fanlounge_polsterstuhl", "fanlounge_gartensessel", "fanlounge_bierbank", "suedkap_whirlpool",
                      "suedkap_sauna"})
    local x,z = Site.point(0,0)
    local group = objects:group({x=x,z=z,yaw=0})
    local function place(id,u,v,yaw,lift,scale) group:place(id,{x=u,z=v,yaw=yaw or 0,lift=lift,scale=scale}) end
    meal(place)
    salon(place)
    bar(place)
    pool(place)
    fire(place)
    planting(place)
    forecourt(place)
    Lounge.install(objects)
end
