local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Look = require("games.linden.character.look")
local Scenes = require("tests.render_scenes")
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
local Style = setmetatable({},{__index=require("games.linden.client")})
local output = arg[3] or "build/klint_beach"
assert(os.ensureDirectory(output))
window.open(1536,864,"South Sands",true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world,Style,require("engine.client.fonts").new())
scene:configure(require("tests.film")())
local time = 0

-- Bathers reach their lounger or chair with the same interaction as a player.
local function bather(id,x,z,swim,action)
    local p,look = Game.spawn(id,"Gast"..id),Look.neutral()
    look.body,look.swim,look.hair,look.skin,look.shoes,look.socks = id%2+1,swim,id*5+3,id,4,4
    p.state.look = Look.encode(look)
    p.x,p.z = x,z
    assert(not world:blocked(x,z,Game.radius))
    if action then
        assert(Game.interaction(world,p,{p})==action,"No "..action)
        assert(Game.action(world,p,{p},"use"))
    end
    return p
end

local guests = {
    bather(2,863.1,13005.3,5,"rest"),bather(3,892.8,13005.3,12,"rest"),
    bather(4,885,12990.7,8,"sit"),bather(5,877.6,12990.3,11),bather(6,886,13020,2),
}

-- Eyes and targets are in world metres. Further pictures show the same view and sea after the given seconds.
local function view(name,eye,aim,fov,hour,sky,times)
    if arg[4] and not (","..arg[4]..","):find(","..name..",",1,true) then return end
    local x,y,z = unpack(eye)
    local u,v,w = unpack(aim)
    local camera = {eye={x=x,y=y,z=z},target={x=u,y=v,z=w},yaw=math.atan2(u-x,z-w),overview=true}
    local focus = {id=0,x=x,z=z}
    Style.fov = fov
    world.environment = Scenes.climate(Game,{x=x,z=z,sky=sky or "sun"},hour)
    time = time+20
    scene:update(focus,guests,time,true)
    for _=1,60 do
        scene:render(focus,guests,camera,time)
        window.finish()
    end
    local start = world.environment.seconds
    for i,step in ipairs(times or {0}) do
        for frame=1,6 do
            local now = time+step+frame/60
            world.environment.seconds = start+step+frame/60
            scene:render(focus,guests,camera,now)
            if frame==6 then assert(window.screenshot(("%s/%s%s.png"):format(output,name,times and "-"..i or ""))) end
            window.finish()
        end
    end
    print(name)
end

for _,light in ipairs({{"mittag",13},{"abend",18.4},{"nacht",22}}) do
    local label,hour = unpack(light)
    view("weg-"..label,{862,1.85,12947},{866,0.9,12975},68,hour)
    view("deck-"..label,{881.5,2.6,12985},{883,-0.4,13012},72,hour)
    view("wasser-"..label,{874,-1.5,13050},{882,0.4,12995},62,hour)
    view("fern-"..label,{905,9,13150},{882,0,12990},45,hour)
end
view("ostspitze",{1246,2.6,12716},{1266,-1.4,12790},68,11)
view("ost-suedost",{1236,2.2,12846},{1100,-1,12888},66,16)
view("villa",{1152,1.5,12868},{1150,1.4,12830},68,14)
view("suedost",{1036,2.4,12912},{1130,-1.2,12874},66,10)
view("nase",{1012,2.4,12962},{930,-1.4,13032},68,14)
view("west",{790,2.4,12984},{690,-1,12980},66,16)
view("westende",{640,2.4,12950},{580,-0.8,12950},68,15)
view("luft",{960,190,13230},{930,0,12890},58,13)
view("luft-ost",{1400,110,12960},{1180,0,12800},56,11)
view("brandung",{1400,110,12960},{1180,0,12800},56,11,"sun",{0,1.5,3,4.5,6})
view("bar",{880.6,2.45,12991.8},{874.5,1.9,12990},66,15)
view("kabinen",{882.2,2.5,12992.5},{885.6,1.9,12987.5},66,15)
view("dusche",{882.4,1.9,12999.5},{885.6,1.1,12996.5},66,15)
view("liegen",{860.6,1.5,13008},{866,0.4,13003},62,15)
view("liege-nah",{861.6,1.2,13005.2},{863,0.4,13003.4},58,15)
view("flanke",{850,1.4,13022},{838,-1,13036},70,15)
view("duene",{897,2.2,12994},{908,1.2,12982},70,15)
view("oben",{882,48,13062},{880,0,12990},60,13)
view("steg",{876,2.6,12978.5},{866,0.4,12973},66,16)
view("ufer",{1186,0.05,12878},{1214,-2.6,12882},68,14,"sun",{0,1.5,3,4.5,6})
view("saum",{868,-0.9,13019},{884,-3,13028},64,14,"sun",{0,1.5,3,4.5})
view("saum-flach",{861,-1.6,13021},{890,-2.9,13026},60,18.2,"sun",{0,0.1,0.2,0.3})
