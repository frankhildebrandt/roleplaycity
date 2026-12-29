local Game = require("games.linden")
local Scene = require("engine.client.scene")
local world = require("engine.world").new(Game.layout)
local style = setmetatable({}, {__index = require("games.linden.client")})
local output = arg[3] or "build/klint"
assert(os.ensureDirectory(output))
window.open(1536, 864, "Klint", true)
window.limit(0)
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local time = 0

local function view(name,x,y,z,tx,ty,tz,fov,hour)
    local camera = {eye={x=x,y=y,z=z}, target={x=tx,y=ty,z=tz}, yaw=math.atan2(tx-x,z-tz), overview=true}
    local focus = {id=0, x=x, z=z}
    time, style.fov = time+1, fov
    world.environment = Game.environment.preview(hour, 0, {0.64,0,0.07,0.56})
    scene:update(focus, {}, time, true)
    scene:render(focus, {}, camera, time)
    assert(window.screenshot(output.."/"..name..".png"))
    window.finish()
    print(name)
end

view("zinnenkap", 825,104,12634, 385,56,12266, 43,16.7)
view("westarm", -42,45,11624, 131,18,11942, 59,16)
view("schiefer", -205,1.8,11780, -118,6,11770, 61,17)
view("chain", -62,2.9,11781, 42,12,11786, 62,17.4)
view("ravenmere", 408,7,11839, 408,17,12188, 52,17.4)
view("court", 430,2,12080, 440,2.7,12105, 64,15)
view("slate", -215,1.68,11790, -156,4.9,11801, 58,18.3)
view("dusk", 409,2,12305, 407,12,12374, 64,18.6)
view("ashbank", 989,2.1,11873, 1010,7,11907, 68,16.3)
view("freight", -470,33,11831, -304,15,11965, 57,17.1)
view("union", -238,1.9,11785, -244,2.4,11795, 64,18.3)
view("night", 825,104,12634, 385,56,12266, 43,19.5)
view("east", 830,13,11808, 807,4,11880, 66,17.7)
view("arch", 23,16,12281, 23,5,12168, 61,17.7)
view("mist", 389,4,11510, 410,1,11495, 54,17.7)
