local Game = require("games.linden")
local Style = require("games.linden.client")
local Actors = require("engine.client.actors")
local Templates = require("games.linden.editor.templates")
local sin, cos, floor = math.sin, math.cos, math.floor
local step, snapshot = 1 / 60, 3

-- Film a dressed figure on a real street in a hidden window. The server rules move it, and snapshots reach the
-- client 20 times a second. Usage: check3d gait NAME [key=value ...], pictures go to build/gait/NAME-000.png
local options = {
    view = "side", template = 3, walk = 1, keys = "walk", seconds = 1, rate = 20, lead = 2, wide = 360, high = 560,
    x = -108, z = 80, heading = 0, distance = 3.4, target = 0.92, rise = 0.10,
}
local name, state = arg[3] or "gang", {}
for i = 4, #arg do
    local key, value = arg[i]:match("^(%w+)=(.+)$")
    value = tonumber(value) or value
    if options[key] ~= nil then options[key] = value else state[key] = value end
end
local angles = {side = math.pi / 2, left = -math.pi / 2, back = 0, front = math.pi, oblique = 0.7}

assert(os.ensureDirectory("build"))
assert(os.ensureDirectory("build/gait"))
window.open(options.wide, options.high, "Gang", true)
window.limit(0)
window.minimum(200, 150)
window.resize(options.wide, options.high)
local world = require("engine.world").new(Game.layout)
if Game.prepare then Game.prepare(world, {}, Game.radius) end
local scene = require("engine.client.scene").new(world, Style, require("engine.client.fonts").new())
local actors, player = Actors.new(Style.snap), Game.spawn(1, "Local")
player.x, player.z, player.yaw, player.state.look = options.x, options.z, options.heading, Templates.codes[options.template]
player.state.walk = options.walk
for key, value in pairs(state) do player.state[key] = value end
world.environment = Style.preview

-- "keys" lists what is held, with a duration in seconds after each: "control:2,none:1,run".
local plan = {}
for keys, seconds in options.keys:gmatch("([%a+]+):?([%d%.]*)") do
    plan[#plan + 1] = {keys = keys, till = (plan[#plan] and plan[#plan].till or 0) + (tonumber(seconds) or 1e9)}
end

local function held(time)
    local keys = plan[#plan].keys
    for _, part in ipairs(plan) do
        if time < part.till then keys = part.keys break end
    end
    if keys:find("none") then return end
    local yaw = options.heading + (keys:find("back") and math.pi or keys:find("left") and math.pi / 2 or 0)
    return {x = -sin(yaw), z = -cos(yaw), run = keys:find("run") ~= nil, control = keys:find("control") ~= nil}
end

-- Look at the visible figure from a fixed angle to its first heading.
local camera = {pitch = 0}
function camera:place(motion)
    local angle, height = options.heading + angles[options.view], motion.ground + options.target
    self.eye = {x = motion.x + sin(angle) * options.distance, y = height + options.rise, z = motion.z + cos(angle) * options.distance}
    self.target, self.yaw = {x = motion.x, y = height, z = motion.z}, -angle
end

local sent, sentAt, tick, shot = {}, 0, 0, 0
local function advance(time)
    Game.step(world, player, held(time), step)
    if tick % snapshot == 0 then
        sent = {{id = 1, name = "Local", x = player.x, z = player.z, yaw = player.yaw, speed = player.speed, state = player.state}}
        sentAt = tick
    end
    tick = tick + 1
    actors:update(sent, step, sentAt)
    scene:update(actors.visible[1], actors.visible, time, tick == 1)
end

local function capture(time, path)
    camera:place(scene.avatars[1].motion)
    scene:render(actors.visible[1], actors.visible, camera, time)
    if path then assert(window.screenshot(path)) end
    window.finish()
end

for i = 1, floor((options.lead + options.seconds) / step + 0.5) do
    local time = i * step
    advance(time)
    if i == 1 then for _ = 1, 40 do capture(time) end end
    local due = (time - options.lead) * options.rate
    if due >= shot then
        capture(time, ("build/gait/%s-%03d.png"):format(name, shot))
        shot = shot + 1
    end
end
print(("PASS gait %s, %d pictures, %.2f m/s"):format(name, shot, player.speed))
