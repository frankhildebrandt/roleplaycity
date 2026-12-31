local Furnish = require("games.linden.klint.homes.furnish")
local Rooms = require("games.linden.placements.eigenheim.rooms")
local arrangements = {}
local wall = 0.26
local rugs = {"klint_teppich_crown","klint_teppich_flint"}
local fires = {"klint_kamin_crown","klint_kamin_flint"}

-- Everybody meets around the fire. The sofa faces it and keeps the view of the water beside it.
local function fireside(place,b,r)
    local z = b.hearth
    local wide = r.u2-r.u1>4.3
    local middle = r.u2-(wide and 2.75 or 1.9)
    place(fires[b.seed%2+1],r.u2-wall-0.32,z,-90,0,0.92)
    place(rugs[b.seed%2+1],middle,z,90)
    place("klint_wohn_leinensofa",math.max(r.u1+0.55,middle-2),z,90)
    place("krankenhaus_gruenpflanze",wide and r.u1+0.8 or r.u2-0.8,r.z2-0.8,20,0,1.2)
    if not wide then return end
    place("klint_wohn_couchtisch",middle,z,0,0.01)
    place("krankenhaus_zeitschrift",middle-0.08,z+0.05,-24,0.494)
    place("klint_wohn_sessel",r.u2-1.35,z+2.05,-150)
    if r.u2-r.u1>5 then place("klint_wohn_sessel",r.u2-1.35,z-2.1,-30) end
end

local function table(place,u,z,along)
    place("eigenheim_tafel",u,z,along and 90 or 0)
    for i=-1,1 do
        for side=-1,1,2 do
            local a,c = 0.84*i,side*0.99
            local x,y,yaw = u+a,z+c,side==1 and 180 or 0
            if along then x,y,yaw = u+c,z+a,side==1 and -90 or 90 end
            place("restaurant_stuhl",x,y,yaw)
        end
    end
    Rooms.flowers(place,u,z,0.766)
end

-- A second place to sit with a telescope, where a long room leaves space between the table and the fire.
local function lookout(place,r,z)
    local u = r.u2-1.25
    place("klint_teppich_rund",u-0.55,z)
    place("eigenheim_samtsofa",u-1.9>r.u1+0.5 and u-1.9 or r.u1+0.55,z,90)
    place("klint_wohn_beistelltisch",u-0.4,z+0.9)
    place("klint_wohn_tischlampe",u-0.4,z+0.9,0,0.557)
    place("story_fernrohr",r.u2-0.95,z-0.6,90)
end

function arrangements.living(place,b,r)
    if b.plans[0]~=r.plan then return false end
    fireside(place,b,r)
    local long,wide = r.z2-r.z1,r.u2-r.u1
    if long>8.5 then table(place,(r.u1+r.u2)/2+0.2,r.z1+(wide<5.6 and 2.1 or 1.7),wide<5.6) end
    if long>13 then lookout(place,r,r.z1+5.6) end
    return true
end

-- The kitchen wall covers the back of the stair. The island stands in front of it where the room is wide enough.
function arrangements.kitchen(place,_,r)
    local z = r.z1+2.2
    place("eigenheim_wandkueche",r.u1+0.46,z,90)
    place("polizei_kaffeeautomat",r.u1+0.47,z+1.41,90,0.916)
    if r.u2-r.u1<4.9 then
        place("krankenhaus_gruenpflanze",r.u2-0.75,r.z2-0.6)
        return true
    end
    local island = r.u1+2.75
    place("eigenheim_kochinsel",island,z,90)
    place("eigenheim_obstschale",island,z-0.8,0,0.92)
    place("restaurant_brett",island-0.04,z+0.5,80,0.92)
    for i=-1,1 do place("eigenheim_pendel",island,z+i*0.94,0,r.clear,0.68) end
    if r.u2-r.u1>5.5 then
        for i=-1,1 do place("kneipe_barhocker",island+0.85,z+i*0.8,-90) end
    end
    return true
end

-- One or two pairs of chairs share the deck with a few plants. The ways along the glass and around the tower stay free.
function arrangements.balcony(place,b,r)
    local w,d = r.u2-r.u1,r.z2-r.z1
    if w<3 or d<1.8 then return true end
    local z = r.z2-0.72
    for _,t in ipairs(w>9 and {0.24,0.76} or {0.5}) do
        local u = r.u1+w*t
        place("eigenheim_terrassensessel",u-0.9,z,14)
        place("eigenheim_terrassensessel",u+0.9,z,-14)
        place("klint_wohn_beistelltisch",u,z+0.1)
        place("kneipe_windlicht",u,z+0.1,0,0.56)
    end
    if w<5 then return true end
    place("pflanzkuebel",r.u1+0.5,r.z2-0.5)
    if b.form.name~="tower" then place("pflanzkuebel",r.u2-0.5,r.z2-0.5) end
    return true
end

-- Rooms with an arrangement of their own. U is mirrored like the floor plan, angles are in degrees.
return function(level,objects,space)
    local b = level.building
    local arrange,s = arrangements[space.kind],b.form.side
    if not arrange then return false end
    local room = {plan=level.plan,clear=level.clear,z1=space.z1,z2=space.z2,
        u1=math.min(s*space.x1,s*space.x2),u2=math.max(s*space.x1,s*space.x2)}
    return arrange(function(id,u,z,yaw,lift,scale)
        Furnish.put(level,objects,id,s*u,z,math.rad(s*(yaw or 0)),lift,scale,space)
    end,b,room)
end
