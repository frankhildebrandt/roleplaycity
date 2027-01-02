-- check3d klint_roofs <folder> [hours] [parts of names, separated by commas] [graphics level]
-- Looks down on every quarter of Klint from 25, 45 and 80 metres, and across from the roofs of taller neighbours.
local Game = require("games.linden")
local Options = require("games.linden.settings.options")
local Scene = require("engine.client.scene")
local folder, hours, pick, level = arg[3] or "build/daecher", arg[4] or "14", arg[5] or "", tonumber(arg[6] or 4)
local sunny = {0.2,0,0.035,0}

-- The camera looks at this place. It stands further back the higher it flies, so the quarter stays in the picture.
local quarters = {
    {name="mist-wharf", x=480,z=11600,yaw=200},
    {name="slate-row", x=-168,z=11790,yaw=290},
    {name="cinder-works", x=-150,z=12020,yaw=250},
    {name="press-lane", x=240,z=11880,yaw=300},
    {name="gilt-terrace", x=560,z=11810,yaw=60},
    {name="crown-point", x=430,z=12330,yaw=190},
    {name="ashbank", x=980,z=11880,yaw=60},
    {name="spindle-yard", x=985,z=12170,yaw=110},
    {name="ironhook", x=-110,z=12740,yaw=230},
    {name="hafengassen", x=140,z=12720,yaw=60},
    {name="werft", x=-320,z=12740,yaw=290},
    {name="breakers", x=900,z=12760,yaw=120},
    {name="breakers-punkt", x=1080,z=12820,yaw=130},
    {name="crown-walk", x=760,z=12595,yaw=330},
    {name="terminal", x=20,z=13070,yaw=190},
    {name="zob", x=264,z=12024,yaw=330},
    {name="betriebshof", x=1032,z=12120,yaw=20},
    {name="kcpd", x=629,z=12010,yaw=30},
    {name="ostkai", x=720,z=11960,yaw=340},
}
local flights = {{25,-20},{45,-27},{80,-34}}

-- From the roof of a taller house or a tower across the street.
local neighbours = {
    {name="nachbar-hotelbar", x=268,y=39,z=11828,yaw=-45,pitch=-28},
    {name="nachbar-spitzen", x=330,y=190,z=12390,yaw=40,pitch=-30},
    {name="nachbar-boerse", x=470,y=150,z=12370,yaw=-50,pitch=-34},
    {name="nachbar-slate", x=-215,y=27,z=11828,yaw=-40,pitch=-22},
    {name="nachbar-tafel", x=-226,y=27,z=11772,yaw=215,pitch=-16},
    {name="nachbar-gilt", x=604,y=66,z=11838,yaw=-60,pitch=-24},
    {name="nachbar-press", x=176,y=48,z=11862,yaw=60,pitch=-26},
    {name="nachbar-gassen", x=100,y=34,z=12740,yaw=70,pitch=-24},
}

os.ensureDirectory(folder)
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
window.open(1280, 800, "Klint", true)
window.limit(0)
local scene = Scene.new(world, setmetatable({}, {__index=require("games.linden.client")}), require("engine.client.fonts").new())
local values = Options.read()
require("games.linden.settings.presets").apply(values, level)
scene:configure(Options.graphics(values))

local time = 0
local function frame(eye, view, file)
    local yaw, pitch = math.rad(view.yaw), math.rad(view.pitch)
    local target = {x=eye.x+math.sin(yaw)*math.cos(pitch), y=eye.y+math.sin(pitch), z=eye.z-math.cos(yaw)*math.cos(pitch)}
    time = time+1/60
    scene:render({id=0,x=eye.x,z=eye.z}, {}, {eye=eye, target=target, yaw=yaw, overview=true}, time)
    if file then assert(window.screenshot(file)) end
    window.finish()
end

local function wanted(name)
    for part in (pick..","):gmatch("([^,]*),") do
        if name:find(part,1,true) then return true end
    end
end

local function shoot(name, eye, view)
    if not wanted(name) then return end
    for hour in hours:gmatch("[^,]+") do
        time = time+10
        world.environment = Game.environment.preview(tonumber(hour), 12, sunny)
        scene:update({id=0,x=eye.x,z=eye.z}, {}, time, true)
        for _ = 1, 90 do frame(eye,view) end
        frame(eye, view, ("%s/%s-%s.png"):format(folder,name,hour))
    end
    print(name)
    io.flush()
end

for _, q in ipairs(quarters) do
    for _, f in ipairs(flights) do
        local back, yaw = f[1]/math.tan(math.rad(-f[2])), math.rad(q.yaw)
        shoot(("%s-%d"):format(q.name,f[1]), {x=q.x-back*math.sin(yaw),y=f[1],z=q.z+back*math.cos(yaw)}, {yaw=q.yaw,pitch=f[2]})
    end
end
for _, n in ipairs(neighbours) do shoot(n.name, {x=n.x,y=n.y,z=n.z}, {yaw=n.yaw,pitch=n.pitch}) end
