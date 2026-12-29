local F = require("games.linden.klint.kcpd.lobby.fittings")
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
    for i=0,8 do b:prop("polizei_schliessfach",5.2+i*0.59,20.52,0) end
    b:prop("kcpd_notices",4.14,23.8,90,1.26)
    b:prop("polizei_wartebank",4.66,23.86,90)
    b:prop("polizei_schreibtisch",9.6,24,-90)
    b:prop("kcpd_files",9.61,24.36,-90,0.77)
    b:prop("kcpd_report",9.6,23.8,-90,0.77)
    F.lamp(b,7.5,23.55)
    photograph(b)
    counsel(b,4,1)
    counsel(b,9,2)
    F.partition(b,0,32,14,18,16,2.1,"bars","CUSTODY")
    b:prop("polizei_wartebank",17.25,36,-90)
    for _,x in ipairs({7.5,14.5}) do F.lamp(b,x,29.88) end
    F.lamp(b,16,36.4)
end
