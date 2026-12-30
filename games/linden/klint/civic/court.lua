local F = require("games.linden.klint.kcpd.lobby.fittings")
local R = require("games.linden.klint.civic.rooms")

-- The yard door opens into a separate receiving wing. Only the east stair reaches the dock.
local function custody(b)
    b:along(-2,-15.3,-2.2)
    b:across(-2.2,-2,17.3)
    b:secure(b:along(3,-15.3,-2.2,-5.1,"Escort","bars"))
    b:secure(b:along(13.45,-15.3,-2.2,-7,"Holding","bars"))
    for i=0,3 do
        b:prop("polizei_stuhl",16.5,-11+i*2,-90)
        b:prop("polizei_schliessfach",5.3+i*0.63,-14.86,0)
        b:prop("polizei_stuhl",-1.36,-11+i*1.35,90)
    end
    b:prop("kcpd_counter",5.5,-10.9)
    b:prop("kcpd_files",5.1,-10.9,0,1.04)
    b:prop("polizei_drehstuhl",5.5,-12)
    b:prop("kcpd_clock",2.88,-9,-90,2.4)
    for _,x in ipairs({0.6,5.5,14.7}) do F.lamp(b,x,-9) end
    F.lamp(b,9,-3.85)
end

local function lobby(b)
    custody(b)
    b:along(-9,-15.3,-4,-8.5,"Clerk")
    b:across(-4,-17.25,-9)
    b:along(-9,-4,5,3.3,"Counsel","privacy")
    b:across(5,-17.25,-9)
    R.office(b,-13,-10)
    F.table(b,-13,0)
    F.lamp(b,-13,0)
    R.lounge(b,-10,10)
    R.counter(b,6,1)
    R.lounge(b,11.5,4.6)
    b:across(8,12.8,17.2)
    b:along(12.8,8,15.3,11,"WC","privacy")
    R.wash(b,15,8,1)
    for sign=-1,1,2 do
        b:wall(sign*1.58,1.27,10,0.26,2.54,0.89,F.steel)
        b:box(sign*1.58,2.5,10.45,0.19,0.07,0.031,0x016affbb)
    end
    b:wall(0,2.63,10,3.42,0.25,0.89,F.navy)
    b:wall(3.83,0.41,10,3.94,0.82,1.07,F.steel)
    for i=-6,6 do b:box(3.83+i*0.29,0.85,10,0.24,0.06,0.93,0x858d90) end
    b:prop("polizei_stuhl",4,8.85)
    b:prop("kcpd_radio",4,10,180,0.885)
    for _,z in ipairs({1,6,12}) do F.lamp(b,0,z) end
    F.lamp(b,7,10)
    F.lamp(b,-5,-9)
end

local function chamber(b)
    b:along(-9,-15.3,-4,-9,"Judge")
    b:across(-4,-17.2,-9)
    b:along(-9,-4,5,3.4,"Jury")
    b:across(5,-17.2,-9)
    R.office(b,-13,-10)
    F.table(b,-13,-1.6)
    F.table(b,-13,1.8)
    F.lamp(b,-13,0)
    b:secure(b:along(7.5,-15.3,-2.2,-3.84,"Escort","steel"))
    b:across(-2.2,7.5,17.3)
    F.lamp(b,11,-3.86)
    F.lamp(b,14,-10)
    R.bench(b,1,-10.4)
    b:wall(1,2.125,-14.7,10,4.25,0.18,F.oak)
    for i=-10,10 do b:box(1+i*0.47,2.1,-14.54,0.18,4.2,0.14,F.navy) end
    b:box(1,2.5,-14.42,4.36,2.8,0.14,F.navy)
    b:box(1,3.98,-14.31,4.51,0.06,0.25,F.light)
    b:light(1,3.78,-13.6,4.7,0xffd792,0.87)
    for i=-3,3 do
        b:box(1,4.08,0.7+i*4.05,12.4,0.3,0.22,F.oak)
        b:box(1,3.92,0.7+i*4.05,12.4,0.04,0.17,F.brass)
    end
    R.rug(b,1,-6.8,5,5.1)
    for sign=-1,1,2 do
        local x = 1+sign*3.1
        b:prop("polizei_besprechungstisch",x,-0.5,90)
        for side=-1,1,2 do
            b:prop("polizei_stuhl",x+side*0.52,0.61,180)
            b:prop("kcpd_report",x+side*0.52,-0.5,side*7,0.764)
        end
        b:wall(1+sign*4.76,0.49,4,6.52,0.98,0.12,F.oak)
        b:box(1+sign*4.76,1,4,6.61,0.09,0.21,F.brass)
        for _,z in ipairs({0,7,12}) do F.lamp(b,1+sign*5,z) end
    end
    b:wall(5.43,0.48,-4.86,2.06,0.96,0.16,F.oak)
    b:wall(4.44,0.48,-3.99,0.13,0.96,1.84,F.oak)
    b:prop("polizei_stuhl",5.38,-3.77,180)
    b:prop("polizei_stuhl",-2.88,-6.9)
    R.audience(b,1,6.38,5,6)
    R.lounge(b,-12,10)
    R.lounge(b,12,10)
    F.lamp(b,12,2)
end

return function(b)
    if b.floor==0 then lobby(b) else chamber(b) end
end
