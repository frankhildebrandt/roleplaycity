-- check3d wagenschau <folder> [kinds, for example 1,2,16] [stock|tuned|rim=5,kit=2] [hour] [views, for example rad,heck]
-- Photographs each model on the open apron of Ironhook Field from the same places, in the real scene on Ultra.
local Game = require("games.linden")
local Options = require("games.linden.settings.options")
local Scene = require("engine.client.scene")
local Chassis = require("games.linden.vehicles.chassis")
local Fleet = require("games.linden.vehicles")
local models = require("games.linden.vehicles.catalog")
local Tuning = require("games.linden.vehicles.tuning")
local folder, kinds, finish, hour = arg[3] or "build/wagenschau", arg[4] or "all", arg[5] or "stock", tonumber(arg[6] or 14)
local chosen = arg[7] or "seite,vorn,hinten,front,heck"
local apron = {x=84, z=13255, yaw=0}
local ultra = 4

-- Every place looks at the middle of the car. The distance grows with its length. Places with "metres" look at the
-- left front wheel, the tail or the nose from close up.
local views = {
    {name="seite", turn=-90, height=1.25, reach=3.1, fov=27},
    {name="vorn", turn=-38, height=1.45, reach=3.0, fov=27},
    {name="hinten", turn=-142, height=1.6, reach=3.0, fov=27},
    {name="front", turn=0, height=1.1, reach=3.1, fov=22},
    {name="heck", turn=180, height=1.1, reach=3.1, fov=22},
    {name="rad", turn=-72, height=0.62, metres=2, fov=30, spot=function(s) return -s.track, s.radius, -s.axle end},
    {name="hinterrad", turn=-128, height=0.75, metres=2.2, fov=34, spot=function(s) return -s.track, s.radius, s.axle end},
    {name="schweller", turn=-60, height=0.7, metres=3.2, fov=34, spot=function(s) return -s.track, 0.35, -0.5*s.axle end},
    {name="fluegel", turn=-145, height=1.75, metres=3.2, fov=34, spot=function(s) return 0, 0.62*s.height, s.halfLength-0.3 end},
    {name="diffusor", turn=-155, height=0.55, metres=2.6, fov=38, spot=function(s) return 0, 0.32, s.halfLength end},
    {name="lippe", turn=-28, height=0.6, metres=2.6, fov=38, spot=function(s) return 0, 0.3, -s.halfLength end},
}
local tuned = {paint=24, accent=55, rim=5, spoiler=4, kit=1, strut=1}
if finish:find("=") then
    tuned = {}
    for key, value in finish:gmatch("(%w+)=(%d+)") do tuned[key] = tonumber(value) end
end

local world = require("engine.world").new(Game.layout)
local fleet = Fleet.new(world)
fleet.list = {}
world.vehicles = fleet
os.ensureDirectory(folder)
window.open(1280, 720, "Wagenschau", true)
window.limit(0)
local scene = Scene.new(world, setmetatable({}, {__index=require("games.linden.client")}), require("engine.client.fonts").new())
local values = Options.read()
require("games.linden.settings.presets").apply(values, ultra)
scene:configure(Options.graphics(values))
world.environment = Game.environment.preview(hour, 12, {0.2, 0, 0.035, 0})

local time = 0
local function look(car, view, frames)
    local player = {id=0, x=apron.x+5, z=apron.z+5}
    local angle, far = math.rad(view.turn), view.metres or view.reach*car.spec.halfLength
    local u, middle, w = 0, 0.43*(car.spec.height or 1.5), 0
    if view.spot then u, middle, w = view.spot(car.spec) end
    local x, z = Chassis.point(car, u+math.sin(angle)*far, w-math.cos(angle)*far)
    local tx, tz = Chassis.point(car, u, w)
    local camera = {eye={x=x,y=car.y+view.height,z=z}, target={x=tx,y=car.y+middle,z=tz}, yaw=math.atan2(tx-x, z-tz)}
    scene.graphics.fov = view.fov
    for _ = 1, frames do
        time = time + 1/30
        scene:render(player, {}, camera, time)
        window.finish()
    end
    scene:render(player, {}, camera, time)
    assert(window.screenshot(("%s/%02d-%s-%s.png"):format(folder, car.kind, finish, view.name)))
    window.finish()
end

local function show(kind)
    local car = fleet:add(1, kind, {x=apron.x, z=apron.z}, apron.yaw)
    if finish ~= "stock" and not car.spec.cycle then
        local fit = Tuning.decode(car.spec, Tuning.stock)
        for key, value in pairs(tuned) do
            if Tuning.takes(car.spec, key) then fit[key] = value end
        end
        Tuning.apply(car, Tuning.encode(fit))
    end
    if fleet.meshes then fleet.meshes.plates = nil end
    scene:update({id=0,x=apron.x,z=apron.z}, {}, time, true)
    local frames = 30
    for _, view in ipairs(views) do
        if ("," .. chosen .. ","):find("," .. view.name .. ",", 1, true) then
            look(car, view, frames)
            frames = 8
        end
    end
    print("PASS " .. kind .. " " .. car.spec.name)
    io.flush()
end

for kind in ipairs(models) do
    if kinds == "all" or ("," .. kinds .. ","):find("," .. kind .. ",", 1, true) then show(kind) end
end
