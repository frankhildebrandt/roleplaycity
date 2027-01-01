local Game = require("games.linden")
local Sites = require("games.linden.klint.clubs.sites")
local Motion = require("games.linden.doors.motion")
local day = {hour=15.4,weather={0.29,0,0.045,0}}
local night = {hour=22.25,weather={0.38,0,0.06,0}}
local rain = {hour=22.3,weather={0.96,0.71,0.26,1}}

-- Use the walker's culling and mirror pass. Measure the eye above the actual pavement.
local function prepare(scene,camera,open)
    local world,eye = scene.world,camera.eye
    camera.overview = false
    camera.widen = scene.style.fov-(scene.graphics.fov or scene.style.fov)
    eye.y = eye.y+world:height(eye.x,eye.z)
    if not open then return end

    -- Stand within reach of the actual leaf. Restore its collider and displayed pose between shots.
    local door = world:nearDoor({x=eye.x,z=eye.z,state={}},Game.reach)
    assert(door and (door.id==open or door.object and door.object.shape.id==open),"Expected club door "..open)
    local previous = world.open[door.id]
    world.open[door.id] = true
    Motion.advance(world,door)
    return function()
        world.open[door.id] = previous
        Motion.advance(world,door)
    end
end

-- Offsets are measured from each entrance, with negative Z towards the dance floor. Eyes upstairs add their floor.
local function club(view,address,seconds)
    local o = Sites[address].origin
    return function(name,x,z,tx,ty,tz,fov,sky,door,floor)
        local function setup(scene,camera)
            return prepare(scene,camera,door=="entry" and o.door or door)
        end
        sky = sky or night
        view(name,o.x+x,1.62+(floor or 0),o.z+z,o.x+tx,ty,o.z+tz,fov,sky.hour,nil,sky.weather,seconds,setup)
    end
end

return function(view)
    -- Each DJ looks up at a different point in the cueing loop.
    local ruby = club(view,"7 East Cut Avenue",19.74)
    ruby("rubyday",-8.3,3.06,-0.23,2.1,0.79,56,day)
    ruby("rubyrain",3.8,8.52,-0.52,1.32,0.91,54,rain)
    ruby("rubyentry",0.49,0.9,-2.52,1.38,-7.45,73,nil,"entry")
    ruby("rubydoor",0.35,1.35,-0.1,1.5,-2.7,72,nil,"entry")
    ruby("rubylobby",-1.1,-0.75,3.1,1.25,-2.3,70)
    ruby("rubycoats",0.9,-1.5,5,1.3,-2.3,72)
    ruby("rubystage",1.75,-4.6,-1.1,1.45,-14,68)
    ruby("rubynoon",1.75,-4.6,-1.1,1.45,-14,68,day)
    ruby("rubyseats",-3.2,-13.1,1.7,0.75,-8.3,68)
    ruby("rubyrunway",-0.7,-16.9,-0.7,1.3,-6,66)
    ruby("rubybar",-2.67,-3.83,-4.28,1.21,-3.47,55)
    ruby("rubyniche",2.2,-6.4,5.9,1.1,-9.4,62)
    ruby("rubydecks",2.1,-7.7,5.2,1.2,-5,55)
    ruby("rubycorridor",3.6,-13.2,3.75,1.35,-18,66)
    ruby("rubycabin",4.7,-15.9,6.2,0.9,-14.7,84)
    ruby("rubymirror",6.1,-14.75,4.6,1.1,-16.3,84)
    ruby("rubydressing",1.9,-19.5,-4,1.15,-22.6,70)
    ruby("rubylockers",1.6,-21.4,-6.2,1.0,-20.2,72)
    ruby("rubywings",-5.2,-18.2,-1.6,1.4,-15.4,72)
    ruby("rubyoffice",-0.74,-26.75,-3.64,1.16,-28.5,67,nil,"rubyrooms_buerotuer")
    ruby("rubyrear",3.16,-36.32,0,1.84,-30.79,54)
    ruby("rubyqueue",5.6,2.3,0.2,1.5,0.4,68)
    ruby("rubyback",-4.2,-12.9,0.9,1.5,-4.1,74)
    ruby("rubywest",1.9,-9.8,-6.9,1.5,-10.2,74)
    ruby("rubyceiling",2.1,-12.6,-1.4,3.5,-7.6,80)
    ruby("rubystep",1.6,-3.4,1.5,1.5,-9,74)
    ruby("rubyfly",-4.9,-16.5,-5.7,1.7,-14.1,76)
    ruby("rubypegs",0.6,-21.6,1,1.25,-18.9,70)
    ruby("rubypassage",3.6,-23.6,0,1.45,-26.4,72)
    ruby("rubystairs",1.7,-0.75,6,2.2,-1.3,76)
    ruby("rubylanding",1.9,-1.2,4.2,5,-5.6,76,nil,nil,3.9)
    ruby("rubygallery",4.6,-5.2,1.9,4.2,-13,74,nil,nil,3.9)
    ruby("rubygalleryback",5,-13.4,4.2,5,-5,76,nil,nil,3.9)
    ruby("rubyshow",3.4,-9.2,-2.2,1.2,-14.2,72,nil,nil,3.9)
    ruby("rubyvip",-0.2,-1.3,-4.6,4.6,-4.6,78,nil,nil,3.9)
    ruby("rubyvipshow",-2.1,-4.5,-1,2.6,-13,70,nil,nil,3.9)
    ruby("rubyvipnoon",-2.1,-4.5,-1,2.6,-13,70,day,nil,3.9)
    ruby("rubyvipdoor",2.3,-4.9,0.7,5.2,-3.4,74,nil,nil,3.9)
    ruby("rubyhall",-5.8,-13,1.6,3.4,-6.6,80)
    ruby("rubybarview",-3.1,-2.1,-1,1.7,-14,66)
    ruby("rubystaffbar",-3.1,-8.2,-5,1.3,-5.3,60)
    ruby("rubystaffbooth",-0.5,-3.3,2.3,1.4,-3.45,62)
    ruby("rubybooth",1.4,-6.3,5,1.3,-4.4,66)

    local cut = club(view,"21 Civic Avenue",17.04)
    cut("aftercutday",6.15,19.15,0.1,3.62,0.3,35,day)
    cut("aftercutrain",-2.9,8.1,0.21,1.34,0.79,56,rain)
    cut("aftercutentry",0.32,0.92,-2.12,1.34,-7.45,71,nil,"entry")
    cut("aftercutfloor",-5.4,-9.6,0.3,0.92,-10.07,64)
    cut("aftercutdecks",2.76,-10.96,5.1,1.33,-10.13,47)
    cut("aftercutbar",-2.88,-3.83,-4.78,1.21,-3.85,49)
    cut("aftercutseats",-1.83,-13.95,-4.65,1.1,-16.93,53)
    cut("aftercutqueue",6.2,2.4,0.4,1.7,0.3,68)
    cut("aftercutwide",0.4,-1.3,0,1.55,-12,82)
    cut("aftercutnoon",0.4,-1.3,0,1.55,-12,82,day)
    cut("aftercutback",-0.6,-17.2,0.3,1.6,-4,80)
    cut("aftercutcloak",1.2,-4.9,6.6,1.25,-2.3,70)
    cut("aftercutstack",1.6,-13.4,5.6,1.5,-13.6,66)
    cut("aftercutwest",1.2,-11.3,-7,1.45,-11.6,74)
    cut("aftercutpass",0.3,-15.6,0.1,1.45,-20.4,66)
    cut("aftercutoffice",-0.74,-20.0,-3.64,1.16,-21.5,67,nil,"aftercut_buerotuer")
    cut("aftercutwc",0.6,-19.77,4.65,1.31,-20.95,68,nil,"aftercut_wctuer")

    local finch = club(view,"9 Crown Street",14.34)
    finch("finchday",6.72,3.08,-0.18,2.04,0.5,67,day)
    finch("finchrain",-4.05,8.68,0.2,1.36,0.91,54,rain)
    finch("finchentry",0.24,0.93,-2.35,1.37,-12.5,67,nil,"entry")
    finch("finchfloor",-1.66,-3.15,0.85,1.25,-9.57,61)
    finch("finchbar",-3.76,-12.72,-4.05,1.23,-14.68,51)
    finch("finchlounge",1.28,-5.15,5.56,1.42,-3.3,58)
    finch("finchqueue",5.4,2.4,0.3,1.7,0.3,68)
    finch("finchwide",0.4,-1.3,0,1.55,-12,82)
    finch("finchnoon",0.4,-1.3,0,1.55,-12,82,day)
    finch("finchback",-0.4,-17.1,0.2,1.6,-4,80)
    finch("fincheast",-1.2,-10.4,7,1.5,-8.4,74)
    finch("finchwest",1.4,-8.2,-7,1.4,-10.2,74)
    finch("finchcloak",-1.3,-3.4,-5.4,1.2,-0.9,64)
    finch("finchpass",0.3,-15.4,0.1,1.45,-20.4,66)
    finch("finchoffice",-0.74,-20.0,-3.64,1.16,-21.5,67,nil,"velvetfinch_buerotuer")
    finch("finchwc",2.04,-19.64,3.89,1.22,-21.14,68,nil,"velvetfinch_wctuer")
    finch("finchstop",8.92,12.4,6.6,1.9,1.45,60,day)
end
