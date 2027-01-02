local M = require("games.linden.scenery.materials")
local Desks = require("games.linden.klint.homes.studio.things.desks")
local Keys = require("games.linden.klint.homes.studio.things.keys")
local Rooms = require("games.linden.klint.homes.studio.things.rooms")
local Sound = require("games.linden.klint.homes.studio.things.sound")
local Urban = require("games.linden.klint.homes.studio.things.urban")
-- The storey of the live room: recording hall, control room, booths, lounge with bar and the podcast.
local Record = {}
local coral,foam,sand,ink = 0xe06a4e,0x7cc2b4,0xe9d9b6,0x22313a
local cloth = {M.wool+0x55636a,M.wool+0xc75f48,M.wool+0x5f9c92,M.wool+0x2f3b42}
local black,steel,ply = 0x1f2427,0x8f9695,0xa98e6c
local shade = M.lacquer+0x2b3337

-- Steel girders with lamps. Hooks and trays hang between them.
local function girders(pen)
    for i=-2,2 do
        local k = pen:at(i*3.6,6.7,0)
        for y=0,1 do k:box(0,y*0.5,0,0.26,0.06,2*pen.hd-0.3,M.iron+0x434d52) end
        for j=0,15 do
            local z = -pen.hd+0.5+j*(2*pen.hd-1)/15
            k:rod(0,0.03,z,0,0.47,z+(j%2==0 and 0.34 or -0.34),0.025,M.iron+0x434d52,4)
        end
    end
    Urban.tray(pen,0,-4.4,6.4,2*pen.hw-0.8)
end

function Record.live(pen)
    girders(pen)
    Urban.mural(pen,"z1",-1.5,0,13.6,6.4,{ink,foam,sand,coral,0x2f5d68},5)
    Sound.slats(pen,"z1",5.5,8.3,0.3,4,ply)
    Sound.panels(pen,"z2",-8,4,4.3,6.2,cloth,black)
    Sound.slats(pen,"z2",-8,-3.5,0.3,3.6,ply)
    Sound.skyline(pen,"z2",-0.8,0.5,4.4,3,ply)
    Sound.panels(pen,"z2",2.2,6.2,0.4,3.6,cloth,black)
    Sound.pane(pen,"x1",-1.45,0.9,4.4,1.7,black)
    Sound.pane(pen,"x1",-1.45,5.1,2.6,1.4,black)
    Sound.pane(pen,"x2",2.85,1,1.7,1.4,black)
    Sound.pane(pen,"x2",-3.45,1,2,1.4,black)
    Sound.panels(pen,"x2",-5.2,5.2,4.3,6.2,cloth,black)
    Sound.signal(pen,"x1",3.75)
    Sound.signal(pen,"z2",6.5)
    Sound.sockets(pen,"z2",1.7,0.3)
    Urban.strip(pen,"x1",-5,5,4.1,foam)
    Urban.strip(pen,"z2",-8,8,4.1,coral)

    pen:put("lichtflut_teppich",4.6,-2.2,0,0.002,1.3)
    pen:put("ton_drums",4.6,-2.9,0)
    pen:put("krankenhaus_hocker",4.6,-3.9,0)
    for _,p in ipairs({{3.1,-1.7,40},{6.1,-1.7,-40},{4.6,-1.1,0}}) do Sound.boom(pen,p[1],p[2],p[3]+180,1,1.5) end
    Sound.gobo(pen,2.2,-3.4,80,1.8,1.5,cloth[2])
    Sound.gobo(pen,7.1,-3.6,-80,1.8,1.5,cloth[3])
    Keys.grand(pen,-5,-2.2,25,M.lacquer+coral)
    Sound.boom(pen,-3.2,-3.3,-70,1.3,1.6)
    pen:put("speicher_teppich",-0.6,1.1,0,0.002,1.2)
    pen:put("ton_amp",-1.9,-0.2,20)
    pen:put("ton_amp",-1.9,-0.2,20,0.64)
    pen:put("ton_amp",0.4,-0.4,-15)
    pen:put("ton_gitarre",-0.9,-0.4,0)
    pen:put("ton_gitarre",1.3,0.1,-20)
    for _,p in ipairs({{-1.6,1.5},{0.2,1.9}}) do pen:put("ton_mikro",p[1],p[2],180) end
    Keys.stack(pen,3.6,2.4,180,2,4)
    pen:put("krankenhaus_hocker",3.6,1.6,0)
    for i=0,2 do pen:put("bugholzstuhl",-6.6+i*1.2,2.3-i%2*0.3,180) Sound.stand(pen,-6.6+i*1.2,1.4-i%2*0.3,0,true) end
    Urban.stack(pen,-7.7,-4.6,45,2)
    Urban.stack(pen,7.7,4.3,-135,1)
    Sound.cable(pen,black,{1.7,5.2,1.2,3.4,0.2,1.9})
    Sound.cable(pen,coral,{1.7,5.2,2.9,3.2,4.4,0.4,4.6,-1.1})
    Sound.cable(pen,0x35586a,{1.7,5.2,-0.4,3.6,-1.6,1.5})
    Sound.coil(pen,1.9,3.6,coral)
    Sound.coil(pen,-2.9,2.9,black)
    for i=-1,1 do Sound.cloud(pen,i*5.2,-0.6,3.8,5,5.6,cloth[i+2],2,i*0.2) end
    for i=-2,1 do for s=-1,1,2 do Rooms.tube(pen,1.8+i*3.6,s*2.9,5.2,2.6,true,0x01f3f6ee,s==1 and 9 or 8) end end
end

-- The long desk looks through the wide pane into the hall. A bench behind it is for everybody else.
function Record.control(pen)
    local z = -0.6
    Sound.pane(pen,"x2",z,0.9,4.4,1.7,black)
    Desks.console(pen,1.6,z,-90,4.2,0x2b3337,true)
    pen:put("polizei_drehstuhl",0.4,z-0.7,90)
    pen:put("polizei_drehstuhl",0.4,z+0.8,100)
    for s=-1,1,2 do
        Desks.monitor(pen,2.8,z+s*1.6,-90+s*-24,1.27)
        Desks.monitor(pen,3.5,z+s*2.75,-90+s*-28)
    end
    pen:at(2.8,0,z):box(0,1.24,0,0.3,0.04,3.8,black)
    for i=0,2 do Desks.rack(pen,-1.6+i*0.66,-4.1,0,12,i*3+1) end
    Keys.modular(pen,-4,-2.6,90,2.2,4)
    Keys.stack(pen,-3.9,0.1,90,3,1)
    pen:put("krankenhaus_hocker",-3.1,0.1,-90)
    pen:put("motel_teppich",-1.6,2.9,0,0.002,1.2)
    pen:put("lichtflut_sofa",-3.7,2.9,90)
    pen:put("friseur_couchtisch",-2,2.9)
    Urban.pads(pen,1.55,z+1.3,-90,0.96,2)
    Urban.mural(pen,"z1",2.6,0.9,3.6,2.4,{ink,coral,sand},3)
    Sound.skyline(pen,"x1",2.6,1.4,3.2,1.8,ply)
    Sound.slats(pen,"z2",-4.3,-1,0.3,3.2,ply)
    Sound.panels(pen,"z2",1.1,3.9,0.9,3.2,cloth,black)
    Urban.strip(pen,"x1",-4.4,4.4,3.5,coral)
    Urban.strip(pen,"x2",-3.4,2.2,3.1,foam)
    Sound.signal(pen,"z2",0.9)
    Sound.cloud(pen,1,z,3.4,4.8,3.3,cloth[4],3,-0.14)
    Sound.cloud(pen,-2.4,1.6,2.6,4,3.35,cloth[1],2,0.1)
end

function Record.lock(pen)
    Urban.strip(pen,"x1",-2,2,2.6,coral,4)
    Sound.panels(pen,"x2",-2.1,2.1,0.3,2.9,cloth,black)
end

function Record.machines(pen)
    for i=0,4 do Desks.rack(pen,-0.6+i*0.66,1.75,180,18,i*2+1) end
    Urban.tray(pen,0,0.9,3.1,6.4)
    Rooms.tube(pen,0,-0.4,3.3,3,false,0x01dfeef2,6)
    pen:put("speicher_case",-3,0.4,90)
end

-- Guitars, keys and drums on both sides of a narrow room.
function Record.instruments(pen)
    Rooms.shelf(pen,"x2",-1.9,5,2.6,black,{0x2b3337,0xc75f48,0x5f9c92,0xa98e6c,0x59656b})
    for i=0,4 do pen:put("ton_gitarre",-1.45,-3.7+i*0.72,90) end
    pen:put("ton_keys",-1.3,0.9,90)
    for i=0,1 do pen:put("ton_amp",-1.5,2.4+i*0.85,90) pen:put("ton_amp",-1.5,2.4+i*0.85,90,0.64) end
    Sound.hooks(pen,"z1",0.3,2.4,1)
    for s=-1,1,2 do Rooms.tube(pen,-0.2,s*2.2,3.3,2.6,true,0x01f3f6ee,6) end
end

function Record.booth(pen)
    Sound.pane(pen,"x1",-0.05,1,1.7,1.4,black)
    Sound.panels(pen,"z1",-2.8,2.8,0.3,3.2,cloth,black)
    Sound.panels(pen,"x2",-2.4,2.4,0.3,3.2,cloth,black)
    pen:put("lichtflut_teppich",-0.2,-0.2,0,0.002,0.7)
    pen:put("ton_mikro",-0.6,-0.1,90)
    Sound.stand(pen,-1.3,-0.2,90,true)
    pen:put("saltlight_barhocker",0.6,-0.1,-90)
    pen:put("motel_beistelltisch",2.2,-1.7)
    Sound.trap(pen,1,1,0.7,cloth[2])
    Urban.strip(pen,"x2",-2.3,2.3,3.5,coral)
    Sound.cloud(pen,0,-0.1,2.6,2.4,3.2,cloth[1],2,0.12)
end

-- Bare brick and concrete ring like a stairwell. A second drum kit loves it.
function Record.stone(pen)
    Sound.pane(pen,"x1",-0.9,1,2,1.4,black)
    pen:put("motel_teppich",0.7,-0.3,90,0.002,1.1)
    pen:put("ton_drums",0.9,-0.2,-90)
    pen:put("krankenhaus_hocker",1.9,-0.2,-90)
    for _,p in ipairs({{-0.4,-1.7,40},{-0.5,0.9,120},{-0.9,-0.4,90}}) do Sound.boom(pen,p[1],p[2],p[3],0.9,1.6) end
    Sound.gobo(pen,0.7,2.2,180,1.8,1.5,cloth[3])
    Urban.strip(pen,"z1",-2.7,2.7,3.4,foam)
    Rooms.tube(pen,0,-0.9,3.3,2.8,false,0x01ffe6c4,6)
    Rooms.tube(pen,0,1.3,3.3,2.8,false,0x01ffe6c4,6)
end

-- Everybody waits here, sleeps here or plays. Deep sofas, the painted wall and a table full of records.
function Record.lounge(pen)
    Urban.mural(pen,"x1",-3.9,0.6,3,2.9,{ink,foam,coral,sand},4)
    pen:put("lichtflut_teppich",-1.2,2,0,0.002,1.7)
    pen:put("lichtflut_sofa",-1.2,4,180)
    pen:put("lichtflut_sofa",-3.9,2,90)
    pen:put("friseur_couchtisch",-1.2,2.1)
    for s=-1,1,2 do pen:put("motel_sessel",-1.2+s*0.8,0.1,s*-8) end
    Urban.decks(pen,3.2,4.4,0)
    Urban.stack(pen,1.6,4.7,180,1)
    Urban.crates(pen,4.6,2.4,-90,4)
    pen:put("kneipe_fasstisch",2.9,-0.4)
    for s=-1,1,2 do pen:put("saltlight_barhocker",2.9+s*0.85,-0.4,-90*s) end
    pen:put("ganghof_fahrrad",-4.6,-1.3,90)
    pen:put("pflanzkuebel",-4.7,4.7)
    pen:put("pflanzkuebel",0.9,2.8)
    for i=-1,1 do Rooms.pendant(pen,-1.2+i*2.6,1.9,2.5,0.3,M.lacquer+(i==0 and coral or 0x2b3337),7) end
    Rooms.tube(pen,-0.6,-3.2,3.4,6,false,0x01f3f6ee,8)
end

function Record.bar(pen)
    pen:lean("eigenheim_landkueche","x2",2.6,0,0.02)
    pen:block(0.5,2.6,0.8,3.4,1.05)
    local k = pen:at(0.5,0,2.6)
    k:bevel(0,1.03,0,0.9,0.06,3.6,M.planks+ply,0.02)
    k:bevel(0.05,0.5,0,0.6,1,3.3,M.concrete+0x8f9290,0.02)
    k:box(-0.26,0.5,0,0.02,0.86,3.1,M.lacquer+coral)
    for i=-1,1 do pen:put("saltlight_barhocker",-0.55,2.6+i*1.05,90) end
    pen:put("polizei_kaffeeautomat",0.5,3.9,-90,1.06)
    pen:put("eigenheim_obstschale",0.5,1.7,0,1.06)
    for i=-1,1 do Rooms.pendant(pen,0.5,2.6+i*1.15,2.35,0.17,shade,5) end
    pen:put("restaurant_rundtisch",-1.2,-2.2)
    for i=0,3 do
        local a = i*math.pi/2+math.pi/4
        pen:put("restaurant_stuhl",-1.2+1.05*math.sin(a),-2.2+1.05*math.cos(a),math.deg(a)+180)
    end
    Rooms.pendant(pen,-1.2,-2.2,2.3,0.36,M.lacquer+foam,7)
    Urban.tray(pen,2.2,-1,3.5,7,true)
end

-- The technician of the podcast sits at the pane.
function Record.cast(pen)
    Sound.pane(pen,"z2",-0.576,0.9,3,1.4,black)
    Desks.console(pen,-0.6,1.05,180,1.8,0x2b3337,false)
    pen:put("polizei_drehstuhl",-0.6,-0.1,0)
    for s=-1,1,2 do Desks.monitor(pen,-0.6+s*1.45,1.6,180-s*-25) end
    Desks.rack(pen,2.9,-1.1,-90,9,2)
    pen:put("motel_sessel",1.4,-1.5,-20)
    Sound.panels(pen,"x1",-1.9,1.9,0.9,3,cloth,black)
    Sound.panels(pen,"x2",-0.5,1.9,1.5,3,cloth,black)
    Urban.strip(pen,"x1",-2,2,3.3,foam)
    Sound.cloud(pen,-0.4,0,3.4,2.4,3.2,cloth[1],2,0.1)
end

function Record.talk(pen)
    local k = pen:at(-0.4,0,0.3)
    pen:block(-0.4,0.3,2.2,1.1,0.75)
    k:bevel(0,0.74,0,2.4,0.05,1.2,M.planks+ply,0.03)
    for s=-1,1,2 do k:rod(s*0.9,0,0.4,s*0.9,0.72,0.4,0.025,black,6) k:rod(s*0.9,0,-0.4,s*0.9,0.72,-0.4,0.025,black,6) end
    for i=0,3 do
        local side,u = i<2 and -1 or 1,(i%2-0.5)*1.2
        pen:put("restaurant_stuhl",-0.4+u,0.3+side*1.05,side==1 and 180 or 0)
        k:rod(u*0.5,0.77,0,u*0.8,1.1,side*0.2,0.01,black,5)
        k:tube(u*0.8,1.08,side*0.2,u*0.86,1.04,side*0.32,0.032,0.036,10,coral)
    end
    pen:put("motel_teppich",-0.4,0.3,0,0.002,1.1)
    Sound.pane(pen,"z1",-0.576,0.9,3,1.4,black)
    Sound.panels(pen,"x1",-2.8,2.4,0.4,3.1,cloth,black)
    Urban.mural(pen,"x2",-0.2,0.3,5,3,{ink,coral,sand,foam},6)
    Sound.cloud(pen,-0.4,0.3,3.4,2.6,3.2,cloth[1],2,0.1)
    pen:put("pflanzkuebel",2.8,2.4)
end

-- Two chairs before two large horns: here the crew hears what the street will hear.
function Record.listening(pen)
    Rooms.shelf(pen,"z1",1.4,7.2,2.9,black,{coral,foam,sand,ink,0x8f6fae,0xd9a441,0xe9e9e2})
    for s=-1,1,2 do
        Urban.stack(pen,4.5,1+s*2.1,-90-s*-14,2)
    end
    Urban.decks(pen,4.3,1,-90)
    pen:put("lichtflut_teppich",1,1,90,0.002,1.6)
    for s=-1,1,2 do pen:put("motel_sessel",0.1,1+s*0.75,90) end
    pen:put("motel_beistelltisch",0.1,1)
    pen:put("lichtflut_sofa",-2.6,1,90)
    Urban.crates(pen,-4.5,3.6,90,4)
    Urban.crates(pen,-4.5,1,90,4)
    pen:put("pflanzkuebel",-4.6,4.9)
    pen:put("moewenhof_stehlampe",-2.9,2.9)
    Sound.panels(pen,"x1",-3,4.4,1.3,3.2,cloth,black)
    Rooms.pendant(pen,0.1,1,2.6,0.34,M.lacquer+coral,8)
    Rooms.tube(pen,1,-3.1,3.3,5,false,0x01ffe6c4,8)
end

-- The corridor is the gallery of the house: posters, a yellow line of light and trays full of cable.
function Record.way(pen)
    local tones = {{ink,coral},{foam,ink},{sand,coral},{coral,sand},{ink,foam}}
    for i=0,4 do
        local t = tones[(i+pen.level.number)%5+1]
        local k = pen:wall("z1",-16.6+i*1.15,1.1,0.4,0.01)
        k:box(0,0.55,0.01,0.8,1.15,0.02,black)
        k:box(0,0.55,0.022,0.74,1.09,0.004,M.plaster+t[1])
        for j=0,3 do k:tube(-0.2+(i*3+j*2)%5*0.1,0.3+j*0.17,0.025+j*0.001,-0.2+(i*3+j*2)%5*0.1,0.3+j*0.17,0.0255+j*0.001,0.17-j*0.03,0.17-j*0.03,16,j%2==0 and t[2] or t[1]) end
    end
    Urban.tray(pen,0,-0.8,3.3,2*pen.hw-0.6)
    for i=-3,3 do Rooms.tube(pen,i*4.9,0.3,3.1,2.6,false,0x01f3f6ee,6) end
    pen:put("lotsen_inselrad",17,0,90)
end

function Record.wash(pen) Rooms.washroom(pen,M.lacquer+0x3f8277) end

return Record
