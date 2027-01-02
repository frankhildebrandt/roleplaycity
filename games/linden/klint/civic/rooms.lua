local F = require("games.linden.klint.kcpd.lobby.fittings")
local counter = require("games.linden.klint.civic.counter")
local Rooms = {}

function Rooms.rug(b,x,z,w,d)
    b:box(x,0.005,z,w,0.01,d,b.site.trim)
    b:box(x,0.013,z,w-0.18,0.006,d-0.18,F.brass)
    b:box(x,0.018,z,w-0.25,0.005,d-0.25,b.site.trim)
end

function Rooms.desk(b,x,z)
    b:prop("polizei_schreibtisch",x,z,180)
    b:prop("polizei_drehstuhl",x,z-1.09)
    b:prop("klint_laptop",x,z,180,0.761)
    b:prop("polizei_schreibtischlampe",x+0.69,z-0.12,156,0.761)
    b:prop("klint_files",x-0.58,z,170,0.761)
    for side=-1,1,2 do b:prop("polizei_stuhl",x+side*0.57,z+1.25,180) end
end

-- Put the client seats in the pool of light, away from the door swing and the bookcase.
function Rooms.office(b,x,z)
    Rooms.rug(b,x,z,4.4,4)
    Rooms.desk(b,x,z)
    b:prop("eigenheim_buecherwand",x,z-2.55)
    b:prop("krankenhaus_gruenpflanze",x+2.02,z-2.31)
    F.lamp(b,x,z)
end

function Rooms.lounge(b,x,z)
    Rooms.rug(b,x,z,5.3,3.8)
    for side=-1,1,2 do b:prop("eigenheim_samtsofa",x+side*2,z,-90*side) end
    b:prop("friseur_couchtisch",x,z)
    b:prop("krankenhaus_zeitschrift",x+0.22,z,-16,0.494)
    b:prop("krankenhaus_blumen",x-0.24,z,0,0.494)
    b:prop("eigenheim_korbleuchte",x,z,0,4.24)
    b:light(x,3.1,z,6.6,0xffdbab,0.93)
end

function Rooms.counter(b,x,z)
    b:part(counter,x,0,z,0,{panel=b.finish.panel,trim=b.site.trim})
    b:solid(x,0.52,z,4.08,1.04,0.87)
    for side=-1,1,2 do
        local u = x+side*1.02
        b:prop("polizei_drehstuhl",u,z-1.12)
        b:prop("klint_laptop",u,z,180,1.04)
        b:prop(side==1 and "klint_files" or "restaurant_klingel",u+side*0.67,z+0.09,0,1.04)
    end
    F.lamp(b,x,z)
end

-- The back wall and side partition are supplied by the surrounding wing.
function Rooms.wash(b,x,z,side)
    local yaw = -90*side
    b:prop("polizei_wc",x-side*0.63,z+0.61)
    b:prop("polizei_papierhalter",x-side*1.17,z+0.13,0,0.72)
    b:prop("krankenhaus_haltegriff",x-side*0.63,z+0.13,0,1.13)
    b:prop("polizei_waschbecken",x+side*1.79,z+2.95,yaw)
    b:prop("polizei_spiegel",x+side*2.08,z+2.95,yaw,1.2)
    b:prop("krankenhaus_spender",x+side*2.08,z+2.28,yaw,1.27)
    b:prop("autohaus_treteimer",x+side*1.76,z+1.49)
    F.lamp(b,x,z+2.7)
end

-- Painted plaster above a panel of boards and battens that lines one wall. Dir points into the room.
function Rooms.panelling(b,x,from,to,dir)
    local c,length = b.finish,to-from
    b:box(x+dir*0.02,1.25,(from+to)/2,0.04,2.5,length,c.panel)
    b:box(x+dir*0.045,2.53,(from+to)/2,0.09,0.08,length,c.trim)
    b:box(x+dir*0.045,0.09,(from+to)/2,0.05,0.18,length,c.base)
    for i=0,math.floor(length/1.2) do b:box(x+dir*0.05,1.3,from+i*1.2+0.06,0.03,2.3,0.1,c.panel) end
    b:box(x+dir*0.05,1.02,(from+to)/2,0.03,0.07,length,c.panel)
end

function Rooms.audience(b,x,z,rows,columns)
    for i=0,rows-1 do
        for sign=-1,1,2 do
            for j=1,columns do b:prop("polizei_stuhl",x+sign*(0.6+j*0.98),z+i*1.52,180) end
        end
    end
end

function Rooms.bench(b,x,z)
    b:wall(x,0.48,z,6,0.96,1,F.oak)
    b:box(x,0.97,z,6.14,0.084,1.1,b.site.trim)
    b:box(x,0.85,z+0.51,6,0.045,0.04,F.brass)
    for i=-1,1 do
        local u=x+1.92*i
        b:prop("polizei_drehstuhl",u,z-1.18)
        b:prop("klint_form",u,z,188,1.012)
        b:box(u,0.44,z+0.51,1.67,0.59,0.052,b.site.trim)
        b:box(u+0.54,1.17,z,0.032,0.32,0.032,F.steel)
        b:box(u+0.54,1.334,z,0.07,0.064,0.18,F.navy)
    end
    F.lamp(b,x,z)
end

return Rooms
