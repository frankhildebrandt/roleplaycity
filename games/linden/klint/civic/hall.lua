local R = require("games.linden.klint.civic.rooms")
local F = require("games.linden.klint.kcpd.lobby.fittings")
local O = require("games.linden.klint.civic.ornament")
local Boards = require("games.linden.klint.fitout.boards")
local directory = require("games.linden.klint.civic.directory")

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

-- Two windows each, one waiting line between them, and a number for everybody else.
local function queue(b)
    for i,x in ipairs({6,8,12,14}) do
        b:box(x,2.72,-0.55,0.62,0.44,0.07,b.site.trim)
        b:sign(tostring(i),x,2.72,-0.51,0.24,0)
        for s=-1,1,2 do b:box(x+s*0.24,3.58,-0.55,0.014,1.3,0.014,F.brass) end
    end
    b:part(O.queue,10,0,0.9,0,{posts=3,gap=1,color=b.site.trim})
    b:solid(10,0.49,1.9,0.3,0.98,2.3)
    b:part(O.tickets,3.9,0,3.2,-150,b.site.trim)
    b:solid(3.9,0.7,3.2,0.4,1.4,0.36)
    b:box(10,2.3,-3.26,1.5,0.86,0.06,F.navy)
    b:sign("A 47",10,2.42,-3.22,0.27,0,0xffb44d)
    b:sign("3",10,2.06,-3.22,0.2,0,0x9fe0c8)
end

-- Permit desks stand in bays. Their files line the wall behind the last one.
local function permits(b)
    for _,x in ipairs({7,11}) do
        b:wall(x,0.72,9,0.07,1.44,2.6,0x8c9a8e)
        b:box(x,1.46,9,0.1,0.04,2.64,b.finish.panel)
    end
    b:part(O.files,16.82,0,11,-90,4)
    b:solid(16.82,0.75,11,0.66,1.5,2)
    b:part(Boards.cork,17.14,0,8.4,-90,{w=1.7,seed=5})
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
    queue(b)
    permits(b)
    b:part(O.seal,0,0,-11.5,180,b.site.trim)
    directory(b,-8.87,-13.3,90,{{"2","Council chamber"},{"1","Mayor  /  Registry"},{"0","Records  /  Permits"}})
    b:prop("polizei_wanduhr",4.8,-3.27,0,2.38)
    b:prop("klint_bild_viadukt",13.4,-3.28,0,1.72)
    b:part(Boards.chart,7,0,-3.29,0,{w=1.3,h=0.95,color=b.site.trim,seed=4})
    b:prop("klint_bild_horizont",-17.14,11,90,1.5)
    b:prop("klint_bild_gezeiten",8,-3.52,180,1.5)
    b:part(Boards.cork,-12,0,6.12,0,{w=1.8,seed=9})
    for i=-1,1 do b:prop("polizei_stuhl",9+i*1.1,5.3,180) end
    for _,x in ipairs({5,9,13}) do
        R.desk(b,x,9.5)
        F.lamp(b,x,9.5)
        b:prop("krankenhaus_gruenpflanze",x,14.7)
    end
    for i=-1,1 do
        b:prop("polizei_stuhl",9+i*1.1,4,180)
    end
    b:prop("krankenhaus_wasserspender",16.77,3,-90)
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
    b:part(O.arch,10,0,-12.4,0)
    for s=-1,1,2 do
        R.panelling(b,10+s*(s>0 and 7.17 or 6.89),s>0 and -16.1 or 8.2,16.1,-s)
        b:part(O.flag,10+s*3.9,0,-13.6,0,{b.site.trim,F.brass})
    end
    for i,name in ipairs({"beton","pylon","kupfer"}) do b:prop("klint_bild_"..name,2.87,-13+i*3.4,-90,1.3) end
    b:prop("klint_bild_reede",-8.87,-2,90,1.5)
    b:prop("klint_bild_viadukt",-17.14,11,90,1.5)
    b:part(Boards.cork,-12,0,6.12,0,{w=1.8,seed=3})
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
    b:part(Boards.status,-17.15,0,-8,90,{w=3,h=1.3,color=b.site.trim,seed=6})
    for s=-1,1,2 do b:part(O.flag,5+s*5.1,0,-15.1,0,{b.site.trim,F.brass}) end
    b:part(O.model,-5.2,0,-9.5,0,b.site.trim)
    b:solid(-5.2,0.41,-9.5,2.5,0.82,1.7)
    F.lamp(b,-5.2,-9.5)
    R.panelling(b,17.17,-16.1,16.1,-1)
    b:prop("polizei_wanduhr",17.1,3,-90,2.9)
    b:prop("klint_bild_horizont",-17.14,9,90,1.5)
    for i=-1,1 do b:box(5+1.92*i,1.05,-10.55,0.44,0.1,0.05,F.brass) end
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
