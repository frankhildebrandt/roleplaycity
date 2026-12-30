local R = require("games.linden.klint.civic.rooms")
local F = require("games.linden.klint.kcpd.lobby.fittings")

-- A brass relief of the city and its harbour marks the council chamber.
local function relief(b)
    b:wall(5,2.1,-15.7,9,4.2,0.2,F.oak)
    b:box(5,2.27,-15.56,8.5,3.15,0.11,b.site.trim)
    local heights = {6,9,4,12,8,15,12,6,9,18,24,16,7,9,3,14,9,6,11,7,4}
    for i,h in ipairs(heights) do
        local x = 5+(i-11)*0.37
        b:box(x,1.51+h*0.044,-15.46,0.31,h*0.088,0.1,F.brass)
        b:box(x,1.32,-15.46,0.25,0.07,0.09,F.brass)
        if i%2==0 then b:box(x,1.14,-15.46,0.35,0.044,0.09,F.brass) end
    end
    b:box(5,3.93,-15.37,8.56,0.082,0.36,F.light)
    b:light(5,3.62,-14.5,6.1,0xffdca3,1.2)
end

-- A clear north-south route links the street to the garden door and both galleries.
local function registry(b)
    b:along(-9,-16.3,-4,-9,"Records")
    b:across(-4,-17.25,-9)
    b:along(-9,-4,6,3.8,"Permits")
    b:across(6,-17.25,-9)
    R.office(b,-13,-10)
    R.office(b,-13,0)
    for i=0,3 do b:prop("eigenheim_buecherwand",-16.89,-14+i*2.52,90) end
    b:along(12.8,-16.3,-10,-12.45,"WC","privacy")
    b:across(-10,12.8,17.25)
    R.wash(b,15,-16.07,1)
    R.lounge(b,-11,11)
    R.lounge(b,7,-11)
    R.counter(b,7,0)
    R.counter(b,13,0)
    b:across(-3.4,3.8,17.25)
    b:prop("kcpd_map",8,-3.28,0,1.3)
    b:prop("kcpd_board",13,-3.28,0,1.33)
    b:prop("kcpd_clock",4.8,-3.27,0,2.38)
    for _,x in ipairs({5,9,13}) do
        R.desk(b,x,9.5)
        F.lamp(b,x,9.5)
        b:prop("krankenhaus_gruenpflanze",x,14.7)
    end
    for i=-1,1 do
        b:prop("polizei_stuhl",9+i*1.1,4,180)
    end
    b:prop("krankenhaus_wasserspender",16.77,3,-90)
    b:prop("kcpd_notices",17.2,6,-90,1.33)
    b:prop("krankenhaus_gruenpflanze",-1.92,-15.58)
end

local function weddings(b)
    b:along(-9,-16.3,-4,-8,"Mayor")
    b:along(-9,-4,6,3.8,"Registry")
    b:across(-4,-17.25,-9)
    b:across(6,-17.25,-9)
    R.office(b,-13,-10)
    R.office(b,-13,0)
    R.lounge(b,-11,11)
    R.lounge(b,-2,-10)
    b:along(3,-16.3,16.3,7,"Ceremonies")
    R.rug(b,10,0,3,26)
    R.bench(b,10,-10)
    for side=-1,1,2 do
        local x = 10+side*4.68
        b:prop("krankenhaus_gruenpflanze",x,-10)
        b:prop("restaurant_stuhl",10+side*0.68,-7,180)
        for i=0,4 do
            b:wall(x,0.46,-5+4*i,0.46,0.92,0.46,F.oak)
            b:prop("krankenhaus_blumen",x,-5+4*i,0,0.924)
        end
        for _,z in ipairs({-4,2,8,14}) do F.lamp(b,x,z) end
    end
    R.audience(b,10,-3,6,3)
    b:prop("eigenheim_konsole",10,-14.5)
    b:prop("krankenhaus_blumen",10,-14.5,0,0.932)
end

local function council(b)
    relief(b)
    b:along(-9,-16.3,0,-8,"Caucus")
    b:across(0,-17.25,-9)
    for _,z in ipairs({-12,-7,-3}) do
        F.table(b,-13,z)
        F.lamp(b,-13,z)
    end
    b:prop("kcpd_board",-16.99,-8,90,1.35)
    R.lounge(b,-12,9)
    R.bench(b,5,-11)
    R.rug(b,5,-4,7.5,9)
    for side=-1,1,2 do
        local x = 5+side*5.7
        for i=-2,2 do
            local z = -4+i*2.12
            b:prop("polizei_besprechungstisch",x,z)
            b:prop("polizei_stuhl",x+side*1.1,z,-side*90)
            b:prop("kcpd_report",x,z,side*90,0.764)
        end
        for _,z in ipairs({-8,-2,7,12}) do F.lamp(b,x,z) end
        b:prop("krankenhaus_gruenpflanze",5+side*5,-13.6)
    end
    b:wall(5,0.56,0,1.1,1.12,0.63,F.oak)
    b:prop("kcpd_report",5,0,0,1.122)
    R.audience(b,5,6.4,5,6)
end

local floors = {[0]=registry,weddings,council}
return function(b)
    floors[b.floor](b)
    for _,z in ipairs({-12,-5,4,12}) do F.lamp(b,0,z) end
    for side=-1,1,2 do
        b:box(side*1.75,0.006,0,0.055,0.012,32,F.brass)
        b:box(side*1.75,4.08,0,0.22,0.32,32.4,b.site.trim)
        b:box(side*1.75,3.9,0,0.12,0.045,32.4,F.brass)
    end
end
