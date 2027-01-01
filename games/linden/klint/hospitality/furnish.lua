local Seats = require("games.linden.klint.hospitality.seating")
local Counters = require("games.linden.klint.hospitality.counters")
local rooms = require("games.linden.placements.shop_rooms")
local designs = require("games.linden.klint.hospitality.rooms")
local seam = require("games.linden.klint.houses.rook_rooms").seam
local layouts = {}

function layouts.pier(site)
    Counters.cafe(site,-3.95)
    Seats.bistro(site,-3.54,-2.33)
    for _,z in ipairs({-2,-5.42,-8.71}) do Seats.bistro(site,3.8,z) end
    site:place("klint_bild_reede",{x=-6.93,z=-3.37,lift=1.59,yaw=90})
    site:place("klint_bild_horizont",{x=3.96,z=-11.97,lift=1.5})
    site:place("kneipe_rettungsring",{x=6.93,z=-5.37,lift=1.52,yaw=-90})
end

function layouts.lowell(site)
    Counters.pub(site,-3.98)
    Seats.barrel(site,-3.9,-2.14)
    for _,z in ipairs({-2.27,-6.2,-10.07}) do
        Seats.booth(site,4.78,z)
        site:place("kneipe_teppich",{x=4.78,z=z,lift=0.019,yaw=90})
    end
    site:place("klint_bild_nacht",{x=-6.96,z=-5.25,lift=1.27,yaw=90,scale=0.95})
end

function layouts.sideb(site)
    Counters.pub(site,-3.9)
    Seats.booth(site,-3.98,-2.27)
    Seats.barrel(site,4.44,-2.12)
    site:row("tresenmodul",{x=2.61,z=-7.94,lift=0.01,count=2,dx=6.4/3})
    site:row("moewenhof_plattenspieler",{x=2.52,z=-7.94,lift=1.09,count=2,dx=1.46,yaw=180})
    site:place("restaurant_notebook",{x=3.26,z=-8.02,lift=1.09,yaw=180})
    site:place("ton_mikro",{x=3.28,z=-6.22,lift=0.01})
    site:place("ton_gitarre",{x=5.31,z=-6.45,lift=0.01,yaw=-19})
    site:place("ton_drums",{x=5.52,z=-5.02,lift=0.018,yaw=-38})
    site:place("ton_amp",{x=6.5,z=-6.6,lift=0.01,yaw=-72})
    site:place("asphalt_plakate",{x=6.97,z=-5,lift=2.08,yaw=-90})
    site:place("kneipe_wasserglas_benutzt",{x=-4.64,z=-7.78,lift=0.82})
    site:place("kneipe_roter_priel",{x=-4.3,z=-7.7,lift=0.82})
end

function layouts.ninth(site)
    Counters.diner(site)
    Seats.dining(site,-3.83,-2.27)
    Seats.booth(site,4.69,-2.33,true)
    Seats.booth(site,4.69,-6.09,true)
    Seats.dining(site,3.82,-9.4)
    site:place("restaurant_bild",{x=6.93,z=-4.15,lift=1.57,yaw=-90})
end

function layouts.cutler(site)
    Counters.cafe(site,3.91)
    Seats.bistro(site,3.74,-2.14,true)
    Seats.bistro(site,-4.93,-2.37,true)
    Seats.bistro(site,-3.04,-5.12,true)
    Seats.dining(site,-4.52,-8.25)
    site:place("baudi_markt_brotregal",{x=-4.09,z=-11.43,lift=0.01})
    for _,z in ipairs({-4.92,-9.67}) do
        site:place("krankenhaus_gruenpflanze",{x=-6.18,z=z,lift=0.01})
    end
    site:place("shop_plakat_kaffee",{x=6.93,z=-3.48,lift=1.25,yaw=-90})
end

function layouts.blue(site)
    Counters.pub(site,3.77)
    Seats.dining(site,3.78,-2.44)
    Seats.dining(site,-3.98,-2.62)
    Seats.booth(site,-4.73,-6.63)
    site:place("restaurant_empfang",{x=-3.8,z=-10.08,lift=0.01})
    site:place("restaurant_buch",{x=-3.91,z=-10.05,lift=1.101,yaw=167})
    site:place("restaurant_klingel",{x=-3.35,z=-9.96,lift=1.101})
    site:place("restaurant_bild",{x=-3.84,z=-11.957,lift=1.35})
    site:place("krankenhaus_gruenpflanze",{x=-5.73,z=-10.14,lift=0.01})
end

function layouts.moon(site)
    site:place("kneipe_hausschild",{z=0.317,lift=3.28,scale=0.87})
    Counters.pub(site,3.86)
    Seats.booth(site,4.17,-2.16)
    Seats.barrel(site,-3.72,-2.23)
    Seats.booth(site,-3.92,-9.35)
    site:place("kneipe_dartscheibe",{x=-6.94,z=-5.78,lift=1.74,yaw=90})
    site:place("kneipe_wurflinie",{x=-4.44,z=-5.78,lift=0.023,yaw=90})
    for i=0,2 do site:place("kneipe_dartpfeil",{x=-6.83,z=-5.69-i*0.07,lift=1.8-i%2*0.11,yaw=90+i*7}) end
    site:place("kneipe_rettungsring",{x=-4.45,z=-11.97,lift=1.91})
    site:place("kneipe_getraenkekarte",{x=-2.35,z=-11.99,lift=1.86})
    site:place("eigenheim_oelzeug",{x=-6.9,z=-9.4,lift=0.01,yaw=90})
    site:place("kneipe_kuestenbild",{x=-6.97,z=-2.4,lift=1.93,yaw=90})
    site:place("ganghof_seekarte",{x=6.97,z=-5.35,lift=1.3,yaw=-90})
    site:place("ganghof_knotenbrett",{x=6.97,z=-2.6,lift=1.3,yaw=-90})
    for _,z in ipairs({-3.95,-7.75}) do
        for s=-1,1,2 do site:place("kneipe_wandlaterne",{x=s*6.97,z=z,lift=2.05,yaw=-s*90}) end
    end
    site:row("kneipe_bierdeckel",{x=3.5,z=-7.72,lift=0.82,count=3,dx=0.17})
    site:place("kneipe_wasserglas_benutzt",{x=3.52,z=-7.72,lift=0.822})
    site:place("kneipe_bon",{x=4.9,z=-8.1,lift=1.066,yaw=24})
    for s=-1,1,2 do
        site:place("kneipe_wetterdach",{x=s*4.08,z=0.2,lift=2.97})
        site:place("kneipe_wimpelkette",{x=s*2.5,z=-4.36,lift=3.68})
    end
end

return function(objects,p)
    local site = objects:group(p.origin)
    layouts[p.id](site)
    for _,t in ipairs(designs[p.id] and designs[p.id].zones.tables or {}) do Seats.drinks(site,unpack(t)) end
    for _,z in ipairs({-2,-8}) do
        site:row("kneipe_haengelampe",{x=-3.76,z=z,lift=3.598,count=2,dx=7.52})
    end
    rooms(site,nil,seam,true)
end
