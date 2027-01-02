local Site = require("games.linden.klint.saltlight.site")
local Trail = require("games.linden.klint.saltlight.trail")
local Loungers = require("games.linden.klint.saltlight.loungers")
local Cabanas = require("games.linden.klint.saltlight.cabanas")
local Stage = require("games.linden.klint.saltlight.stage")
local seating = require("games.linden.placements.seating")
local Crew = require("games.linden.klint.clubs.crew")
local rad,sin,cos = math.rad,math.sin,math.cos

local function bar(place)
    for i=0,7 do place("saltlight_barhocker",5.05,-17+i*1.14,-90) end
    place("kneipe_zapfanlage",4.05,-13.9,90,1.066)
    for _,p in ipairs({{8.9,-17.6},{8.9,-13},{8.9,-8.4}}) do
        place("klint_wohn_couchtisch",p[1],p[2],90)
        for s=-1,1,2 do place("klint_wohn_sessel",p[1],p[2]+s*1.35,s<0 and 0 or 180) end
        place("kneipe_windlicht",p[1],p[2],0,0.42)
    end
end

local function salon(place)
    place("klint_kamin_flint",0.5,8.2,90)
    place("klint_teppich_rund",3.6,8.2)
    for s=-1,1,2 do place("klint_wohn_leinensofa",3.7,8.2+s*2.05,s<0 and 0 or 180) end
    place("klint_wohn_couchtisch",3.7,8.2,90)
    for s=-1,1,2 do place("klint_wohn_sessel",9,7.2+s*1.35,s<0 and 0 or 180) end
    place("klint_wohn_beistelltisch",9,7.2)
    place("klint_bild_gezeiten",2.6,12.86,180,1.7)
    for _,p in ipairs({{0.9,5},{0.9,11.6},{11.2,11.9}}) do place("krankenhaus_gruenpflanze",p[1],p[2]) end
end

local function washrooms(place)
    for _,room in ipairs({{0.3,1,90},{11.7,-1,-90}}) do
        local wall,side,yaw = room[1],room[2],room[3]
        for i=0,1 do
            place("motel_waschtisch",wall+side*0.27,14.3+i*1.5,yaw)
            place("motel_spiegel",wall+side*0.046,14.3+i*1.5,yaw,1.56)
        end
    end
    for _,u in ipairs({0.95,2.25,8.25,9.55}) do place("motel_wc",u,20.2,180) end
end

-- Two loungers of a kind with one small table between their heads.
local function pairsOf(place,id,list)
    for _,p in ipairs(list) do
        local a = rad(p.turn)
        place("klint_wohn_beistelltisch",p.u-0.75*sin(a),p.v-0.75*cos(a))
        for s=-1,1,2 do
            place(id,p.u+s*Loungers.spread*cos(a),p.v-s*Loungers.spread*sin(a),p.turn)
        end
    end
end

-- Chairs circle a bowl whose flames are those of the camp fire.
local function fire(place,u,v,count,first)
    place("suedkap_feuerschale",u,v)
    place("story_feuer",u,v,0,0.3,0.55)
    for i=0,count-1 do
        local a = rad(first+360*i/count)
        place("eigenheim_terrassensessel",u+2*sin(a),v+2*cos(a),math.deg(a)+180)
    end
end

local function deck(place)
    pairsOf(place,"suedkap_sonnenliege",Loungers.pool)
    pairsOf(place,"strand_liege",Loungers.beach)
    pairsOf(place,"suedkap_sonnenliege",Cabanas.list)
    fire(place,31,-13.6,5,36)
    fire(place,16.6,17,5,0)
end

local function show(place)
    local p = Stage.booth
    for s=-1,1,2 do
        place("moewenhof_plattenspieler",p.u+s*0.64,p.v+0.07,0,1.02)
        place("speicher_traverse",p.u+s*3.6,29.4,0,3.9)
    end
    place("speicher_laptop",p.u-1.23,p.v+0.08,15,1.02)
    place("ton_rack",p.u+3.4,35.75,180)
    place("speicher_case",p.u-3.6,35.75,0)
end

local function planting(place)
    for _,p in ipairs({{-15.8,-5.2,1},{-15.6,0.2,1.15},{-15.9,5.4,0.95},{-4.2,-20.2,1.1},{2.5,-27.5,1.2},{-3.5,20.6,1.1},
        {8,25.5,1.25},{5.5,32,1.05},{13.4,41.6,1.2},{20,42.4,1.05},{27.4,41.8,1.25},{34.4,42.2,1.1},{39.5,39.9,0.95}}) do
        local low = p[1]<-13 and 0.9 or 0
        place("eigenheim_strandkiefer",p[1],p[2],p[1]*37%360,low,p[3])
    end
    for _,p in ipairs({{13.3,-3.9},{13.3,3.9},{13.3,-20},{13.3,20.6},{-2.4,-4.2},{-2.4,4.2}}) do place("zitrusbaum",p[1],p[2]) end
    for _,p in ipairs({{1,-4.5},{11.2,-20.1},{11.2,-4.6}}) do place("krankenhaus_gruenpflanze",p[1],p[2]) end
end

local function trail(objects)
    local along,side = 0,1
    for i=2,#Trail.points do
        local a,b = Trail.points[i-1],Trail.points[i]
        local dx,dz = b.x-a.x,b.z-a.z
        local size = math.sqrt(dx*dx+dz*dz)
        along = along+size
        if along>=5 then
            objects:place("eigenheim_wegleuchte",{x=b.x-side*1.5*dz/size,z=b.z+side*1.5*dx/size})
            along,side = 0,-side
        end
    end
end

-- Regular objects, so guests can take every chair and lounger.
return function(objects)
    seating(objects,{"saltlight_barhocker","klint_wohn_sessel","klint_wohn_leinensofa","eigenheim_terrassensessel","motel_wc"})
    local group = objects:group({x=Site.origin.x,z=Site.origin.z,yaw=0})
    local function place(id,u,v,yaw,lift,scale) group:place(id,{x=u,z=v,yaw=yaw or 0,lift=lift,scale=scale}) end
    bar(place)
    salon(place)
    washrooms(place)
    deck(place)
    show(place)
    planting(place)
    trail(objects)
    Crew.stand(objects,Site)
end
