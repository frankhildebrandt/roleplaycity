local Game = require("games.linden")
local Scene = require("engine.client.scene")
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
local p = Game.spawn(1, "Gast")
local actors = {p}
p.state.look = require("games.linden.editor.templates").codes[5]
window.open(1280, 800, "Lindenholm · Stadtspaziergang", true)
window.limit(0)
assert(not window.visible())
local style = setmetatable({}, {__index = require("games.linden.client")})
local scene = Scene.new(world, style, require("engine.client.fonts").new())

-- Use the same eye and aim points for each weather state. Keep the walker behind the lens.
local time = 0
local function shot(name, x, z, tx, tz, y, h, fov)
    time = time + 1
    local yaw = math.atan2(tx-x, z-tz)
    local camera = {
        eye = {x=x, y=world:height(x, z)+(h or 1.68), z=z},
        target = {x=tx, y=world:height(tx, tz)+y, z=tz}, yaw=yaw,
    }
    style.fov = fov or 68
    p.x, p.z = x-1.6*math.sin(yaw), z+1.6*math.cos(yaw)
    scene:update(p, actors, time, true)
    scene:render(p, actors, camera, time)
    assert(window.screenshot("build/viertel-"..name..".png"))
    window.finish()
end

local function street(suffix)
    shot("nordwall"..suffix, -165,-184, -158,-197, 3)
    shot("ring"..suffix, -108,193, -108,128, 1.65)
    shot("kai"..suffix, -160,12, -137,14, 0.6)
    shot("markt"..suffix, -4,-52, -12,-121, 3.4)
    shot("westhafen"..suffix, -3582,-694, -3510,-703, 1.5)
    shot("faehre"..suffix, 426,3574, 443,3590, 2.5)
    shot("promenade"..suffix, 3193,-2036, 3202,-2028, 3)
end

world.environment = Game.environment.preview(14)
shot("wellenbrecher", 3196.8, -2095.4, 3192.7, -2099, 0.84, 1.66, 56)
shot("korb", 3204.45, -2095.3, 3208.8, -2098.9, 0.64, 1.75, 52)
shot("strandgasse", 3190, -2094.1, 3188.4, -2104, 0.95, 2.4, 73)
if arg[3] == "cycles" then return end
street("")
shot("ecke", -108.4,-100, -111.5,-103.7, 0)
shot("gosse", -110.1,-74, -115.5,-78.8, 0)
shot("speicher", 473,3470, 320,3470, 1.7)
shot("muehle", 621,-1542, 637,-1529, 2.1)
shot("marsch", 864,1606, 841,1572, 1.8)
shot("wald", -2899,-2704, -2912,-2718, 2.8)
shot("osttor", 159,-43, 185,-42, 3.94)
shot("stadt", 44,-46, 25,-160, 0, 73, 80)
shot("hof", -160,173, -127,179, 3)
shot("lager", 356.48,3541.73, 353,3538.46, 2.42, 1.79, 64)
shot("blech", 385.4,3501.52, 388.67,3505, 2.42, 1.79, 64)
shot("pass", -952,-4031, -946,-4040, 1.66)
shot("forst", -2803,-2687, -2812,-2697, 1.9)
world.environment = Game.environment.preview(13, 13, {0.91,0.72,0.13,0.88})
street("-regen")
world.environment = Game.environment.preview(23, 13, {0.32,0,0.12,0.09})
street("-nacht")
print("PASS", time, "street and aerial views including rain and night")
