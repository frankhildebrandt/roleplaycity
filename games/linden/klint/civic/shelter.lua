local F = require("games.linden.klint.kcpd.lobby.fittings")
local R = require("games.linden.klint.civic.rooms")
local Boards = require("games.linden.klint.fitout.boards")

local function washroom(b)
    b:across(-6,1.8,8.7)
    b:along(1.8,-6,0,-3.3,"WC","privacy")
    b:across(0,1.8,8.7)
    R.wash(b,6.45,-6,1)
    b:prop("eigenheim_dusche",3.1,-5.15)
    b:prop("motel_handtuchhalter",4.25,-5.88,0,1.43)
    b:box(5.2,0.008,-3,6.52,0.016,5.75,0x6daaa3)
end

local function kitchen(b)
    b:prop("eigenheim_wandkueche",-5.31,-15.31)
    b:prop("polizei_kuehlschrank",-7.89,-15.16)
    b:prop("polizei_kaffeeautomat",-6.6,-15.26,0,0.916)
    b:prop("polizei_becher",-6.6,-15.09,0,0.997)
    b:prop("eigenheim_tafel",-5.25,-10)
    b:prop("eigenheim_obstschale",-5.25,-10,0,0.766)
    for i=-1,1 do
        for sign=-1,1,2 do
            b:prop("restaurant_stuhl",-5.25+0.87*i,-10+sign*1.08,sign==1 and 180 or 0)
            b:prop("polizei_becher",-5.25+0.87*i,-10+sign*0.37,0,0.766)
        end
    end
    b:prop("eigenheim_korbleuchte",-5.25,-10,0,4.24)
    b:light(-5.25,3.3,-10,7,0xffd69a,1.1)
    F.lamp(b,-5,-14)
end

local function reception(b)
    b:along(1.8,7.5,15.75,10,"Office","privacy")
    b:across(7.5,1.8,8.7)
    R.office(b,5.3,11.3)
    R.counter(b,-4.76,10.8)
    R.lounge(b,5.25,3.6)
    b:part(Boards.cork,-8.63,0,9.3,90,{w=2,seed=3})
    b:prop("mode_haus_haken",-8.6,12.4,90,1.55)
    b:prop("zweitfaden_sortierregal_en",-8.35,2.6,90)
    b:prop("zweitfaden_spenden_en",-8.2,0.6,90)
    b:prop("klint_bild_gezeiten",8.63,3.6,-90,1.5)
    b:part(Boards.cork,5.2,0,7.38,180,{w=2.2,seed=8})
    b:prop("krankenhaus_gruenpflanze",-7.66,14.43)
    b:prop("krankenhaus_wasserspender",-8.22,5.8,90)
    b:prop("lindwurm_matte",0,15)
    b:along(1.8,-11.65,-6,-8.84,"Showers","privacy")
    b:across(-11.65,1.8,8.7)
    for i=0,2 do
        local x = 3.26+2.03*i
        b:prop("eigenheim_dusche",x,-10.77)
        b:prop("motel_handtuchhalter",x,-6.11,180,1.41)
    end
    b:prop("polizei_umkleidebank",5.86,-7.12)
    F.lamp(b,5.3,-8.72)
    b:prop("waescherei_waschmaschine_en",3,-15.05)
    b:prop("waescherei_trockner_en",4.23,-15.05)
    b:prop("waescherei_wagen",7,-13.68)
    F.lamp(b,5.2,-13.69)
    kitchen(b)
end

-- Beds flank a central aisle. The inner pair leaves the path from the door clear.
local function dormitory(b,side,z)
    local x = side*5.25
    b:along(1.8*side,z-4.9,z+4.9,z,nil,"privacy")
    b:across(z>0 and 6 or -6,math.min(1.8*side,8.7*side),math.max(1.8*side,8.7*side))
    R.rug(b,x,z,2.24,6.8)
    for _,sign in ipairs({-1,1}) do
        for i=-1,1,2 do
            local u,v = x+sign*2.39,z+i*2.18
            b:prop("eigenheim_kojenbett",u,v,i==1 and 180 or 0)
            b:prop("polizei_schliessfach",x+sign*1.12,z+i*4.29,i==1 and 180 or 0)
            if sign==side then
                b:prop("motel_beistelltisch",u,z+i*0.58)
                b:prop("motel_tischlampe",u,z+i*0.58,0,0.57)
            end
        end
    end
    b:prop("eigenheim_korbleuchte",x,z,0,4.24)
    b:light(x,3.12,z,6.9,0xffdfb6,0.9)
end

return function(b)
    washroom(b)
    if b.floor==0 then
        reception(b)
    else
        for side=-1,1,2 do
            dormitory(b,side,-10.9)
            dormitory(b,side,10.9)
        end
        b:along(1.8,0,6,3,"Night desk")
        R.desk(b,5.18,2.73)
        F.lamp(b,5,3)
        b:prop("kcpd_clock",5.1,0.14,0,2.16)
    end
    for _,z in ipairs({-11,-3,4,12}) do F.lamp(b,0,z) end
    if b.floor>0 then b:part(Boards.cork,-8.63,0,3,90,{w=2,seed=6}) end
end
