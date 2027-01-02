local M = require("games.linden.scenery.materials")
local Desks = require("games.linden.klint.homes.studio.things.desks")
local Keys = require("games.linden.klint.homes.studio.things.keys")
local Rooms = require("games.linden.klint.homes.studio.things.rooms")
local Sound = require("games.linden.klint.homes.studio.things.sound")
local Urban = require("games.linden.klint.homes.studio.things.urban")
-- The storey of beats and pictures: three cells for producers, the second studio, mastering, the synth lab and the
-- stage for videos.
local Produce = {}
local coral,foam,sand,ink = 0xe06a4e,0x7cc2b4,0xe9d9b6,0x22313a
local cloth = {M.wool+0x55636a,M.wool+0xc75f48,M.wool+0x5f9c92,M.wool+0x2f3b42}
local black,ply = 0x1f2427,0xa98e6c

-- Three producers, three colours and three ways to start a beat: pads, keys or vinyl.
function Produce.cell(pen,space)
    local n = space.seed
    local tone = ({coral,foam,0xd9a441})[n]
    Desks.station(pen,0.4,0.9,180,2.4,ply,n)
    Urban.pads(pen,-0.3,0.6,180,0.77,n)
    for s=-1,1,2 do Desks.monitor(pen,0.4+s*1.6,1.4,180-s*-25) end
    if n==1 then
        Keys.stack(pen,-2.8,0.6,90,3,0)
        pen:put("krankenhaus_hocker",-2,0.6,-90)
        Urban.crates(pen,2.9,-1.3,-90,3)
    elseif n==2 then
        Keys.modular(pen,2.95,-0.8,-90,2.4,4)
        Keys.stack(pen,-2.8,0.6,90,2,5)
        pen:put("krankenhaus_hocker",-2,0.6,-90)
    else
        Urban.decks(pen,-2.8,0.6,90)
        Urban.crates(pen,2.9,-0.6,-90,5)
        pen:put("ton_keys",2.7,2.6,-90)
    end
    pen:put("lichtflut_teppich",0.4,-1.6,0,0.002,1.2)
    pen:put("lichtflut_sofa",1.4,-4.3,0)
    pen:put("friseur_couchtisch",1.4,-2.65)
    pen:put("pflanzkuebel",-2.9,4.6)
    pen:put("motel_sessel",-0.7,4,160)
    pen:put("motel_sessel",1.5,4,-160)
    pen:put("motel_beistelltisch",0.4,4.2)
    Urban.mural(pen,n%2==0 and "x1" or "x2",3.2,0.5,3.6,2.8,{ink,tone,sand},n)
    Sound.panels(pen,n%2==0 and "x2" or "x1",-3.2,0.4,1.5,3.1,{cloth[n+1],cloth[1]},black)
    Sound.skyline(pen,"z1",1.4,1.3,3,1.7,ply)
    Urban.strip(pen,"x1",-4.8,4.8,3.45,tone)
    Urban.strip(pen,"x2",-4.8,4.8,3.45,tone)
    Sound.cloud(pen,0.4,0.2,3.4,3.2,3.2,cloth[n+1],3,0.14)
    Rooms.pendant(pen,1.4,-3.2,2.4,0.3,M.lacquer+tone,6)
end

-- A sweep of white that has neither corner nor end, lamps on stands and a camera on its tripod.
function Produce.video(pen)
    local k = pen:at(0,0,0)
    local depth,width = 3.6,8.6
    local z = pen.hd-0.2
    k:box(1.8,0.012,z-depth/2-0.5,width,0.012,depth+0.4,0xe9e9e4)
    k:box(1.8,1.95,z,width,2.7,0.03,0xe9e9e4)
    for i=0,7 do
        local a,b = i/8*math.pi/2,(i+1)/8*math.pi/2
        local z1,y1,z2,y2 = z-0.6+0.6*math.sin(a),0.62-0.6*math.cos(a),z-0.6+0.6*math.sin(b),0.62-0.6*math.cos(b)
        k:tri(1.8+width/2,y1,z1,1.8-width/2,y1,z1,1.8-width/2,y2,z2,0xe9e9e4)
        k:tri(1.8+width/2,y1,z1,1.8-width/2,y2,z2,1.8+width/2,y2,z2,0xe9e9e4)
    end
    pen:block(1.8,z-0.2,width,0.5,2)
    pen:put("ton_kamera",1.8,-0.4,180)
    pen:put("ton_kamera",4.2,0.2,-150)
    for s=-1,1,2 do pen:put("ton_softbox",1.8+s*3.9,0.8,s==1 and -140 or 140) end
    for i=0,4 do
        local p = pen:at(-2+i*1.9,3.15,1.9)
        p:bevel(0,0,0,0.42,0.3,0.3,black,0.03)
        p:box(0,0,-0.155,0.34,0.22,0.01,0x01fff4e2)
        if i%2==0 then pen:light(-2+i*1.9,2.9,1.6,8) end
    end
    for i=0,1 do pen:at(0,3.34,1.9-i*3.6):box(1.8,0,0,10.4,0.06,0.06,0x8f9695) end
    Desks.station(pen,-5.2,-1.2,90,2.2,ply,3)
    Rooms.shelf(pen,"z1",1,5,2.4,black,{0x2b3337,0x59656b,coral,foam})
    pen:put("lichtflut_sofa",5.9,-3.2,-90)
    pen:put("friseur_couchtisch",4.3,-3.2)
    pen:put("corvane_figur_herren",-6.1,2.6,120)
    pen:put("corvane_figur_robe",-6.1,3.7,110)
    for i=0,1 do pen:put("speicher_case",5.9,0.3-i*1.3,90) end
    Urban.strip(pen,"x1",-5,5,3.3,coral)
    Urban.strip(pen,"x2",-5,5,3.3,foam)
    Rooms.tube(pen,-3.6,-2.6,3.2,4,false,0x01f3f6ee,8)
    Rooms.tube(pen,3.4,-2.6,3.2,4,false,0x01f3f6ee,8)
end

function Produce.master(pen)
    Desks.station(pen,0,-2.4,0,2,black,2)
    for s=-1,1,2 do Urban.stack(pen,s*1.9,-4.5,s*-20,2) end
    Sound.slats(pen,"z1",-2.7,2.7,0.2,3.5,ply)
    Sound.panels(pen,"x1",-4.8,4.4,0.5,3.1,{cloth[3],cloth[4]},black)
    Sound.panels(pen,"x2",-4.8,4.8,0.5,3.1,{cloth[4],cloth[3]},black)
    Desks.rack(pen,-2.3,-0.9,90,7,5)
    Desks.tape(pen,2.3,-0.9,-90)
    pen:put("lichtflut_teppich",0,-0.4,0,0.002,1.2)
    pen:put("lichtflut_sofa",1,2.4,180)
    Sound.skyline(pen,"z2",1,0.9,3,2.2,ply)
    for i=-1,1 do Sound.cloud(pen,0,i*2.9-0.4,3.8,1.9,3.3,i==0 and cloth[3] or cloth[4],2,0.1) end
    Urban.strip(pen,"z1",-2.7,2.7,3.6,foam)
end

-- A wall of modules, a row of keyboards and enough cords for both.
function Produce.lab(pen)
    Keys.modular(pen,-2.5,1.9,180,1.9,5)
    Keys.modular(pen,-0.4,1.9,180,1.9,5)
    Keys.stack(pen,-3.1,-1.1,90,3,2)
    Keys.stack(pen,-1.5,-1.95,0,2,6)
    pen:put("krankenhaus_hocker",-1.7,0.9,0)
    pen:put("krankenhaus_hocker",-1.5,-1.15,180)
    Sound.hooks(pen,"x2",0,2.6,2)
    Urban.mural(pen,"z1",2.3,0.4,2,2.8,{ink,foam,coral},7)
    Urban.strip(pen,"z2",-3.4,1.2,3.3,0x8f6fae)
    Rooms.tube(pen,-1,0,3.3,4,false,0x01f3f6ee,7)
end

function Produce.second(pen)
    Sound.pane(pen,"x2",-0.4,0.9,3,1.4,black)
    Desks.console(pen,2.4,-0.4,-90,2.8,0x2b3337,true)
    pen:put("polizei_drehstuhl",1.2,-0.4,90)
    for s=-1,1,2 do Desks.monitor(pen,2.95,-0.4+s*1.85,-90+s*-25) end
    Desks.rack(pen,-0.4,-4.1,0,9,4)
    Desks.rack(pen,0.3,-4.1,0,9,1)
    Keys.stack(pen,-2.7,-1.6,90,3,3)
    pen:put("krankenhaus_hocker",-1.9,-1.6,-90)
    pen:put("motel_teppich",-1.2,2,0,0.002)
    pen:put("lichtflut_sofa",-2.7,2,90)
    pen:put("friseur_couchtisch",-1,2)
    Sound.panels(pen,"x1",-4.2,4.2,1.5,3.1,cloth,black)
    Sound.slats(pen,"z1",-3.2,3.2,1.2,3.2,ply)
    Urban.strip(pen,"x1",-4.4,4.4,3.45,foam)
    Sound.cloud(pen,0.4,-0.4,3.6,4,3.25,cloth[2],3,0.14)
    Sound.cloud(pen,-0.8,3,3.4,1.9,3.3,cloth[1],1,0.08)
end

function Produce.take(pen)
    Sound.pane(pen,"x1",-0.4,0.9,3,1.4,black)
    Sound.pane(pen,"x2",-0.6,0.9,2.6,1.4,black)
    pen:put("lichtflut_teppich",0,-0.9,90,0.002,1.2)
    pen:put("ton_mikro",-0.5,-0.6,-90)
    Sound.stand(pen,-1.1,-0.7,90,true)
    Keys.upright(pen,0.3,-3.9,0,M.lacquer+foam)
    pen:put("ton_gitarre",2.2,-2.9,-60)
    pen:put("ton_amp",2.3,1.7,-90)
    pen:put("saltlight_barhocker",0.6,-0.6,-90)
    Sound.panels(pen,"z1",-2.8,2.8,1.7,3.1,cloth,black)
    Sound.diffuser(pen,"x2",2.6,0.5,2.4,2.6,ply)
    Sound.cloud(pen,0,-0.8,3.4,4,3.2,cloth[1],2,0.12)
    Rooms.tube(pen,0,2.9,3.2,2.6,false,0x01f3f6ee,6)
end

return Produce
