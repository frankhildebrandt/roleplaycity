local M = require("games.linden.scenery.materials")
local oak,navy,brass = M.planks+0x774632,0x243945,0xb79a69

-- Set the desk broadside to the windows with a clear view towards the corridor.
local function desk(b,side,z,chief)
    local x,yaw = side*10.56,side*90
    b:prop("polizei_schreibtisch",x,z,yaw)
    b:prop("polizei_drehstuhl",x+side*1.03,z,-yaw)
    b:prop("kcpd_laptop",x,z,yaw,0.761)
    b:prop("kcpd_files",x,z+side*0.57,yaw+6,0.761)
    b:prop("polizei_schreibtischlampe",x-side*0.244,z-side*0.73,yaw+39,0.761)
    if chief then
        b:prop("kcpd_chief",x+0.36,z-0.02,90,0.761)
        for s=-1,1,2 do b:prop("polizei_stuhl",x+1.4,z+s*0.53,-90) end
    else
        b:prop("polizei_stuhl",x-side*1.12,z,yaw)
    end
end

local function cabinet(b,x,z)
    b:wall(x,0.472,z,3.8,0.944,0.64,oak)
    b:box(x,0.96,z,3.87,0.051,0.69,navy)
    for i=-1,1 do
        b:box(x+i*1.24,0.506,z-0.321,1.204,0.788,0.026,oak)
        b:box(x+i*1.24,0.736,z-0.349,0.29,0.039,0.039,brass)
    end
    b:prop("kcpd_radio",x+0.55,z,180,0.987)
    b:prop("kcpd_files",x-1.11,z,178,0.987)
end

local function suite(b,side,z,rear,display)
    local x = side*9.5
    desk(b,side,z)
    if rear<46 then
        cabinet(b,x,rear-0.414)
        b:prop(display,x,rear-0.09,180,1.38)
    else
        b:prop(display,x,39.09,0,1.38)
    end
    b:prop("krankenhaus_gruenpflanze",side*12.98,rear-1,0)
end

local function chief(b)
    desk(b,-1,8.35,true)
    b:box(-10.25,0.014,8.35,5.15,0.018,3.84,navy)
    b:box(-10.25,0.025,8.35,4.94,0.01,3.65,0x3e5861)
    b:prop("krankenhaus_gruenpflanze",-12.97,5.31,0)
    b:prop("kcpd_clock",-6.38,15.91,180,1.95)
    cabinet(b,-10.65,15.585)
    b:prop("kcpd_map",-10.65,15.91,180,1.36)
    b:prop("eigenheim_samtsofa",-12.57,12.68,90)
    b:prop("friseur_couchtisch",-11.08,12.68,0)
end

local function conference(b)
    for i=-1,1 do b:prop("polizei_besprechungstisch",8.84,10+i*2.12,0) end
    for side=-1,1,2 do
        for i=-2,2 do
            b:prop("polizei_stuhl",8.84+side*1.06,10+1.17*i,-side*90)
        end
        b:prop("kcpd_laptop",8.84+side*0.28,10+side*1.16,side*90,0.761)
        b:prop("kcpd_report",8.84+side*0.31,10-side*2.32,side*90,0.761)
    end
    b:prop("polizei_aufnahmegeraet",8.84,10,0,0.761)
    b:prop("kcpd_map",6.53,15.91,180,1.25)
    b:prop("krankenhaus_gruenpflanze",12.82,5.21,0)
    b:prop("krankenhaus_gruenpflanze",9.27,16.79,0)
    b:prop("kcpd_board",11.16,23.91,180,1.24)
    b:prop("eigenheim_samtsofa",12.95,19.86,-90)
    b:prop("friseur_couchtisch",11.27,19.86,0)
    b:light(11.25,3.67,20,5.6,0xffedcd,0.89)
    b:box(11.25,4.13,20,2.5,0.1,0.48,0x01fff4dd)
end

local function lounge(b)
    for i=-1,1 do b:prop("polizei_kuechenblock",-9.5+i*1.2,32.43,0) end
    b:prop("polizei_kuehlschrank",-11.76,32.49,0)
    b:prop("polizei_kaffeeautomat",-10.72,32.41,0,0.916)
    b:prop("polizei_becher",-10.72,32.598,0,0.997)
    b:prop("polizei_spuele",-9.5,32.43,0,0.916)
    b:prop("polizei_wandregal",-10.55,32.09,0,1.78)
    b:prop("polizei_fliesenbild",-8.52,32.09,0,1.63)
    b:prop("polizei_besprechungstisch",-10.15,36.98,90)
    for side=-1,1,2 do
        b:prop("polizei_stuhl",-10.64,36.98+side*1.02,side==1 and 180 or 0)
        b:prop("polizei_stuhl",-9.66,36.98+side*1.02,side==1 and 180 or 0)
    end
    b:prop("polizei_becher",-10.63,36.71,0,0.761)
    b:prop("eigenheim_samtsofa",-12.63,42.55,90)
    b:prop("eigenheim_samtsofa",-8.95,42.55,-90)
    b:prop("friseur_couchtisch",-10.79,42.55,0)
    b:prop("krankenhaus_gruenpflanze",-12.89,44.88,0)
    b:prop("krankenhaus_wasserspender",-6.55,32.54,0)
end

return function(b)
    chief(b)
    suite(b,-1,20,24,"kcpd_map")
    suite(b,-1,28,32,"kcpd_notices")
    suite(b,1,28,32,"kcpd_map")
    suite(b,1,35.5,39,"kcpd_notices")
    suite(b,1,42.5,46,"kcpd_clock")
    conference(b)
    lounge(b)
end
