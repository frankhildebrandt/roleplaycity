local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Look = require("games.linden.character.look")
local Scenes = require("tests.render_scenes")
local Site = require("games.linden.klint.tides.site")
local Seats = require("games.linden.klint.tides.seats")
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
local Style = setmetatable({},{__index=require("games.linden.client")})
local output = arg[3] or "build/klint_tides"
assert(os.ensureDirectory(output))
window.open(1536,864,Site.name,true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world,Style,require("engine.client.fonts").new())
scene:configure(require("tests.film")())
local time = 0

local function guest(id,u,v,yaw)
    local p,look = Game.spawn(id,"Gast"..id),Look.neutral()
    look.body,look.hair,look.skin = id%2+1,id%12*3+3,id%6+1
    p.state.look = Look.encode(look)
    p.x,p.z = Site.point(u,v)
    p.yaw = Site.turn+math.rad(yaw)
    return p
end

-- Guests sit down with the same interaction as a player.
local function seated(id,place)
    local out = math.rad(place[3])
    local p = guest(id,place[1]-0.55*math.cos(out),place[2]+0.55*math.sin(out),0)
    assert(Game.action(world,p,{p},"use") and p.state.sitting,"Nobody sits at "..id)
    return p
end

local guests = {guest(2,-0.45,Site.stage.v,90),guest(3,0.45,Site.stage.v,-90)}
for i,n in ipairs({2,3,7,11,16,22,29}) do guests[#guests+1] = seated(3+i,Seats.rows[n]) end
for i,n in ipairs({3,4,8,12,21,27}) do guests[#guests+1] = seated(20+i,Seats.table[n]) end

-- Eyes and targets are {u, height, v} on the decks or world metres for everything outside.
local function view(name,eye,aim,fov,hour,outside)
    if arg[4] and not (","..arg[4]..","):find(","..name..",",1,true) then return end
    local function place(p)
        if outside then return p[1],p[2],p[3] end
        local x,z = Site.point(p[1],p[3])
        return x,p[2],z
    end
    local x,y,z = place(eye)
    local u,v,w = place(aim)
    local camera = {eye={x=x,y=y,z=z},target={x=u,y=v,z=w},yaw=math.atan2(u-x,z-w),overview=true}
    local focus = {id=0,x=x,z=z}
    Style.fov = fov
    world.environment = Scenes.climate(Game,{x=x,z=z,sky="sun"},hour)
    time = time+20
    scene:update(focus,guests,time,true)
    for _=1,60 do
        scene:render(focus,guests,camera,time)
        window.finish()
    end
    scene:render(focus,guests,camera,time)
    assert(window.screenshot(("%s/%s.png"):format(output,name)))
    window.finish()
    print(name)
end

for _,light in ipairs({{"mittag",13},{"abend",18},{"nacht",22}}) do
    local label,hour = unpack(light)
    view("trauung-"..label,{0.3,0.85,-7.6},{0,0.2,6},64,hour)
    view("fest-"..label,{5.5,2.5,-37.5},{-1,0.5,-27},70,hour)
    view("fern-"..label,{17,3.2,12},{-1,-0.3,-8},62,hour)
end
view("luft",{34,30,8},{0,-1,-15},52,13)
view("grundriss",{0.1,62,-15},{0,0,-15.5},50,13)
view("wasser",{-10,-2,16},{0,0,2},62,17)
view("reihen",{4.5,1.1,6.8},{-3,-0.6,-2},70,16)
view("bogen",{1.2,0.7,0.8},{0,0.9,6.4},62,16.5)
view("tafel",{-4.2,2.1,-25.5},{-6.4,0.9,-30},62,16)
view("theke",{3.3,2.1,-31},{6.9,1.2,-28.4},62,16)
view("rampe",{1,2,-21},{0,-0.8,-6},66,16)
view("unten",{13,-1.9,-9},{0,-1.5,-3},62,15)
view("zugang",{697,1.9,12836},{690,1,12850},66,15,true)
view("weg",{690,2.7,12878},{672,3.4,12908},66,15,true)
view("kuppe",{667,5.5,12920},{630,0,12985},62,17.2,true)
view("steg",{657,3.4,12945},{634,0,12980},62,16,true)
