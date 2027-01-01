local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Scenes = require("tests.render_scenes")
local Site = require("games.linden.klint.saltlight.site")
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
local Style = setmetatable({},{__index=require("games.linden.client")})
local output = arg[3] or "build/klint_saltlight"
assert(os.ensureDirectory(output))
window.open(1536,864,"Saltlight",true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world,Style,require("engine.client.fonts").new())
scene:configure(require("tests.film")())
local time = 0

-- Eyes and targets are {x, height, z} in world metres.
local function view(name,eye,aim,fov,hour)
    if arg[4] and not (","..arg[4]..","):find(","..name..",",1,true) then return end
    local x,y,z = unpack(eye)
    local u,v,w = unpack(aim)
    local camera = {eye={x=x,y=y,z=z},target={x=u,y=v,z=w},yaw=math.atan2(u-x,z-w),overview=true}
    local focus = {id=0,x=x,z=z}
    Style.fov = fov
    world.environment = Scenes.climate(Game,{x=x,z=z,sky="sun"},hour)
    time = time+20
    scene:update(focus,{},time,true)
    for _=1,60 do
        time = time+1/60
        world.environment.seconds = time
        scene:render(focus,{},camera,time)
        window.finish()
    end
    scene:render(focus,{},camera,time)
    assert(window.screenshot(("%s/%s.png"):format(output,name)))
    window.finish()
    print(name)
end

-- A camera of the operator: position, heading in degrees clockwise from north and pitch.
local function operator(name,eye,heading,pitch,hour)
    local a,p = math.rad(heading),math.rad(pitch)
    local x,y,z = unpack(eye)
    view(name,eye,{x+math.sin(a)*math.cos(p)*20,y+math.sin(p)*20,z-math.cos(a)*math.cos(p)*20},60,hour)
end

local function club(name,eye,aim,fov,hour)
    local o = Site.origin
    view(name,{o.x+eye[1],eye[2],o.z+eye[3]},{o.x+aim[1],aim[2],o.z+aim[3]},fov,hour)
end

operator("auftrag",{1141.17,31.72,12751.57},62,-12.1,4.75)
for _,light in ipairs({{"tag",13},{"abend",18},{"nacht",22}}) do
    local label,hour = unpack(light)
    operator("auftrag-"..label,{1141.17,31.72,12751.57},62,-12.1,hour)
    operator("auftrag-zwei-"..label,{1143.69,32.29,12749.62},120.4,-22,hour)
    club("ankunft-"..label,{-26,1.9,-3},{0,2.6,0.5},66,hour)
    club("pool-"..label,{16,2.5,-7.2},{30,0.2,1.5},70,hour)
    club("bar-"..label,{10.9,2.4,-4.6},{3.5,1.6,-15},72,hour)
    club("buehne-"..label,{24,2.5,13.6},{25.2,2.4,31},68,hour)
    club("meer-"..label,{58,0.6,9},{20,2.4,-2},62,hour)
    club("luft-"..label,{62,34,52},{14,0,0},56,hour)
end
club("grundriss",{6,68,0.1},{6,0,0},72,13)
club("luft-strasse",{-52,30,-34},{6,0,-2},60,15)
club("lounge",{10.9,2.4,4.6},{1,1.6,9.5},72,16)
club("dachterrasse",{10.8,6.4,-5.5},{2,5.2,-16},72,17)
club("treppe",{13.5,2.4,-26},{6,2.6,-20},70,15)
club("ruhe",{25,2.9,-24.5},{11,1.4,-33},72,15)
club("waschraum",{4.2,2.4,14.2},{1,1.6,19},75,15)
club("strand",{44,1.7,-24},{38,0.9,6},66,15)
club("durchblick",{-4.6,2.3,0},{34,1,0},60,10)
club("parken",{-49,2,-34.5},{-30,0.8,-66},70,15)
club("pfad",{-22,1.9,-42},{-10,1.4,-18},66,15)
club("nachbar",{-40,2,62},{20,3,34},66,15)
club("dj",{27.8,3.2,33.6},{24.4,2.2,26},72,21)
