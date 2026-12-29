local navy, steel, enamel = 0x203646,0x535f64,0xd3dad6

local function briefing(b)
    b:prop("kcpd_board",11.25,16.915,180,0.91)
    b:prop("kcpd_clock",15.6,16.915,180,2.1)
    b:prop("polizei_schreibtisch",11.25,14.01,0)
    b:prop("kcpd_laptop",11.25,14.04,0,0.761)
    for row=1,3 do
        local z = 13.1-row*2.35
        for side=-1,1,2 do
            local x = 11.25+side*2.8
            b:prop("polizei_besprechungstisch",x,z,90)
            b:prop("kcpd_report",x+0.51,z,180,0.761)
            for s=-1,1,2 do b:prop("polizei_stuhl",x+s*0.53,z-1.04,0) end
        end
    end
    b:prop("krankenhaus_gruenpflanze",16.5,15.3,0)
    b:prop("kcpd_notices",7.5,16.91,180,1.5)
end

-- Shelf lips, matching paper seals and pull slots distinguish boxed exhibits from lockers.
local function rack(b,x,z)
    b:solid(x,1.3,z,3.8,2.6,0.85)
    for side=-1,1,2 do b:box(x+side*1.88,1.3,z,0.06,2.6,0.85,steel) end
    for i=0,4 do
        local y = 0.13+i*0.61
        b:box(x,y,z,3.8,0.055,0.88,steel)
        if i<4 then
            for j=-2,2 do
                local u = x+j*0.72
                if (i+j+z)%5~=0 then
                    b:box(u,y+0.254,z,0.656,0.45,0.716,i%2==0 and 0xaf8862 or 0xab9f8c)
                    b:box(u,y+0.47,z,0.677,0.082,0.734,0xc0ad94)
                    b:box(u,y+0.204,z-0.36,0.38,0.2,0.016,0xece7da)
                    b:box(u,y+0.34,z-0.36,0.167,0.058,0.018,navy)
                end
            end
        end
    end
end

local function intake(b,x)
    b:prop("kcpd_counter",x,34,90)
    b:prop("kcpd_report",x,33.41,90,1.04)
    b:prop("polizei_transportkoffer",x,34.38,86,1.04)
    b:prop("kcpd_counter",x,31.96,90)
    b:prop("kcpd_laptop",x,31.96,x<0 and -90 or 90,1.04)
end

return function(b)
    require("games.linden.klint.kcpd.forensics")(b)
    briefing(b)
    for i=0,9 do
        b:prop("polizei_schliessfach",-13.6+i*0.59,17.4,0)
        b:prop("polizei_schliessfach",-13.6+i*0.59,26.6,180)
    end
    for _,z in ipairs({19.5,24.5}) do
        b:prop("polizei_umkleidebank",-11,z,0)
    end
    intake(b,-9)
    b:prop("kcpd_notices",-8,27.09,0,1.39)
    for _,z in ipairs({30,35,39,43,47}) do rack(b,-14.5,z) end
    for _,z in ipairs({39,43,47}) do rack(b,-8.5,z) end
    intake(b,9)
    for i=0,6 do
        b:prop("kcpd_safe",16.78,30+i*1.04,-90)
        b:prop("kcpd_safe",9+i*1.04,48.85,180)
    end
    for _,x in ipairs({8.58,13.3}) do
        b:prop("polizei_besprechungstisch",x,41.55,0)
        b:prop("polizei_transportkoffer",x,41.03,0,0.761)
        b:prop("kcpd_radio",x,42.15,0,0.761)
    end
    for i=0,5 do b:prop("polizei_schliessfach",10.18+i*0.59,17.4,0) end
    b:prop("kcpd_map",11.6,17.085,0,2.29)
    b:prop("polizei_umkleidebank",11.68,20,180)
    b:box(13.13,4.13,21.5,3.25,0.1,0.41,0x01fff4dd)
    b:light(13.13,3.68,21.5,6.8,0xf5f8ff,0.96)
end
