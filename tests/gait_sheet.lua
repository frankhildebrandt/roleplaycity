local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")

-- Lay out one full stride in equal parts of the cycle, one row per point of view.
-- Usage: check3d gait_sheet NAME [body=2 cut=29 shoes=4 speed=1.55 walk=1 phases=10 views=side,front,back size=1 course=0]
local options = {body = 2, cut = 29, shoes = 4, speed = 1.55, walk = 1, phases = 10, views = "side,front,back", height = 5, size = 1, course = 0}
local name = arg[3] or "gang"
for i = 4, #arg do
    local key, value = arg[i]:match("^(%w+)=(.+)$")
    assert(options[key], arg[i])
    options[key] = tonumber(value) or value
end
local angles, views = {side = -math.pi / 2, front = 0, back = math.pi, oblique = -0.8}, {}
for view in options.views:gmatch("%a+") do views[#views + 1] = assert(angles[view], view) end

assert(os.ensureDirectory("build"))
assert(os.ensureDirectory("build/gait"))
window.open(150 * options.size * options.phases, 330 * options.size * #views, "Schrittfolge", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

local function outfit()
    local look = Look.neutral()
    look.body, look.height, look.skin, look.hair = options.body, options.height, 3, options.body == 1 and 1 or 5
    look.top, look.topColor = options.body == 1 and 39 or 25, 2
    look.bottom, look.bottomColor = 40, 30
    look.socks, look.shoes, look.shoeCut, look.shoeColor, look.shoeAccent = 4, options.shoes, options.cut, 3, 38
    return Look.encode(look)
end

local code, step = outfit(), 1 / 120
local player = {id = 1, x = 0, z = 0, yaw = 0, speed = options.speed, distance = 0,
                state = {wave = 0, walk = options.walk, look = code}}
local avatar, time = Avatar.new(), 0

local function advance()
    time = time + step
    player.distance = player.distance + player.speed * step
    player.x = -math.sin(math.rad(options.course)) * player.distance
    player.z = -math.cos(math.rad(options.course)) * player.distance
    avatar:animate(player, time)
end

-- Walk on until the cycle passes the wanted moment.
local function reach(phase)
    local gait, before = avatar.motion.gait
    repeat
        before = gait.phase
        advance()
    until (phase - before) % 1 <= (gait.phase - before) % 1
end

local function drawing(row, column)
    local w, h = window.size()
    local width, height, motion = w / options.phases, h / #views, avatar.motion
    local x, y = (column - 0.5) * width, (row - 0.5) * height
    local kept = {motion.x, motion.z, motion.yaw}
    motion.x, motion.z, motion.yaw = 0, 0, views[row]
    overlay.clip(math.floor(x - width / 2), math.floor(y - height / 2), math.ceil(width), math.ceil(height))
    renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, 2.6, 0, 2)
    avatar:draw(renderer, player, time)
    renderer:endShadow()
    renderer:studio(4.6 * #views, 0.94, 26, x, y, true)
    avatar:draw(renderer, player, time)
    renderer:finish()
    overlay.unclip()
    motion.x, motion.z, motion.yaw = unpack(kept)
end

for _ = 1, 300 do advance() end
window.begin()
overlay.clear(0x6f8f8a)
for column = 1, options.phases do
    reach((column - 1) / options.phases)
    for row = 1, #views do drawing(row, column) end
end
assert(window.screenshot("build/gait/" .. name .. ".png"))
window.finish()
