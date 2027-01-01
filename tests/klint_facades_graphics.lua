-- check3d klint_facades <folder> [stills|ride|timing] [graphics level] [part of a name] [antialiasing]
-- Fixed views of glass fronts and the skyline in Klint, without a player and always with a complete graphics preset.
local Game = require("games.linden")
local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")
local Scene = require("engine.client.scene")
local folder, mode, level, pick = arg[3] or "build/fassaden", arg[4] or "stills", tonumber(arg[5] or 4), arg[6]
local overcast, sunny, rain = {0.86,0,0.13,0.08}, {0.2,0,0.035,0}, {1,1,0.44,1}
local pixels = mode=="timing" and {2560,1600} or {1908,1459}

local views = {
    {name="breakers", x=1041.11,y=5.61,z=12824.08, yaw=283.1,pitch=-3.7, hour=6.36, sky=overcast, timed=true},
    {name="breakers-mittag", x=1041.11,y=5.61,z=12824.08, yaw=283.1,pitch=-3.7, hour=12, sky=sunny},
    {name="breakers-nacht", x=1041.11,y=5.61,z=12824.08, yaw=283.1,pitch=-3.7, hour=22, sky=sunny, timed=true},
    {name="block-nah", x=993,y=5.3,z=12820, yaw=283.1,pitch=4, hour=6.36, sky=overcast},
    {name="block-nah-mittag", x=993,y=5.3,z=12820, yaw=283.1,pitch=4, hour=12, sky=sunny},
    {name="skyline", x=735,y=12.5,z=12584, yaw=306,pitch=3, hour=6.36, sky=overcast, timed=true},
    {name="skyline-mittag", x=735,y=12.5,z=12584, yaw=306,pitch=3, hour=12, sky=sunny},
    {name="skyline-nacht", x=735,y=12.5,z=12584, yaw=306,pitch=3, hour=22, sky=sunny},
    {name="von-breakers", x=900,y=9,z=12640, yaw=302,pitch=5, hour=12, sky=sunny},
    {name="von-bruecke", x=792,y=8,z=12330, yaw=272,pitch=9, hour=12, sky=sunny},
    {name="vom-flughafen", x=150,y=8,z=13100, yaw=19,pitch=5, hour=12, sky=sunny},
    {name="von-norden", x=408,y=30,z=11900, yaw=185,pitch=5, hour=12, sky=sunny},
    {name="von-lindenholm", x=420,y=6,z=3700, yaw=180,pitch=2, hour=12, sky=sunny},
    {name="aus-der-luft", x=640,y=210,z=12520, yaw=306,pitch=-22, hour=12, sky=sunny},
    {name="strasse-turm", x=456,y=2.2,z=12262, yaw=250,pitch=22, hour=12, sky=sunny},
    {name="hotels", x=492,y=34,z=12112, yaw=152,pitch=9, hour=12, sky=sunny},
    {name="hotels-nacht", x=492,y=34,z=12112, yaw=152,pitch=9, hour=22, sky=sunny},
    {name="hotel-porter", x=520,y=2.2,z=12262, yaw=106,pitch=26, hour=12, sky=sunny},
    {name="hotel-vesper", x=345,y=2.2,z=12262, yaw=253,pitch=30, hour=12, sky=sunny},
    {name="parkhaus", x=466,y=2.2,z=12274, yaw=312,pitch=18, hour=12, sky=sunny},
    {name="parkhaus-hoch", x=488,y=34,z=12268, yaw=302,pitch=-16, hour=12, sky=sunny},
    {name="parkhaus-nacht", x=466,y=2.2,z=12274, yaw=312,pitch=18, hour=22, sky=sunny},
    {name="wohnturm", x=735,y=14,z=12120, yaw=228,pitch=15, hour=12, sky=sunny},
    {name="wohnturm-fern", x=800,y=9,z=12160, yaw=258,pitch=10, hour=12, sky=sunny},
    {name="wohnturm-nacht", x=735,y=14,z=12120, yaw=228,pitch=15, hour=22, sky=sunny},
    {name="viertel-slate", x=-20,y=8,z=11784, yaw=270,pitch=4, hour=12, sky=sunny},
    {name="viertel-cinder", x=-20,y=8,z=12072, yaw=270,pitch=4, hour=12, sky=sunny},
    {name="viertel-ashbank", x=835,y=8,z=11880, yaw=90,pitch=4, hour=12, sky=sunny},
    {name="viertel-ashbank-truebe", x=835,y=8,z=11880, yaw=90,pitch=4, hour=9, sky=overcast},
    {name="viertel-ashbank-nacht", x=835,y=8,z=11880, yaw=90,pitch=4, hour=22, sky=sunny},
    {name="viertel-spindle", x=800,y=9,z=12110, yaw=90,pitch=4, hour=12, sky=sunny},
    {name="viertel-mist", x=408,y=6,z=11440, yaw=180,pitch=4, hour=12, sky=sunny},
    {name="viertel-gilt", x=420,y=16,z=11930, yaw=90,pitch=2, hour=12, sky=sunny},
    {name="viertel-press", x=400,y=16,z=11930, yaw=270,pitch=2, hour=12, sky=sunny},
    {name="viertel-dach", x=300,y=95,z=11600, yaw=200,pitch=-20, hour=12, sky=sunny},
    {name="strasse-nachtregen", x=409,y=2.2,z=12305, yaw=180,pitch=6, hour=22, sky=rain, timed=true},
}

os.ensureDirectory(folder)
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
window.open(1280, 800, "Klint", true)
window.limit(0)
window.minimum(200, 150)
local w, pw = window.size(), window.renderSize()
window.resize(math.floor(pixels[1]*w/pw+0.5), math.floor(pixels[2]*w/pw+0.5))
window.begin()
window.finish()
local scene = Scene.new(world, setmetatable({}, {__index=require("games.linden.client")}), require("engine.client.fonts").new())
local values = Options.read()
Presets.apply(values, level)
local graphics = Options.graphics(values)
graphics.antialias = tonumber(arg[7] or 2)
scene:configure(graphics)

local time = 0
local function camera(view, aside)
    local yaw, pitch = math.rad(view.yaw), math.rad(view.pitch)
    local x, z = view.x+(aside or 0)*math.cos(yaw), view.z+(aside or 0)*math.sin(yaw)
    return {eye={x=x,y=view.y,z=z}, target={x=x+math.sin(yaw)*math.cos(pitch),y=view.y+math.sin(pitch),z=z-math.cos(yaw)*math.cos(pitch)},
        yaw=yaw, overview=true}
end

local function frame(view, aside, file)
    time = time+1/60
    scene:render({id=0,x=view.x,z=view.z}, {}, camera(view,aside), time)
    if file then assert(window.screenshot(file)) end
    window.finish()
end

local function enter(view)
    time = time+10
    world.environment = Game.environment.preview(view.hour, 12, view.sky)
    scene:update({id=0,x=view.x,z=view.z}, {}, time, true)
    for _ = 1, 120 do frame(view) end
end

local function stills(view)
    frame(view, 0, ("%s/%s.png"):format(folder,view.name))
end

-- A slow step to the side, as somebody walking past would see it.
local function ride(view)
    for i = 0, 44 do frame(view, i*0.05, ("%s/%s-%03d.png"):format(folder,view.name,i)) end
end

local function timing(view)
    local cpu, total = {}, {}
    window.syncGPU()
    for i = 1, 160 do
        local start = clock.now()
        time = time+1/60
        scene:render({id=0,x=view.x,z=view.z}, {}, camera(view,0), time)
        window.finish()
        local submitted = clock.now()
        window.syncGPU()
        if i>20 then cpu[#cpu+1],total[#total+1] = (submitted-start)*1000,(clock.now()-start)*1000 end
    end
    table.sort(cpu)
    table.sort(total)
    local function at(list,share) return list[math.ceil(#list*share)] end
    print(("timing view=%s level=%d cpu=%.2f frame_p10=%.2f frame=%.2f"):format(view.name,level,at(cpu,0.5),at(total,0.1),at(total,0.5)))
    io.flush()
end

local run = assert(({stills=stills,ride=ride,timing=timing})[mode], "Unknown mode")
for _, view in ipairs(views) do
    local wanted = mode=="timing" and not pick and view.timed or mode~="timing" and not pick or pick and view.name:find(pick,1,true)
    if wanted then
        enter(view)
        run(view)
        print(view.name)
    end
end
