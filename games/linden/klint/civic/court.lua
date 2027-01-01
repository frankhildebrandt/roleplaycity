local F = require("games.linden.klint.kcpd.lobby.fittings")
local R = require("games.linden.klint.civic.rooms")
local O = require("games.linden.klint.civic.ornament")
local Boards = require("games.linden.klint.fitout.boards")
local directory = require("games.linden.klint.civic.directory")
local security = require("games.linden.klint.civic.security")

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
    security(b,0,10)
    b:part(O.queue,-1.6,0,11.5,0,{posts=3,gap=1.1,color=F.navy})
    b:solid(-1.6,0.49,12.6,0.3,0.98,2.5)
    directory(b,5,-2.07,0,{{"2","Courtroom 2  /  Library"},{"1","Courtroom 1  /  Jury"},{"0","Clerk  /  Counsel"}})
    b:part(Boards.status,10.2,0,-2.07,0,{w=2.4,h=1.3,color=F.navy,seed=7})
    b:prop("polizei_wanduhr",7.7,-2.05,0,2.3)
    b:prop("klint_bild_fassade",-8.87,-1.5,90,1.3)
    b:prop("klint_bild_viadukt",-17.14,10,90,1.5)
    b:prop("klint_bild_horizont",17.14,3,-90,1.5)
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
    for sign=-1,1,2 do b:part(O.flag,1+sign*5.3,0,-13.9,0,{0x2c4f7c,F.brass}) end
    b:prop("polizei_wanduhr",7.37,-9,-90,2.6)
    R.panelling(b,17.17,-2,15.1,-1)
    R.panelling(b,-17.17,5.2,15.1,1)
    b:prop("klint_bild_horizont",-17.1,10,90,2.75)
    b:prop("klint_bild_gezeiten",17.1,10,-90,2.75)
    b:wall(5.43,0.48,-4.86,2.06,0.96,0.16,F.oak)
    b:wall(4.44,0.48,-3.99,0.13,0.96,1.84,F.oak)
    b:prop("polizei_stuhl",5.38,-3.77,180)
    b:prop("polizei_stuhl",-2.88,-6.9)
    R.audience(b,1,6.38,5,6)
    R.lounge(b,-12,10)
    R.lounge(b,12,10)
    F.lamp(b,12,2)
end

-- The small courtroom sits in front of the holding cells, so an escort never crosses the public hall.
local function hearing(b)
    local x = 8
    b:along(1.5,-2.2,3,-0.5,"Judge","privacy")
    b:along(1.5,3,15.3,13.4,"Courtroom 2")
    R.bench(b,x,1)
    b:wall(x,2.125,-2.02,8.4,4.25,0.16,F.oak)
    for i=-8,8 do b:box(x+i*0.49,2.1,-1.9,0.18,4.2,0.1,F.navy) end
    R.rug(b,x,3.6,5,2.6)
    for sign=-1,1,2 do
        local u = x+sign*2.8
        b:prop("polizei_besprechungstisch",u,5.2,90)
        for side=-1,1,2 do
            b:prop("polizei_stuhl",u+side*0.52,6.31,180)
            b:prop("kcpd_report",u+side*0.52,5.2,side*7,0.764)
        end
        b:wall(x+sign*3.6,0.49,7.7,5.2,0.98,0.12,F.oak)
        b:box(x+sign*3.6,1,7.7,5.28,0.09,0.21,F.brass)
        for _,z in ipairs({5,11}) do F.lamp(b,x+sign*4.4,z) end
    end
    R.audience(b,x,9.1,3,4)
    for sign=-1,1,2 do b:part(O.flag,x+sign*4.6,0,-1.6,0,{0x2c4f7c,F.brass}) end
    R.panelling(b,17.17,-2,15.1,-1)
    b:prop("polizei_wanduhr",17.1,6,-90,2.7)
    b:wall(13.5,0.48,0.5,0.13,0.96,2.6,F.oak)
    b:wall(16.1,0.48,1.8,2.4,0.96,0.13,F.oak)
    b:prop("polizei_stuhl",16.5,0.9,-90)
    F.lamp(b,15.2,-0.4)
end

local function cells(b)
    b:along(1.5,-15.3,-2.2)
    b:secure(b:across(-2.2,1.5,17.3,15.2,"Dock","steel"))
    b:secure(b:along(13.45,-15.3,-2.2,-7,"Holding","bars"))
    for i=0,3 do
        b:prop("polizei_stuhl",16.5,-11+i*2,-90)
        b:prop("polizei_schliessfach",2.2+i*0.63,-14.86,0)
    end
    b:prop("kcpd_counter",5,-9.4)
    b:prop("kcpd_files",4.6,-9.4,0,1.04)
    b:prop("polizei_drehstuhl",5,-10.5)
    for _,x in ipairs({4.9,15.4}) do F.lamp(b,x,-9) end
    F.lamp(b,8,-3.85)
end

local function library(b)
    b:along(-9,-4,5,3.4,"Library")
    b:across(5,-17.2,-9)
    for i=0,2 do b:prop("eigenheim_buecherwand",-16.89,-2.6+i*2.52,90) end
    F.table(b,-12.6,-1.2)
    F.table(b,-12.6,2)
    F.lamp(b,-13,0)
end

local function upper(b)
    b:along(-9,-15.3,-4,-9,"Chief Judge")
    b:across(-4,-17.2,-9)
    R.office(b,-13,-10)
    library(b)
    b:prop("klint_bild_nacht",-8.87,-1.5,90,1.3)
    b:prop("klint_bild_reede",-17.14,10,90,1.5)
    b:part(Boards.cork,1.38,0,8.4,-90,{w=2,seed=4})
    cells(b)
    hearing(b)
    R.lounge(b,-12,10)
    R.lounge(b,-4,-10.4)
    for _,z in ipairs({5.4,12.4}) do F.lamp(b,-3.6,z) end
end

local floors = {[0]=lobby,chamber,upper}

return function(b)
    floors[b.floor](b)
end
