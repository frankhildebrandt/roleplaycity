-- check3d wagenschau <folder> [kinds, for example 1,2,16] [stock|tuned] [hour]
-- Photographs each model on the open apron of Ironhook Field from the same five places, in the real scene on Ultra.
local Game = require("games.linden")
local Options = require("games.linden.settings.options")
local Scene = require("engine.client.scene")
local Chassis = require("games.linden.vehicles.chassis")
local Fleet = require("games.linden.vehicles")
local models = require("games.linden.vehicles.catalog")
local Tuning = require("games.linden.vehicles.tuning")
local folder, kinds, finish, hour = arg[3] or "build/wagenschau", arg[4] or "all", arg[5] or "stock", tonumber(arg[6] or 14)
local apron = {x=84, z=13255, yaw=0}
local ultra = 4

-- Every place looks at the middle of the car. The distance grows with its length.
local views = {
    {name="seite", turn=-90, height=1.25, reach=3.1, fov=27},
    {name="vorn", turn=-38, height=1.45, reach=3.0, fov=27},
    {name="hinten", turn=-142, height=1.6, reach=3.0, fov=27},
    {name="front", turn=0, height=1.1, reach=3.1, fov=22},
    {name="heck", turn=180, height=1.1, reach=3.1, fov=22},
}
local tuned = {paint=24, accent=55, rim=5, spoiler=4, kit=1, strut=1}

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
    local angle, far = math.rad(view.turn), view.reach*car.spec.halfLength
    local x, z = Chassis.point(car, math.sin(angle)*far, -math.cos(angle)*far)
    local middle = 0.43*(car.spec.height or 1.5)
    local camera = {eye={x=x,y=car.y+view.height,z=z}, target={x=car.x,y=car.y+middle,z=car.z},
                    yaw=math.atan2(car.x-x, z-car.z)}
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
    if finish == "tuned" and not car.spec.cycle then
        local fit = Tuning.decode(car.spec, Tuning.stock)
        for key, value in pairs(tuned) do fit[key] = value end
        Tuning.apply(car, Tuning.encode(fit))
    end
    scene:update({id=0,x=apron.x,z=apron.z}, {}, time, true)
    for i, view in ipairs(views) do look(car, view, i == 1 and 30 or 8) end
    print("PASS " .. kind .. " " .. car.spec.name)
    io.flush()
end

for kind in ipairs(models) do
    if kinds == "all" or ("," .. kinds .. ","):find("," .. kind .. ",", 1, true) then show(kind) end
end
