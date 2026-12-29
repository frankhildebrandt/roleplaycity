local F = require("games.linden.klint.kcpd.lobby.fittings")
local fitness = require("games.linden.klint.kcpd.fitness")

-- Teams of four share a low divider. The centre aisle leads straight to the case board.
local function team(b,x,z)
    b:box(x,1.005,z,3.8,0.487,0.052,0x446175)
    b:box(x,1.26,z,3.82,0.029,0.063,F.brass)
    for s=-1,1,2 do
        for t=-1,1,2 do
            local u,v,yaw = x+t*0.94,z+s*0.47,s==1 and 0 or 180
            b:prop("polizei_schreibtisch",u,v,yaw)
            b:prop("polizei_drehstuhl",u,v+s*1.03,180-yaw)
            b:prop("kcpd_laptop",u,v,yaw,0.77)
            b:prop(s==t and "kcpd_files" or "kcpd_report",u+t*0.56,v,yaw+7,0.77)
            b:prop(s==t and "polizei_becher" or "kcpd_radio",u-t*0.6,v-s*0.13,yaw,0.77)
        end
    end
end

local function bullpen(b)
    for _,x in ipairs({-14.48,-8.35}) do
        for _,z in ipairs({4.98,12.12}) do team(b,x,z) end
        b:prop("kcpd_counter",x,17.42,180)
        b:prop("kcpd_files",x,17.42,176,1.04)
        b:prop("kcpd_radio",x+0.69,17.42,180,1.04)
        b:light(x,3.28,8.5,8,0xfff0d8,0.69)
        for _,z in ipairs({4.98,12.12}) do F.lamp(b,x,z) end
    end
    b:prop("kcpd_board",-11.4,17.91,180,0.95)
    b:prop("kcpd_map",-14.48,17.91,180,1.36)
    b:prop("kcpd_notices",-8.35,17.91,180,1.4)
    b:prop("kcpd_clock",-6.12,17.91,180,2.4)
    b:prop("krankenhaus_gruenpflanze",-16.89,1.19,0)
    b:prop("krankenhaus_gruenpflanze",-5.61,16.75,0)
end

local function kitchen(b)
    for i=-2,2 do b:prop("polizei_kuechenblock",11.6+1.2*i,17.56,180) end
    b:prop("polizei_kuehlschrank",15.13,17.49,180)
    b:prop("polizei_spuele",11.6,17.56,180,0.916)
    b:prop("polizei_fliesenbild",11.6,17.91,180,1.25)
    b:prop("polizei_kaffeeautomat",9.2,17.58,180,0.916)
    b:prop("polizei_becher",9.2,17.39,180,0.997)
    b:prop("eigenheim_obstschale",13.92,17.55,0,0.916)
    for _,x in ipairs({9.6,13.63}) do
        b:prop("polizei_wandregal",x,17.91,180,1.83)
        F.lamp(b,x,16.24)
    end
    b:prop("krankenhaus_wasserspender",7.19,17.48,180)
    b:prop("kcpd_notices",7.11,17.91,180,1.64)
    for i=-1,1 do b:prop("polizei_besprechungstisch",11.36+i*2.12,12.93,90) end
    for s=-1,1,2 do
        for i=-2,2 do
            local x,z = 11.36+i*1.26,12.93+s*1.12
            b:prop("polizei_stuhl",x,z,s==1 and 180 or 0)
            if (i+s)%3==0 then b:prop("polizei_becher",x,12.93+s*0.32,90*s,0.765) end
        end
    end
    b:prop("eigenheim_obstschale",11.36,12.93,0,0.765)
    for _,x in ipairs({9.2,13.52}) do
        F.lamp(b,x,12.93)
        F.lamp(b,x,5.34)
    end
    b:box(11.25,0.012,5.3,9.96,0.018,6.1,F.navy)
    b:box(11.25,0.025,5.3,9.76,0.01,5.9,0x415b64)
    for s=-1,1,2 do
        b:prop("eigenheim_samtsofa",11.25+s*3.67,5.34,-90*s)
        b:prop("eigenheim_samtsofa",11.25+s*1.16,3.14,0)
        b:prop("friseur_couchtisch",11.25+s*1.06,5.34,0)
        b:prop("polizei_becher",11.25+s*1.11,5.28,0,0.484)
        b:prop("krankenhaus_gruenpflanze",11.25+s*5.31,1.21,0)
        b:light(11.25+s*3.7,2.73,5.5,6.7,0xffce91,0.88)
    end
end

local function stores(b)
    for side=-1,1,2 do F.wall(b,side*12.5,21.5,0.16,7) end
    for i=0,8 do
        local x = -11.42+i*0.61
        b:prop("polizei_schliessfach",x,18.43,0)
        b:prop("polizei_schliessfach",x,24.57,180)
    end
    b:prop("polizei_umkleidebank",-9,20.36,0)
    b:prop("polizei_umkleidebank",-9,22.64,180)
    b:prop("kcpd_notices",-12.41,21.5,90,1.45)
    for i=0,4 do b:prop("kcpd_safe",12,19.36+i*1.07,-90) end
    for i=0,2 do b:prop("kcpd_safe",6.55+i*1.07,24.51,180) end
    b:prop("kcpd_counter",8.65,21.5,90)
    b:prop("kcpd_laptop",8.65,21.02,90,1.04)
    b:prop("polizei_transportkoffer",8.65,22.03,90,1.04)
    b:prop("kcpd_map",8.82,18.09,0,1.37)
end

return function(b)
    bullpen(b)
    kitchen(b)
    stores(b)
    fitness(b)
end
