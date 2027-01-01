-- check3d rundgang <folder> [lindenholm|klint|all] [hours] [sky] [part of an id]
-- Looks around from every arrival point of both islands at eye height. Each picture is named id-hour-direction.
local Atlas = require("games.linden.island.atlas")
local Game = require("games.linden")
local Options = require("games.linden.settings.options")
local Scene = require("engine.client.scene")
local folder, island, hours, sky, pick = arg[3] or "build/rundgang", arg[4] or "all", arg[5] or "14", arg[6] or "sun", arg[7]
local skies = {sun={0.2,0,0.035,0}, clouds={0.86,0,0.13,0.08}, rain={1,1,0.44,1}}
local weather = assert(skies[sky], "Unknown sky: " .. sky)
local eyes, ultra = 1.68, 4

os.ensureDirectory(folder)
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
window.open(1280, 720, "Rundgang", true)
window.limit(0)
local scene = Scene.new(world, setmetatable({}, {__index=require("games.linden.client")}), require("engine.client.fonts").new())
local values = Options.read()
require("games.linden.settings.presets").apply(values, ultra)
scene:configure(Options.graphics(values))

local time = 0
local function camera(spot, yaw)
    local y = world:height(spot.x, spot.z) + eyes
    return {eye={x=spot.x,y=y,z=spot.z}, target={x=spot.x+math.sin(yaw),y=y+0.03,z=spot.z-math.cos(yaw)}, yaw=yaw}
end

local function look(spot, hour, direction, frames)
    local player = {id=0, x=spot.x, z=spot.z}
    local view = camera(spot, (spot.yaw or 0) + direction*math.pi/2)
    for _ = 1, frames do
        time = time + 1/30
        scene:render(player, {}, view, time)
        window.finish()
    end
    scene:render(player, {}, view, time)
    assert(window.screenshot(("%s/%s-%s-%d.png"):format(folder, spot.id, hour, direction)))
    window.finish()
end

local function visit(spot)
    for hour in hours:gmatch("[^,]+") do
        time = time + 10
        world.environment = Game.environment.preview(tonumber(hour), 12, weather)
        scene:update({id=0,x=spot.x,z=spot.z}, {}, time, true)
        for direction = 0, 3 do look(spot, hour, direction, direction == 0 and 60 or 20) end
    end
    print("PASS " .. spot.id)
    io.flush()
end

for _, place in ipairs(Atlas.islands) do
    if island == "all" or place.name:lower() == island then
        for _, group in ipairs(place.groups) do
            for _, spot in ipairs(group.targets) do
                if not pick or spot.id:find(pick, 1, true) then visit(spot) end
            end
        end
    end
end
