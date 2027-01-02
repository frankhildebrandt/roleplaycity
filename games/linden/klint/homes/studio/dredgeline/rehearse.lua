local M = require("games.linden.scenery.materials")
local Desks = require("games.linden.klint.homes.studio.things.desks")
local Keys = require("games.linden.klint.homes.studio.things.keys")
local Rooms = require("games.linden.klint.homes.studio.things.rooms")
local Sound = require("games.linden.klint.homes.studio.things.sound")
local Urban = require("games.linden.klint.homes.studio.things.urban")
-- The upper storey of the studio: a rehearsal stage, the workshop, record and tape stores, offices and the room of the
-- DJs.
local Rehearse = {}
local coral,foam,sand,ink = 0xe06a4e,0x7cc2b4,0xe9d9b6,0x22313a
local cloth = {M.wool+0x55636a,M.wool+0xc75f48,M.wool+0x5f9c92,M.wool+0x2f3b42}
local black,steel,ply = 0x1f2427,0x8f9695,0xa98e6c

-- The band plays as it will on tour: amplifiers in a row, monitors on the floor, lamps on two bars.
function Rehearse.stage(pen)
    Urban.mural(pen,"z1",0,0,2*pen.hw-0.3,3.3,{ink,0x2f5d68,coral,sand},8)
    pen:put("lichtflut_teppich",0,-3.2,0,0.002,1.5)
    pen:put("ton_drums",0,-3.6,0)
    pen:put("krankenhaus_hocker",0,-4.6,0)
    for s=-1,1,2 do
        for i=0,1 do
            pen:put("ton_amp",s*(2.6+i),-4.2,0)
            pen:put("ton_amp",s*(2.6+i),-4.2,0,0.64)
        end
        Urban.stack(pen,s*6.9,-4.2,-s*12,3)
        pen:put("ton_gitarre",s*2.1,-3.1,s*-20)
        pen:put("ton_mikro",s*1.9,-1.2,180)
    end
    pen:put("ton_mikro",0,-0.8,180)
    for i=-1,1 do
        local k = pen:at(i*1.9,0,-0.1,180)
        pen:block(i*1.9,-0.1,0.66,0.42,0.4)
        k:bevel(0,0.18,0,0.64,0.34,0.4,black,0.04)
        k:tube(0,0.22,0.2,0,0.22,0.212,0.13,0.12,14,0x3a4348)
    end
    Keys.stack(pen,4.4,-2.1,-60,3,2)
    for i=0,1 do
        local z = -1.4-i*2.6
        pen:at(0,3.3,z):box(0,0,0,11,0.07,0.07,steel)
        for j=-3,3 do
            local k = pen:at(j*1.6,3.1,z)
            k:tube(0,0,0,0,0.05,-0.24,0.09,0.11,12,black)
            k:tube(0,0,0.002,0,0,0.006,0.085,0.085,12,0x01000000+({coral,foam,0xffe6c4})[(j+i)%3+1])
            if j%2==0 then pen:light(j*1.6,2.8,z+0.3,6) end
        end
    end
    for i=0,2 do pen:put("lichtflut_sofa",-4.6+i*3.4,4.3,180) end
    Sound.panels(pen,"x1",-5,5,0.5,3.1,cloth,black)
    Sound.panels(pen,"x2",0.2,4.8,0.5,3.1,cloth,black)
    Sound.slats(pen,"z2",-8.2,6.2,1.3,3.2,ply)
    Rooms.tube(pen,-3.5,2.7,3.3,4,false,0x01f3f6ee,8)
    Rooms.tube(pen,3.5,2.7,3.3,4,false,0x01f3f6ee,8)
    Sound.cable(pen,coral,{-1.9,-1.2,-2.2,-2.6,-2.6,-3.8})
    Sound.cable(pen,black,{1.9,-1.2,2.4,-2.4,2.6,-3.8})
    Sound.coil(pen,-4.4,-1.6,black)
end

function Rehearse.workshop(pen)
    for i=0,1 do
        local z = -3.6+i*2.6
        pen:put("ganghof_werkbank",2.2,z,-90)
        pen:put("krankenhaus_hocker",1.1,z,90)
        pen:light(1.6,2.1,z,4)
    end
    Rooms.shelf(pen,"z1",-0.9,3.4,2.5,black,{0x2b3337,coral,foam,0x59656b,0xa98e6c})
    Sound.hooks(pen,"x2",1.9,2.6,2)
    for i=0,2 do pen:put("speicher_case",2.1,2.4+i*1.1,90) end
    pen:put("speicher_case",2.1,2.4,90,0.79)
    Urban.stack(pen,-2.4,2.3,90,2)
    Urban.tray(pen,0,0,3.3,10.4,true)
    for i=-1,1 do Rooms.tube(pen,-0.4,i*3.2,3.1,2.6,false,0x01f3f6ee,6) end
end

function Rehearse.vinyl(pen)
    Rooms.shelf(pen,"z1",-2.3,4.6,3,black,{coral,foam,sand,ink,0x8f6fae,0xd9a441,0xe9e9e2})
    Rooms.shelf(pen,"x2",0,4,3,black,{sand,ink,coral,0xe9e9e2,foam,0xd9a441})
    Urban.decks(pen,-4.1,0.8,90)
    Urban.crates(pen,-1,1.95,180,5)
    Rooms.tube(pen,-2.4,0.2,3.3,3,false,0x01ffe6c4,6)
    Rooms.tube(pen,2.2,0.2,3.3,3,false,0x01ffe6c4,6)
end

function Rehearse.archive(pen)
    local tones = {0x2b3337,0x59656b,0xa9aaa5,coral,0xe9e9e2,foam}
    for i=0,1 do
        local z = -1.6+i*2.6
        for s=-1,1,2 do
            local k = pen:at(0,0,z+s*0.19,s==1 and 0 or 180)
            k:box(0,1.2,-0.17,9.2,2.4,0.02,steel)
            for r=0,5 do
                k:box(0,r*0.46+0.02,0,9.2,0.03,0.36,steel)
                if r<5 then for c=0,25 do
                    local pick = (c*7+r*11+i*5)%9
                    if pick~=3 then k:box(-4.45+c*0.356,r*0.46+0.2,0.01,0.3,0.28+pick%3*0.04,0.28,tones[pick%6+1]) end
                end end
            end
        end
        pen:block(0,z,9.2,0.76,2.4)
    end
    Rooms.shelf(pen,"z1",0,11.6,3,black,tones)
    Desks.tape(pen,5.6,3.4,-120)
    for i=-1,1 do Rooms.tube(pen,i*3.9,-0.3,3.3,7.4,true,0x01f3f6ee,7) end
end

function Rehearse.office(pen)
    for i=0,2 do
        local x = -4.4+i*3.3
        for s=-1,1,2 do
            pen:put("polizei_schreibtisch",x,-0.6+s*0.45,s==1 and 0 or 180)
            pen:put("klint_laptop",x,-0.6+s*0.4,s==1 and 0 or 180,0.77)
            pen:put("klint_files",x+0.6,-0.6+s*0.45,s*15,0.77)
            pen:put("polizei_drehstuhl",x,-0.6+s*1.25,s==1 and 180 or 0)
        end
        Rooms.tube(pen,x,-0.6,2.5,2.2,false,0x01f3f6ee,7)
    end
    Urban.mural(pen,"z1",-2,0.5,7,2.9,{ink,foam,coral,sand},9)
    pen:put("lichtflut_sofa",-4.6,4.4,180)
    pen:put("friseur_couchtisch",-4.6,2.75)
    pen:put("motel_teppich",-4.6,3.2,0,0.002,1.2)
    Rooms.shelf(pen,"x2",1.6,5.4,2.3,black,{0xe9e9e2,foam,coral,ink,sand})
    pen:put("polizei_kaffeeautomat",1.6,4.9,180,0.9)
    pen:block(1.6,4.9,1.6,0.6,0.9)
    pen:at(1.6,0,4.9):bevel(0,0.45,0,1.6,0.9,0.6,M.planks+ply,0.02)
    for i=0,2 do pen:put("pflanzkuebel",-1.4+i*3.1,4.8-i%2*0.2) end
    Rooms.pendant(pen,-4.6,3,2.4,0.34,M.lacquer+coral,7)
    Urban.tray(pen,0,1.6,3.5,13)
end

function Rehearse.meeting(pen)
    local k = pen:at(0,0,0.4)
    pen:block(0,0.4,1.4,4.4,0.76)
    k:bevel(0,0.735,0,1.5,0.06,4.6,M.planks+ply,0.04)
    for s=-1,1,2 do for t=-1,1,2 do k:rod(s*0.55,0,t*2,s*0.55,0.71,t*2,0.03,black,6) end end
    for i=-1,1 do for s=-1,1,2 do pen:put("polizei_drehstuhl",s*1.2,0.4+i*1.35,-s*90) end end
    pen:put("motel_krug",0,0.8,0,0.77)
    for i=0,2 do pen:put("klint_files",0.1-i%2*0.3,-0.9+i*1.3,80+i*9,0.77) end
    pen:lean("speicher_monitor","x2",0.4,1.3,0.02,2)
    Sound.panels(pen,"x1",-4.8,4.8,0.9,3,cloth,black)
    for i=-1,1 do Rooms.pendant(pen,0,0.4+i*1.5,2.2,0.24,M.lacquer+(i==0 and coral or 0x2b3337),i==0 and 7 or 5) end
    pen:put("pflanzkuebel",2.9,4.7)
end

-- Two pairs of decks face each other for a battle, crates stand around them.
function Rehearse.decks(pen)
    for s=-1,1,2 do Urban.decks(pen,-0.6,0.4+s*0.55,s==1 and 0 or 180) end
    pen:put("motel_teppich",-0.6,0.4,90,0.002,1.8)
    for s=-1,1,2 do Urban.stack(pen,-0.6+s*2.9,0.4,-s*90,2) end
    Urban.crates(pen,-6.5,1.6,90,6)
    Urban.crates(pen,-6.5,4,90,4)
    pen:put("lichtflut_sofa",5.9,2.4,-90)
    pen:put("lichtflut_sofa",5.9,-2.2,-90)
    pen:put("friseur_couchtisch",4.25,-2.2)
    pen:put("friseur_couchtisch",4.25,2.4)
    Rooms.shelf(pen,"z1",1.6,8,2.8,black,{coral,foam,sand,ink,0x8f6fae,0xd9a441,0xe9e9e2})
    Urban.mural(pen,"x1",-0.5,0.4,8.6,2.9,{ink,coral,foam,sand},10)
    Urban.strip(pen,"z1",-7,7,3.4,coral)
    Urban.strip(pen,"x2",-5,5,3.4,foam)
    pen:put("pflanzkuebel",6.5,4.9)
    Rooms.pendant(pen,-0.6,0.4,2.4,0.4,M.lacquer+coral,8)
    for i=-1,1,2 do Rooms.tube(pen,i*4.4,-2.6,3.2,3,false,0x01f3f6ee,8) end
end

return Rehearse
