-- Upper floor for the team: support office, meeting room, two offices, files and a kitchen behind one staff door.
local F = require("games.linden.klint.kcpd.lobby.fittings")
local R = require("games.linden.klint.civic.rooms")
local O = require("games.linden.klint.civic.ornament")
local Boards = require("games.linden.klint.fitout.boards")
local Safety = require("games.linden.klint.fitout.safety")
local reader = require("games.linden.klint.hospital.lock").reader
local Site = require("games.linden.klint.townhall.site")
local X = require("games.linden.klint.townhall.fixtures")
local front,rear = -Site.d/2+0.27,Site.d/2-0.27
local e = Site.lobby

-- Stairs and lift end in a lobby. Its only way on is the staff door with a reader on both sides.
local function lobby(b)
    local z = 3.3
    F.wall(b,(e.left+e.right)/2,e.front+0.1,e.right-e.left+0.2,0.2)
    F.wall(b,e.left,(Site.lift.door+e.front)/2+0.1,0.2,e.front-Site.lift.door)
    local door = F.partition(b,-1,e.right,Site.stairs.z-0.05,e.front,z,1.3,"staff","Staff only")
    door.automatic,door.access = true,"townhall"
    for s=-1,1,2 do b:part(reader,e.right+s*0.1,0,z-s*0.95,s*90) end
    Safety.exit(b,e.right+0.13,2.76,z,90)
    b:prop("krankenhaus_gruenpflanze",-8.4,4.1)
    X.globe(b,-5.6,3.4,4.6,0.85)
end

local function support(b)
    F.partition(b,-1,3.3,front,rear,1.5,1.8,"oak")
    for _,x in ipairs({6.9,12.3}) do
        for _,z in ipairs({-6,-1}) do
            X.desks(b,x,z)
            F.lamp(b,x,z)
        end
    end
    b:part(Boards.status,3.41,0,-3.4,90,{w=3,h=1.3,color=b.site.trim,seed=5})
    b:part(Boards.cork,3.41,0,5.2,90,{w=2.2,seed=9})
    R.lounge(b,11.6,6)
    b:prop("krankenhaus_gruenpflanze",15.2,8.7)
    b:prop("krankenhaus_gruenpflanze",3.9,-8.7)
    b:part(O.files,5.4,0,8.9,180,5)
    b:solid(5.4,0.75,8.9,2.5,1.5,0.66)
    X.globe(b,5.6,6)
end

local function meeting(b)
    F.partition(b,0,-4,-2.7,3.3,0.3,1.3,"oak")
    F.wall(b,-2.7,(front-4)/2,0.2,-4-front)
    for s=-1,1,2 do b:prop("polizei_besprechungstisch",0.3+s*1.06,-7.3,90) end
    for _,x in ipairs({-1.3,-0.3,0.9,1.9}) do
        b:prop("polizei_stuhl",x,-8.25,0)
        b:prop("polizei_stuhl",x,-6.35,180)
        b:prop("klint_form",x,-7.5,0,0.764)
    end
    X.cups(b,0.3,-7.1,0.764,4)
    b:part(Boards.status,-2.59,0,-6.4,90,{w=2.2,h=1.2,color=b.site.trim,seed=3})
    b:prop("klint_bild_viadukt",3.18,-6.4,-90,1.5)
    F.lamp(b,0.3,-7.3)
end

-- Both project leads look out over the car park.
local function office(b,back,ahead,at,desk,seed)
    F.partition(b,1,-11.1,back,ahead,at,1.3,"oak")
    R.rug(b,-13.5,desk,3.8,4)
    R.desk(b,-13.5,desk)
    b:prop("eigenheim_buecherwand",-11.42,desk,-90)
    b:prop("krankenhaus_gruenpflanze",-15.3,back+0.6)
    b:prop("klint_bild_"..seed,-13.5,ahead-0.12,180,1.5)
    F.lamp(b,-13.5,desk)
end

local function files(b)
    F.partition(b,1,-11.1,5.52,rear,7.37,1.2,"oak")
    b:part(O.files,-13.2,0,5.95,0,7)
    b:solid(-13.2,0.75,5.95,3.5,1.5,0.66)
    for i=0,1 do b:prop("polizei_regal",-12.6-i*1.36,8.98,180) end
    for i=0,7 do b:prop("polizei_ordner",-12.2-i*0.13,8.98,180,1.58) end
    X.globe(b,-13.4,7.4,5,0.9)
end

local function kitchen(b)
    b:prop("eigenheim_wandkueche",-6.9,5.18)
    b:prop("krankenhaus_gruenpflanze",-4.2,5.3)
    b:prop("polizei_kaffeeautomat",-7.9,5.16,0,0.92)
    b:prop("eigenheim_tafel",-6,7.8)
    for s=-1,1,2 do
        b:prop("restaurant_stuhl",-6+s*1.8,7.8,-90*s)
        for i=-1,1,2 do b:prop("restaurant_stuhl",-6+i*0.75,7.8+s*0.92,s==1 and 180 or 0) end
    end
    b:prop("eigenheim_obstschale",-6,7.8,0,0.766)
    X.cups(b,-5.2,7.7,0.766,2)
    X.globe(b,-6,7.2)
    X.globe(b,-9.95,1.5,5.2,0.8)
    X.globe(b,-9.95,-5.6,4.8,0.8)
end

local function washroom(b)
    F.wall(b,-2.7,(front-4.52)/2,0.2,-4.52-front)
    b:prop("polizei_wc",-6.6,-8.75)
    b:prop("polizei_papierhalter",-6.1,-9.12,0,0.72)
    b:prop("polizei_waschbecken",-3.5,-8.9)
    b:prop("polizei_spiegel",-3.5,-9.15,0,1.2)
    b:prop("krankenhaus_spender",-4.1,-9.15,0,1.27)
    b:prop("autohaus_treteimer",-3.1,-5.1)
    X.globe(b,-5.6,-6.9,5,0.85)
end

return function(b)
    lobby(b)
    support(b)
    meeting(b)
    office(b,front,-1.84,-4,-6.4,"reede")
    office(b,-1.84,5.52,-0.5,2.3,"gezeiten")
    for _,z in ipairs({-1.84,5.52}) do F.wall(b,-13.47,z,4.54,0.16) end
    files(b)
    kitchen(b)
    washroom(b)
    b:prop("eigenheim_samtsofa",0.3,8.6,180)
    b:prop("krankenhaus_gruenpflanze",2.6,8.6)
    b:part(Boards.cork,-2.58,0,-1.5,90,{w=2,seed=4})
    b:prop("klint_bild_fassade",3.19,-1.9,-90,1.5)
    b:prop("klint_bild_werft",3.19,5.6,-90,1.5)
    X.globe(b,0.3,-1.4)
    X.globe(b,0.3,5.6)
end
