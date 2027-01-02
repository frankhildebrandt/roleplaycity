local M = require("games.linden.scenery.materials")
local Desks = require("games.linden.klint.homes.studio.things.desks")
local Rooms = require("games.linden.klint.homes.studio.things.rooms")
local Urban = require("games.linden.klint.homes.studio.things.urban")
-- The ground floor: a painted hall, the lifts, the loading room and two shops for rent.
local Street = {}
local coral,foam,sand,ink = 0xe06a4e,0x7cc2b4,0xe9d9b6,0x22313a
local black,ply = 0x1f2427,M.planks+0xa98e6c

function Street.hall(pen)
    Urban.mural(pen,"x1",0,0,2*pen.hd-0.3,pen.clear,{ink,foam,sand,coral},2)
    Rooms.desk(pen,-3.2,-0.6,90,3.6,M.concrete+0x8f9290,M.lacquer+coral)
    Rooms.mailboxes(pen,"x2",-2.4,9,6,M.lacquer+foam)
    pen:put("eigenheim_paketstele",pen.hw-0.6,0.3,-90)
    pen:put("motel_teppich",2.9,3,0,0.002,1.1)
    pen:put("lichtflut_sofa",4.3,3,-90)
    pen:put("friseur_couchtisch",2.7,3)
    for s=-1,1,2 do pen:put("motel_sessel",2.7,3+s*1.6,s==1 and 180 or 0) end
    pen:put("pflanzkuebel",4.7,4.85)
    pen:put("pflanzkuebel",-4.7,4.8)
    pen:put("pflanzkuebel",-4.7,-4.7)
    for i=-1,1 do
        Rooms.tube(pen,i*3.3,-0.4,3.7,6,true,0x01f3f6ee,8)
        Urban.tray(pen,i*3.3+1,0,4.3,2*pen.hd-0.6,true)
    end
    local k = pen:at(0,0.003,0)
    for i=0,6 do k:box(0,0,4.6-i*1.5,0.16,0.004,0.9,coral) end
end

function Street.lifts(pen)
    Rooms.tube(pen,-4.5,0.1,3.7,2.6,false,0x01f3f6ee,6)
    Rooms.tube(pen,3.6,0.1,3.7,3.4,false,0x01f3f6ee,7)
end

function Street.vacant(pen,space) Rooms.vacant(pen,space.seed) end

-- Loudspeakers and cases wait for the next show behind the roller gate.
function Street.loading(pen)
    local k = pen:wall("z1",0.8,0,1.5)
    for i=0,11 do k:box(0,0.12+i*0.24,0.05,3.2,0.22,0.05,i%2==0 and 0x59656b or 0x65727a) end
    for s=-1,1,2 do k:box(s*1.68,1.45,0.08,0.14,2.9,0.16,black) end
    k:box(0,2.98,0.12,3.5,0.3,0.26,M.lacquer+coral)
    Urban.stack(pen,3.2,2.6,-90,2)
    Urban.stack(pen,3.2,1.4,-90,2)
    for i,p in ipairs({{-2.9,-3.3,0},{-2.9,-1.9,5},{3,-3.2,0}}) do
        pen:put("speicher_case",p[1],p[2],p[3])
        if i~=2 then pen:put("speicher_case",p[1],p[2],p[3]-3,0.79) end
    end
    Desks.rack(pen,1.9,3.2,180,11,3)
    pen:put("baudi_haus_hubwagen",3.1,-0.9,0)
    Rooms.tube(pen,0,0,3.7,3.4,false,0x01f3f6ee,8)
end

return Street
