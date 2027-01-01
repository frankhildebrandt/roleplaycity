local E = require("games.linden.klint.kcpd.equipment")
local Boards = require("games.linden.klint.fitout.boards")
local navy, steel = 0x203646,0x535f64

local function briefing(b)
    b:prop("kcpd_board",9.25,24.91,180,0.91)
    b:prop("kcpd_clock",12.56,24.91,180,2.1)
    b:prop("polizei_schreibtisch",9.25,22.18,0)
    b:prop("kcpd_laptop",9.25,22.18,0,0.77)
    for row=1,5 do
        local z = 22-row*2.83
        for side=-1,1,2 do
            local x = 9.25+side*2.14
            b:prop("polizei_besprechungstisch",x,z,90)
            b:prop("kcpd_report",x+0.51,z,180,0.765)
            for s=-1,1,2 do b:prop("polizei_stuhl",x+s*0.53,z-1.04,0) end
        end
    end
    b:prop("krankenhaus_gruenpflanze",12.98,23.71,0)
    b:prop("krankenhaus_gruenpflanze",5.86,5.45,0)
end

-- Officers can work around the city map in the smaller planning room after roll call.
local function planning(b)
    b:prop("kcpd_map",9.25,33.09,0,1.32)
    b:part(Boards.status,12.3,0,33.09,0,{w=1.7,h=1.1,color=navy,seed=4})
    for i=-1,1 do
        b:prop("polizei_besprechungstisch",9.25,39.14+i*2.12,0)
        b:prop("kcpd_files",9.25,39.14+i*2.12,90*i,0.765)
    end
    for s=-1,1,2 do
        for i=-2,2 do b:prop("polizei_stuhl",9.25+s*1.13,39.14+i*1.17,-s*90) end
        b:prop("krankenhaus_gruenpflanze",9.25+s*3.48,44.76,0)
    end
    b:prop("kcpd_counter",11.21,25.57,0)
    b:prop("kcpd_radio",11.6,25.57,0,1.04)
    b:prop("kcpd_laptop",10.85,25.57,0,1.04)
    b:prop("kcpd_board",11.21,32.91,180,1.08)
    b:box(11.25,4.14,29,2.9,0.12,0.45,0x01fff4dd)
    b:light(11.25,3.69,29,6,0xffefdd,0.92)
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

local function evidence(b)
    for _,z in ipairs({36,39,42,45}) do rack(b,-11.28,z) end
    b:prop("kcpd_counter",-7.52,41,90)
    b:prop("kcpd_counter",-7.52,38.96,90)
    b:prop("kcpd_laptop",-7.52,38.96,-90,1.04)
    b:prop("kcpd_report",-7.52,40.46,90,1.04)
    b:prop("polizei_transportkoffer",-7.52,41.38,86,1.04)
    for i=0,1 do b:part(Boards.chart,-7.5+i*0.8,0,35.09,0,{color=navy,seed=i+1}) end
    b:part(E.tray,-7.52,1.04,39.7,90)
    E.filesSolid(b,-9.2,45.5,180,{count=4,color=0x6c7a80})
end

return function(b)
    require("games.linden.klint.kcpd.forensics")(b)
    briefing(b)
    planning(b)
    evidence(b)
end
