local M = require("games.linden.scenery.materials")
local Desks = require("games.linden.klint.homes.studio.things.desks")
local Keys = require("games.linden.klint.homes.studio.things.keys")
local Rooms = require("games.linden.klint.homes.studio.things.rooms")
local Sound = require("games.linden.klint.homes.studio.things.sound")
-- The storey of the smaller rooms: second studio, editing, mastering, podcast and the workshop.
local Produce = {}
local walnut,oak,copper = 0x5d3c26,0xa57443,M.lacquer+0xa8613c
local ochre,ox,moss,sand,night = M.wool+0xb98443,M.wool+0x7b3429,M.wool+0x59634a,M.wool+0xc9b48c,M.wool+0x35504a
local black = 0x23282a

-- A room for writing and overdubs. The desk faces the pane of the vocal booth.
function Produce.second(pen)
    Sound.pane(pen,"z2",-2.15,0.9,1.9,1.4,walnut)
    Desks.console(pen,-1.4,1.9,180,2.6,walnut,true)
    pen:put("polizei_drehstuhl",-1.4,0.75,0)
    for s=-1,1,2 do Desks.monitor(pen,-1.4+s*1.65,2.6,180-s*-28) end
    Desks.rack(pen,-3.3,0.6,90,9,2)
    Keys.stack(pen,-3.1,-1.5,90,3,0)
    pen:put("krankenhaus_hocker",-2.35,-1.5,-90)
    Keys.modular(pen,0.3,-3.2,0,1.9,4)
    pen:put("klint_teppich_hafen",-0.3,-1,0,0.002)
    pen:put("ton_gitarre",3.2,-1.6,-90)
    pen:put("ton_amp",3.2,-0.7,-90)
    Sound.panels(pen,"x1",-3.2,3.2,1.5,3.2,{ochre,sand,ox},walnut)
    Sound.skyline(pen,"x2",-0.9,1.3,3.2,1.8,oak)
    Sound.cloud(pen,-1.3,0.8,3.6,3.2,3.3,sand,3,0.14)
    Sound.cloud(pen,1.8,-1.6,2.2,2.6,3.3,ochre,1,0.1)
end

-- Two armchairs at the window belong to the same room.
function Produce.corner(pen)
    pen:put("klint_teppich_rund",0,0.1,0,0.002,0.9)
    pen:put("klint_wohn_sessel",-0.9,0.3,70)
    pen:put("klint_wohn_sessel",0.9,0.3,-70)
    pen:put("klint_wohn_beistelltisch",0,0.6)
    pen:put("pflanzkuebel",1.2,1.15)
    Rooms.pendant(pen,0,0.2,2.5,0.3,copper,5)
end

function Produce.vocals(pen)
    Sound.pane(pen,"z1",-0.45,0.9,1.9,1.4,walnut)
    Sound.panels(pen,"x1",-1.5,1.5,0.3,3.2,{ox,ochre},walnut)
    Sound.slats(pen,"z2",-1.8,1.8,0.3,3.2,oak)
    pen:put("ton_mikro",-0.5,0.2,0)
    Sound.stand(pen,-0.5,-0.5,180,true)
    pen:put("kneipe_barhocker",0.9,0.5,180)
    pen:put("klint_teppich_hotel",-0.3,0.1,0,0.002)
    Sound.cloud(pen,0,0,2.2,1.8,3.2,sand,1,0.1)
end

function Produce.edit(pen)
    Desks.station(pen,0,2.1,180,2.4,oak,1)
    Desks.rack(pen,-2.2,1.7,110,8,0)
    Sound.panels(pen,"z2",-2.5,2.5,1.5,3.2,{moss,ochre,moss,ochre},walnut)
    Sound.diffuser(pen,"x1",-0.4,0.9,2.4,1.9,oak)
    Sound.panels(pen,"x2",-2.6,1.8,0.9,2.9,{sand,moss},walnut)
    for s=-1,1,2 do Sound.trap(pen,s,1,0.6,ox) end
    pen:put("klint_teppich_hotel",0,0.2,90,0.002,1.2)
    pen:put("klint_wohn_sessel",1.9,-1.9,-60)
    pen:put("moewenhof_stehlampe",2.3,-0.7)
    Sound.cloud(pen,0,0.7,3.2,2.8,3.2,sand,2,0.12)
end

-- Mastering needs one chair in the right place, big loudspeakers and nothing in between.
function Produce.master(pen)
    Desks.station(pen,0,1.1,180,2,walnut,2)
    for s=-1,1,2 do
        local k = pen:at(s*1.9,0,2.6,180-s*-24)
        pen:block(s*1.9,2.6,0.5,0.6,1.5,180-s*-24)
        k:bevel(0,0.75,0,0.46,1.5,0.56,walnut,0.05)
        for i,r in ipairs({0.17,0.17,0.06}) do
            k:tube(0,0.36+(i-1)*0.42,0.27,0,0.36+(i-1)*0.42,0.295,r,r*0.9,14,i==3 and 0xd8b45a or 0xcfc6b0)
            k:tube(0,0.36+(i-1)*0.42,0.294,0,0.36+(i-1)*0.42,0.303,r*0.35,r*0.2,10,black)
        end
    end
    Desks.tape(pen,2.2,-0.6,-90)
    Desks.rack(pen,-2.3,0.1,90,7,5)
    Sound.slats(pen,"z2",-2.5,2.5,0.2,3.6,oak)
    Sound.skyline(pen,"z1",0.9,1,2.8,2.2,oak)
    Sound.panels(pen,"x1",-2.9,2.9,0.9,3,{night,ochre},walnut)
    Sound.panels(pen,"x2",-2.9,2.9,1.5,3,{night,ochre},walnut)
    pen:put("klint_teppich_flint",0,-0.6,90,0.002)
    pen:put("klint_wohn_leinensofa",0.9,-2.75,0)
    for s=-1,1 do Sound.cloud(pen,s*1.7,0.4,1.5,3.4,3.35,s==0 and sand or night,1,0.1) end
end

function Produce.cast(pen)
    Sound.pane(pen,"z2",-0.67,0.9,2.9,1.4,walnut)
    Desks.console(pen,-0.67,1.15,180,1.7,walnut,false)
    pen:put("polizei_drehstuhl",-0.67,0,0)
    Desks.monitor(pen,-2.1,1.75,150)
    Desks.monitor(pen,0.75,1.75,-150)
    Desks.rack(pen,2.4,-0.3,-90,8,1)
    pen:put("klint_wohn_sessel",1.6,-1.6,-20)
    Sound.panels(pen,"x1",-1.9,1.9,0.9,3,{sand,moss},walnut)
    Sound.panels(pen,"x2",-1.9,0.9,1.5,3,{moss,sand},walnut)
    Sound.cloud(pen,-0.4,0,3,2.2,3.25,sand,2,0.1)
end

-- Four microphones around one table, as long as the talk lasts.
function Produce.speakers(pen)
    local k = pen:at(-0.5,0,0.1)
    pen:block(-0.5,0.1,1.5,1.5,0.75)
    k:tube(0,0.72,0,0,0.765,0,0.82,0.82,24,walnut)
    k:tube(0,0.02,0,0,0.72,0,0.34,0.12,12,black)
    k:tube(0,0.766,0,0,0.768,0,0.6,0.6,24,moss)
    for i=0,3 do
        local a = i*math.pi/2+math.pi/4
        local u,v = math.sin(a),math.cos(a)
        k:rod(u*0.3,0.77,v*0.3,u*0.42,1.12,v*0.42,0.01,black,5)
        k:rod(u*0.42,1.12,v*0.42,u*0.62,1.06,v*0.62,0.01,black,5)
        k:tube(u*0.6,1.06,v*0.6,u*0.74,1.05,v*0.74,0.03,0.035,10,0x3a4144)
        pen:put("bugholzstuhl",-0.5+u*1.15,0.1+v*1.15,math.deg(a)+180)
    end
    pen:put("klint_teppich_rund",-0.5,0.1,0,0.002,1.2)
    Sound.pane(pen,"z1",-0.67,0.9,2.9,1.4,walnut)
    Sound.panels(pen,"x1",-2.6,2.6,0.9,3.1,{ox,ochre,sand},walnut)
    Rooms.pendant(pen,-0.5,0.1,2.35,0.45,copper,7)
    pen:put("moewenhof_stehlampe",2.2,2.3)
    pen:put("krankenhaus_gruenpflanze",-2.1,2.3)
end

-- Somebody always repairs a microphone here. Spare parts stand in even rows.
function Produce.workshop(pen)
    for i=0,1 do
        local x = -3+i*2.4
        pen:block(x,-2.05,2,0.7,0.95)
        local k = pen:at(x,0,-2.05)
        k:box(0,0.88,0,2.1,0.06,0.72,oak)
        for s=-1,1,2 do k:box(s*0.95,0.43,0,0.07,0.86,0.66,walnut) end
        k:box(0,0.3,0,1.9,0.04,0.6,walnut)
        for j=0,4 do k:box(-0.8+j*0.4,0.42,0,0.3,0.2,0.4,({0x8c3e32,0x35586a,0xd9a63f})[(i+j)%3+1]) end
        k:box(-0.5,1.0,-0.1,0.42,0.18,0.3,0x59634a)
        for j=0,3 do k:tube(-0.62+j*0.09,1,0.06,-0.62+j*0.09,1,0.075,0.022,0.02,8,0xd6d0c0) end
        k:rod(0.7,0.9,-0.25,0.62,1.4,-0.05,0.012,black,5)
        k:tube(0.6,1.34,0,0.56,1.42,-0.02,0.1,0.03,10,copper)
        pen:put("krankenhaus_hocker",x,-1.2,180)
        pen:light(x+0.4,1.5,-1.5,3.5)
    end
    Sound.hooks(pen,"z1",-1.8,4.4,0)
    Rooms.shelf(pen,"x2",0.3,2.4,2.3,walnut,{0x23282a,0x8c3e32,0xd9a63f,0x59634a,0x35586a})
    pen:put("ton_mikro",0.9,1.7,0)
    pen:put("ton_mikro",1.7,1.9,40)
    Desks.tape(pen,-3.9,1.6,120)
    Rooms.tube(pen,-1.6,-0.6,3.2,2.8,false,0x01fff2dc,6)
    Rooms.tube(pen,2.4,0.3,3.2,2,false,0x01fff2dc,6)
end

return Produce
