local Furnish = require("games.linden.klint.homes.furnish")
local dining = require("games.linden.klint.homes.dining")
local arrangements = {}
local outer,inner = 0.27,0.12
local rugs = {"klint_teppich_crown","klint_teppich_flint"}
local fires = {"klint_kamin_crown","klint_kamin_flint"}
local views = {"klint_bild_horizont","klint_bild_reede","klint_bild_gezeiten","klint_bild_viadukt"}
local prints = {"klint_bild_nacht","klint_bild_pylon","klint_bild_kupfer","klint_bild_kaskade"}

local function pick(list,seed) return list[seed%#list+1] end

local function lamp(place,x,z)
    place("klint_wohn_beistelltisch",x,z)
    place("klint_wohn_tischlampe",x,z,0,0.557)
end

-- A frame at a wall: Z runs from the wall into the room, X along it.
local function facing(place,x,z,yaw)
    local n,c = math.sin(math.rad(yaw)),math.cos(math.rad(yaw))
    return function(id,u,v,turn,lift,scale)
        place(id,x+c*u+n*v,z-n*u+c*v,yaw+(turn or 0),lift,scale)
    end
end

-- The sofa faces the fire. Two armchairs close the circle on both sides of the rug.
local function fireside(at,seed)
    at(pick(fires,seed),0,0.33,0,0,0.92)
    at(pick(rugs,seed),0,2.75)
    at("klint_wohn_couchtisch",0,2.75,0,0.01)
    at("krankenhaus_zeitschrift",-0.08,2.7,-24,0.494)
    at("klint_wohn_leinensofa",0,4.35,180)
    at("klint_wohn_sessel",-1.9,2.45,75)
    at("klint_wohn_sessel",1.9,2.45,-75)
end

-- A second sofa looks out over the terrace.
local function lookout(place,x,z,seed)
    place("klint_teppich_rund",x,z-2.3)
    place("klint_wohn_leinensofa",x,z-3.4)
    place("klint_wohn_couchtisch",x,z-2.1,0,0.01)
    lamp(place,x+1.85,z-3.4)
    if seed%2==0 then place("story_fernrohr",x-1.95,z-3.2) end
end

-- The bed looks towards the glass. A small table with a lamp stands on each side, or only on the given one.
local function sleeping(at,only)
    at(rugs[1],0,2.1)
    at("eigenheim_polsterbett",0,1.14)
    for side=-1,1,2 do
        if not only or side==only then lamp(at,side*1.42,0.4) end
    end
end

function arrangements.living(place,r,seed)
    local x = math.min(r.core+r.gap,r.x2-1.65)
    fireside(facing(place,x,r.z1+inner,0),seed)
    place("eigenheim_buecherwand",r.x1+outer+1.15,r.z1+inner+0.2)
    local deep = r.z2-r.z1>9
    local table = r.z1+(deep and 3.7 or 3.6)
    dining(place,r.x1+2,table,true)
    for i=-1,1 do place("eigenheim_pendel",r.x1+2,table+i*0.94,0,r.clear,0.68) end
    if deep then lookout(place,r.x1+3.72,r.z2,seed) end
    place("krankenhaus_gruenpflanze",r.x1+0.85,r.z2-0.85,20,0,1.1)
    place("zitrusbaum",r.x2-0.9,r.z2-0.9)
end

-- The kitchen wall hides the glass of the side. Guests sit at the island and look into the living room.
function arrangements.kitchen(place,r)
    local wall,z = r.x2-outer-0.37,r.z1+2.75
    local island = wall-2.2
    place("eigenheim_wandkueche",wall,z,-90)
    place("polizei_kaffeeautomat",wall,z-1.41,-90,0.916)
    place("eigenheim_kochinsel",island,z,-90)
    place("eigenheim_obstschale",island,z+0.8,0,0.92)
    place("restaurant_brett",island,z-0.5,-80,0.92)
    for i=-1,1 do
        place("eigenheim_pendel",island,z+i*0.94,0,r.clear,0.68)
        place("kneipe_barhocker",island-0.85,z+i*0.8,90)
    end
    if r.z2-r.z1>6.6 then place("pizzeria_weinregal",r.x2-outer-0.27,z+2.95,-90) end
end

-- The owners sleep against the core of the house and see the side garden.
local function owners(place,r,seed)
    local middle = (r.z1+r.z2)/2
    sleeping(facing(place,r.x2-inner,middle-0.3,-90))
    place(pick(prints,seed),r.x2-inner,middle+2.05,-90,0.85)
    place("klint_wohn_sessel",r.x1+0.95,r.z1+1,55)
    lamp(place,r.x1+0.75,r.z1+2)
    place("krankenhaus_gruenpflanze",r.x1+0.8,r.z2-0.75)
    if r.x2-r.x1>6 then place("eigenheim_samtsofa",r.x1+2.3,r.z2-inner-0.5,180) end
end

-- Guests look over the rear garden. The corner room looks over the terrace.
function arrangements.bed(place,r,seed)
    if r.x2==r.core then return owners(place,r,seed) end
    local corner = r.z1>r.landing
    sleeping(facing(place,r.x2-2.06,corner and r.z1+inner or r.z2-inner,corner and 0 or 180),corner and 1 or -1)
    place("eigenheim_ankleide",r.x1+inner+0.31,corner and r.z1+2.75 or r.z1+1.3,90)
end

function arrangements.dressing(place,r)
    if r.x2==r.core then
        place("eigenheim_ankleide",r.x2-inner-0.31,(r.z1+r.z2)/2,-90)
    else place("eigenheim_ankleide",r.x2-outer-0.31,(r.z1+r.z2)/2,-90) end
end

function arrangements.study(place,r)
    local x,z = r.x2-2.1,r.z2-2.1
    place(rugs[2],x,z)
    place("eigenheim_schreibtisch",x,z,180)
    place("polizei_drehstuhl",x,z-0.75)
    place("polizei_schreibtischlampe",x+0.45,z,180,0.76)
    place("eigenheim_buecherwand",x,r.z1+inner+0.2)
    place("klint_wohn_sessel",r.x1+0.9,r.z2-0.95,140)
    place("krankenhaus_gruenpflanze",r.x2-0.8,r.z2-0.8)
end

-- The foyer greets with a console and a mirror. The passage of the guests only gets a picture.
function arrangements.hall(place,r,seed)
    if r.x2~=r.right then return end
    local z = (r.z1+r.z2)/2
    place("eigenheim_konsole",r.x2-outer,z,-90)
    if r.x2-r.x1>4 then place(pick(views,seed),r.x1+3.1,r.z1+inner/2,0,1.25,0.7) end
end

local salons = {}

-- The doors of the salons lie in the middle of the wall towards the corridor. The fire burns on the lobby side.
function salons.fire(place,r,seed)
    local z = r.z2-(r.z2-r.z1>9 and 4.6 or 3.4)
    fireside(facing(place,r.x2-inner,z,-90),seed)
    place("krankenhaus_gruenpflanze",r.x2-0.75,r.z2-0.75)
end

function salons.library(place,r)
    local x,z = r.x1+inner,r.z2-3
    for side=-1,1,2 do place("eigenheim_buecherwand",x+0.2,z+side*1.11,90) end
    place(rugs[2],x+2.4,z,90)
    place("klint_wohn_couchtisch",x+2.4,z,0,0.01)
    for side=-1,1,2 do
        place("klint_wohn_sessel",x+1.9,z+side*1.45,side==1 and 160 or 20)
        place("klint_wohn_sessel",x+3,z+side*1.45,side==1 and -160 or -20)
    end
    if r.z2-r.z1>9 then dining(place,(r.x1+r.x2)/2,r.z1+3) end
end

-- Wine and a long table wait in the room behind the stair.
function salons.tasting(place,r)
    local x,z = (r.x1+r.x2)/2,(r.z1+r.z2)/2-0.4
    dining(place,x,z,r.x2-r.x1<6)
    place("pizzeria_weinregal",r.x2-inner-0.27,r.z1+1.6,-90)
    place("pizzeria_weinregal",r.x2-inner-0.27,r.z1+3.4,-90)
    place("krankenhaus_gruenpflanze",r.x1+0.85,r.z1+0.85)
end

function arrangements.lounge(place,r,seed)
    local salon = r.z1<r.landing and "tasting" or r.x1<0 and "fire" or "library"
    salons[salon](place,r,seed)
end

-- Two pairs of armchairs wait on both sides of the way to the lift. The letter boxes hang near the front door.
function arrangements.entrance(place,r,seed)
    local z = r.z1+2.3
    for i=0,1 do place(rugs[1],0,r.z1+1.7+3.6*i,90) end
    for side=-1,1,2 do
        local wall = side==1 and r.x2-inner or r.x1+inner
        for i=-1,1,2 do place("klint_wohn_sessel",wall-side*0.5,z+i*0.85,-side*90) end
        lamp(place,wall-side*0.42,z)
        place(pick(views,seed+side),wall,z,-side*90,1.35,0.85)
        place("krankenhaus_gruenpflanze",wall-side*0.55,r.z1+0.6)
    end
    return false
end

-- Arrange a room of the apartment houses. Positions are metres in the frame of the house, angles are degrees.
return function(level,objects,space)
    local b = level.building
    local arrange = arrangements[space.kind]
    if not arrange then return false end
    local room = setmetatable({clear=level.clear,gap=b.gap,right=b.w/2,landing=b.d/2-b.front-0.01,
        core=math.floor((-b.w/2+b.spec.suite*b.gap)*1000+0.5)/1000},{__index=space})
    return arrange(function(id,x,z,yaw,lift,scale)
        Furnish.put(level,objects,id,x,z,math.rad(yaw or 0),lift,scale,space)
    end,room,b.seed+level.number)~=false
end
