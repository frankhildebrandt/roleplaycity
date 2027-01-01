-- check3d wagenkosten [preset, 1 low to 4 ultra] [kinds, for example 1 or 1,3,16] [cars]
-- Measures what a full car park costs per frame on the apron of Ironhook Field. Frames with and without the cars take
-- turns every few frames, so other work on the machine hits both alike.
local Game = require("games.linden")
local Options = require("games.linden.settings.options")
local Scene = require("engine.client.scene")
local Fleet = require("games.linden.vehicles")
local preset, kinds, count = tonumber(arg[3] or 4), arg[4] or "1", tonumber(arg[5] or 32)
local apron, rowLength = {x=84, z=13255}, 8

local world = require("engine.world").new(Game.layout)
local fleet = Fleet.new(world)
fleet.list = {}
world.vehicles = fleet
window.open(1920, 1200, "Wagenkosten", true)
window.limit(0)
local scene = Scene.new(world, setmetatable({}, {__index=require("games.linden.client")}), require("engine.client.fonts").new())
local values = Options.read()
require("games.linden.settings.presets").apply(values, preset)
scene:configure(Options.graphics(values))
world.environment = Game.environment.preview(14, 12, {0.2, 0, 0.035, 0})

-- Rows of eight stand 5.5 m apart. The first row begins seven metres in front of the eye.
local function park()
    local models = {}
    for kind in kinds:gmatch("%d+") do models[#models+1] = tonumber(kind) end
    for i = 0, count-1 do
        local place = {x=apron.x+(i%rowLength-(rowLength-1)/2)*2.7, z=apron.z-7-math.floor(i/rowLength)*5.5}
        fleet:add(i+1, models[i%#models+1], place, 0)
    end
end

local player, time = {id=0, x=apron.x, z=apron.z}, 0
local eye = world:height(apron.x, apron.z)+1.68
local camera = {eye={x=apron.x,y=eye,z=apron.z}, target={x=apron.x,y=eye-0.08,z=apron.z-1}, yaw=0}
local function frame()
    local begin = clock.now()
    time = time+1/60
    scene:render(player, {}, camera, time)
    window.finish()
    assert(window.syncGPU())
    return (clock.now()-begin)*1000
end

local function median(samples)
    table.sort(samples)
    return samples[math.ceil(#samples/2)], samples[math.ceil(#samples/10)]
end

park()
local full, empty = fleet.list, {}
scene:update(player, {}, time, true)
for _ = 1, 60 do frame() end
scene:render(player, {}, camera, time)
assert(window.screenshot("build/wagenkosten.png"))
window.finish()
local samples = {[full]={}, [empty]={}}
for round = 1, 40 do
    fleet.list = round%2 == 0 and full or empty
    for i = 1, 16 do
        local spent = frame()
        if i > 4 then table.insert(samples[fleet.list], spent) end
    end
end
local with, best = median(samples[full])
local without, bare = median(samples[empty])
print(("WAGENKOSTEN preset %d, %d cars of %s: median %.2f ms, without %.2f, cars %.2f | best tenth %.2f, without %.2f, cars %.2f")
    :format(preset, count, kinds, with, without, with-without, best, bare, best-bare))
