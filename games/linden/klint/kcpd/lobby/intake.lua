local F = require("games.linden.klint.kcpd.lobby.fittings")
local E = require("games.linden.klint.kcpd.equipment")
local Boards = require("games.linden.klint.fitout.boards")
local Safety = require("games.linden.klint.fitout.safety")
local Finish = require("games.linden.klint.kcpd.finish")
local Acoustics = require("games.linden.klint.kcpd.lobby.acoustics")

-- Counsel arrives from the interview corridor. Clients arrive from the cell gallery.
local function counsel(b,west,index)
    local x, entry = west+2.86,west+1.16
    local name = "COUNSEL 0"..index
    local front = F.partition(b,0,32,west,west+5,entry,1.48,"privacy",name)
    local back = F.partition(b,0,39,west,west+5,entry,1.48,"privacy")
    b:sign(name,entry,2.93,32.14,0.184,0)
    local room = Acoustics.room(b,west,west+5,32,39,front)
    room.backDoor = back
    b:box(x,2.91,39.128,2.46,0.55,0.067,F.navy)
    b:sign(name,x,2.93,39.181,0.19,0)
    F.wall(b,west+5,35.5,0.18,7)
    b:wall(x,0.38,35.5,1.78,0.76,0.88,F.oak)
    for s=-1,1,2 do
        b:prop("polizei_stuhl",x,35.5+s*1.1,s>0 and 180 or 0)
        b:box(west+4.86,1.76,35.5+s*1.42,0.09,2.53,2.62,0x405655)
    end
    b:prop("kcpd_report",x+0.27,35.6,13,0.76)
    b:prop("polizei_becher",x-0.61,35.25,0,0.76)
    b:prop("kcpd_clock",west+4.78,35.5,-90,2.47)
    b:prop("krankenhaus_gruenpflanze",west+4.18,38.17,0)
    F.lamp(b,x,35.5)
end

local function photograph(b)
    b:box(14.55,1.31,20.18,3.52,2.62,0.12,0xd4cfc5)
    for j=0,14 do
        local y = 0.7+j*0.1
        b:box(14.55,y,20.25,2.62,0.018,0.015,F.steel)
        if j%3==0 then b:sign(tostring(70+10*j),16,y,20.27,0.113,0,0x415159) end
    end
    b:post(14.55,0,24.53,0.49,0.09,F.steel)
    b:post(14.55,0.09,24.53,0.055,1.41,F.steel)
    b:wall(14.55,1.61,24.53,0.45,0.27,0.39,F.navy)
    b:box(14.55,1.62,24.27,0.16,0.16,0.13,0x142125)
    b:box(14.55,1.62,24.2,0.13,0.13,0.017,0x15354758)
    b:box(14.55,1.63,24.74,0.32,0.19,0.04,0x375364)
    F.lamp(b,14.55,22.64)
    b:part(E.footprints,14.55,0.002,20.85,0)
    for s=-1,1,2 do
        b:part(E.softbox,14.7+s*1.2,0,24.3,180-s*18)
        b:solid(14.7+s*1.2,1.1,24.3,0.3,2.2,0.3)
    end
    b:part(E.scanner,11.42,0,22.3,90)
    b:solid(11.42,0.9,22.3,0.6,1.8,0.84)
    b:part(Safety.gloves,11.09,0,23.3,90)
    b:part(Boards.chart,11.09,0,24.1,90,{color=F.navy,seed=3})
    b:part(Boards.chart,11.09,0,24.9,90,{color=0x7a3b32,seed=4})
end

-- Property is counted, bagged and shelved in front of its owner.
local function property(b)
    for i=0,8 do b:prop("polizei_schliessfach",5.2+i*0.59,20.52,0) end
    b:part(Boards.cork,4.11,0,22,90,{w=1.4,h=0.9,seed=4})
    b:prop("polizei_wartebank",4.66,23.86,90)
    b:part(E.bar,4.1,0,23.86,90,1.7)
    b:prop("polizei_schreibtisch",9.6,24,-90)
    b:prop("kcpd_files",9.61,24.5,-90,0.77)
    b:part(E.tray,9.56,0.77,23.95,-90)
    b:part(E.tray,9.56,0.77,23.46,-84)
    b:part(E.belongings,10.66,0,26.45,-90)
    b:solid(10.66,1,26.45,0.46,2,2.2)
    b:part(Safety.gloves,10.9,0,22.1,-90)
    F.lamp(b,7.5,23.55)
end

-- Weapons stay outside custody. The crew finds its orders on the way in.
local function corridor(b)
    b:part(E.lockboxes,9.3,0,27.87,0)
    b:part(Boards.cork,7.9,0,31.89,180,{w=1.8,h=1,seed=6})
    b:part(Safety.cabinet,12.6,0,31.89,180)
    for _,x in ipairs({7.5,14.5}) do F.lamp(b,x,29.88) end
    F.lamp(b,16,36.4)
    for _,r in ipairs({{4.1,20.1,10.9,27.66},{11.1,20.1,17.76,27.66},{4.1,27.86,17.76,31.9},{14.1,32.1,17.76,39.9}}) do Finish.ceiling(b,unpack(r)) end
    for i=0,1 do Finish.ceiling(b,4.1+i*5,32.1,8.9+i*5,38.9) end
end

return function(b)
    F.partition(b,-1,4,20,40,30,2.14,"steel","INTAKE")
    b:sign("INTERVIEWS",4.14,2.93,30,0.185,90)
    b:door(18,30,2.4,90,"steel").tint = F.smoked
    F.wall(b,11,23.88,0.18,7.76)
    F.partition(b,0,27.76,4,11,6.11,1.76,"steel","PROPERTY")
    F.partition(b,0,27.76,11,18,12.65,1.76,"steel","IDENTIFICATION")
    b:sign("PROPERTY",6.11,2.93,27.9,0.185,0)
    b:sign("IDENTIFICATION",12.65,2.93,27.9,0.171,0)
    property(b)
    photograph(b)
    counsel(b,4,1)
    counsel(b,9,2)
    F.partition(b,0,32,14,18,16,2.1,"bars","CUSTODY")
    b:prop("polizei_wartebank",17.25,36,-90)
    corridor(b)
end
