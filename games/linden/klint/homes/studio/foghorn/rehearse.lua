local M = require("games.linden.scenery.materials")
local Desks = require("games.linden.klint.homes.studio.things.desks")
local Keys = require("games.linden.klint.homes.studio.things.keys")
local Rooms = require("games.linden.klint.homes.studio.things.rooms")
local Sound = require("games.linden.klint.homes.studio.things.sound")
-- The upper storey of the studio: rehearsal room, office, meeting room, the writers' room and the tape archive.
local Rehearse = {}
local walnut,oak,copper = 0x5d3c26,0xa57443,M.lacquer+0xa8613c
local ochre,ox,moss,sand = M.wool+0xb98443,M.wool+0x7b3429,M.wool+0x59634a,M.wool+0xc9b48c
local black = 0x23282a

-- A low stage for the band and a mirror wall opposite.
function Rehearse.rehearsal(pen)
    pen:put("speicher_teppich",-1.5,2.8,0,0.002,1.3)
    pen:put("ton_drums",-1.5,3.4,180)
    pen:put("krankenhaus_hocker",-1.5,4.4,180)
    pen:put("ton_amp",-3.7,3.6,160)
    pen:put("ton_amp",-3.7,3.6,160,0.64)
    pen:put("ton_amp",0.9,3.8,190)
    pen:put("ton_gitarre",-3.6,2.3,150)
    pen:put("ton_gitarre",1.7,3.5,200)
    Keys.stack(pen,2.9,2.6,-120,2,2)
    for _,p in ipairs({{-2.6,1.4,180},{-0.3,1.2,180},{1.2,1.6,180}}) do pen:put("ton_mikro",p[1],p[2],p[3]) end
    for s=-1,1,2 do
        local k = pen:at(s*3.9,0,-0.1,180)
        pen:block(s*3.9,-0.1,0.6,0.5,2)
        k:bevel(0,0.5,0,0.62,1,0.5,0x1d2022,0.03)
        k:bevel(0,1.45,0,0.44,0.78,0.4,0x1d2022,0.03)
        k:tube(0,0.5,0.25,0,0.5,0.27,0.24,0.22,14,0x3a4144)
        k:tube(0,1.35,0.2,0,1.35,0.215,0.16,0.14,14,0x3a4144)
    end
    Sound.cable(pen,black,{-3.7,3.4,-3,2.1,-2.6,1.4})
    Sound.cable(pen,0x7b3429,{0.9,3.6,0.6,2.3,-0.3,1.2})
    Sound.coil(pen,2.1,0.6,black)
    for i=-1,1 do
        local x = pen:at(i*2.6,0,-pen.hd+0.16)
        x:box(0,1.35,0,2.5,2.1,0.03,M.lacquer+0x8fa0a2)
        x:box(0,0.27,0.01,2.56,0.06,0.05,walnut)
        x:box(0,2.43,0.01,2.56,0.06,0.05,walnut)
    end
    Sound.slats(pen,"x1",-4.4,4.4,0.3,3,oak)
    Sound.panels(pen,"z2",-4.1,4.1,0.5,3.3,{ox,ochre,moss},walnut)
    Sound.panels(pen,"x2",-4.6,-3.1,0.5,3,{ochre},walnut)
    Sound.panels(pen,"x2",0.6,4.6,0.5,3,{moss,ochre,ox},walnut)
    pen:put("klint_wohn_leinensofa",1.2,-4.2,0)
    pen:put("speicher_case",-3.5,-4,0)
    for i=-1,1,2 do Sound.cloud(pen,i*2.2,1.6,3.4,3.6,3.3,sand,2,0.12) end
    Rooms.pendant(pen,-2,-2.6,2.7,0.3,copper,6)
    Rooms.pendant(pen,2,-2.6,2.7,0.3,copper,6)
end

function Rehearse.office(pen)
    for i=0,1 do
        local z = 2.6-i*3.4
        for s=-1,1,2 do
            pen:put("polizei_schreibtisch",-2.1,z+s*0.45,s==1 and 0 or 180)
            pen:put("klint_laptop",-2.1,z+s*0.4,s==1 and 0 or 180,0.77)
            pen:put("polizei_schreibtischlampe",-2.8,z+s*0.4,90,0.77)
            pen:put("klint_files",-1.45,z+s*0.45,s*15,0.77)
            pen:put("polizei_drehstuhl",-2.1,z+s*1.2,s==1 and 180 or 0)
        end
        Rooms.pendant(pen,-2.1,z,2.4,0.4,copper,6)
    end
    Rooms.shelf(pen,"x2",1.2,5,2.3,walnut,{0xe6dcc6,0x35586a,0x8c3e32,0xd9a63f,0x59634a})
    pen:put("klint_wohn_leinensofa",2.4,4.2,180)
    pen:put("klint_wohn_couchtisch",2.4,2.55)
    pen:put("klint_teppich_hafen",2.4,3.1,0,0.002,1.2)
    pen:put("zitrusbaum",4.3,4.5)
    pen:put("krankenhaus_gruenpflanze",-4.4,4.5)
    pen:lean("klint_bild_kupfer","x1",-1,1.3,nil,0.9)
    Rooms.pendant(pen,2.4,-2.6,2.5,0.34,copper,6)
    Rooms.pendant(pen,2.4,2.8,2.4,0.34,copper,6)
end

function Rehearse.meeting(pen)
    local k = pen:at(0,0,0.6)
    pen:block(0,0.6,1.3,3.6,0.76)
    k:bevel(0,0.735,0,1.4,0.06,3.8,walnut,0.05)
    for s=-1,1,2 do k:box(0,0.36,s*1.2,0.7,0.7,0.1,walnut) end
    for i=-1,1 do for s=-1,1,2 do pen:put("restaurant_stuhl",s*1.05,0.6+i*1.15,-s*90) end end
    pen:put("motel_krug",0,0.9,0,0.77)
    for i=0,2 do pen:put("kneipe_wasserglas",0.2-i*0.2,0.5,0,0.77) end
    pen:put("klint_files",0.2,1.5,80,0.77)
    Sound.panels(pen,"x1",-4.6,4.6,0.9,3,{sand,ochre,moss},walnut)
    pen:lean("lotsen_lowboard","x2",0.6,0,0.02)
    pen:lean("speicher_monitor","x2",0.6,1.3,0.02,1.9)
    pen:put("krankenhaus_gruenpflanze",-2.2,4.5)
    for i=-1,1 do Rooms.pendant(pen,0,0.6+i*1.3,2.2,0.26,copper,i==0 and 7 or 5) end
end

-- The writers sit at the corner window with the upright, the turntable and the evening sun.
function Rehearse.writers(pen)
    Keys.upright(pen,-3.6,1.6,90,M.planks+0x6a3a28)
    Keys.stack(pen,-0.6,-4.5,0,2,3)
    pen:put("krankenhaus_hocker",-0.6,-3.7,180)
    pen:put("klint_teppich_crown",1.2,1.9,0,0.002,1.35)
    pen:put("klint_wohn_leinensofa",1.2,3.9,180)
    pen:put("klint_wohn_leinensofa",3.3,1.9,-90)
    pen:put("klint_wohn_sessel",-0.7,1.9,90)
    pen:put("klint_wohn_couchtisch",1.2,2)
    pen:put("ton_gitarre",-0.6,3.9,160)
    pen:put("ton_gitarre",3.6,-0.4,-90)
    pen:put("ton_mikro",-2.3,-0.6,60)
    Rooms.shelf(pen,"x2",-3,3.6,2.3,walnut,{0x8c3e32,0x23282a,0xd9a63f,0x35586a,0xe6dcc6,0x7b3429})
    pen:at(3.6,0,-4.9):box(0,0.3,0,0.6,0.6,0.5,walnut)
    pen:block(3.6,-4.9,0.6,0.5,0.6)
    pen:put("moewenhof_plattenspieler",3.6,-4.9,-90,0.6)
    Sound.skyline(pen,"x1",-2.6,1,2.6,2,oak)
    pen:put("moewenhof_stehlampe",3.5,4.3)
    pen:put("zitrusbaum",-3.6,4.4)
    Rooms.pendant(pen,1.2,2,2.4,0.45,copper,7)
    Rooms.pendant(pen,-1.6,-2.4,2.6,0.34,copper,7)
end

-- Every master since the first season, on its edge and out of the light.
function Rehearse.archive(pen)
    local tones = {0xc9b48c,0xe6dcc6,0x8c3e32,0xa98a5c,0x6f4a2f,0xd9cdb0}
    Rooms.shelf(pen,"z1",-0.4,7.6,3,walnut,tones)
    Rooms.shelf(pen,"x1",0.4,3,3,walnut,tones)
    Desks.tape(pen,-0.8,1.9,180)
    pen:put("polizei_drehstuhl",-0.8,0.9,0)
    Rooms.tube(pen,-1.8,0.4,3.3,2.6,false,0x01ffe9c4,6)
    Rooms.tube(pen,2.2,0.4,3.3,2.6,false,0x01ffe9c4,6)
end

return Rehearse
