local Avatar = require("games.linden.avatar")
local Templates = require("games.linden.editor.templates")
local World = require("engine.world")
local shader = require("engine.client.shader")

window.open(960, 600, "Ragdoll test", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, shader("world.vs"), shader("world.fs"))
-- Build both the colliders and their visible geometry from the same dimensions.
local function scene(boxes)
    local world = World.new({size = 8, extent = 1, generate = function(cell) cell.solids = boxes end})
    local floor = Geometry.new()
    floor:box(0, -0.05, 0, 20, 0.1, 20, 0xbed0c5)
    for _, box in ipairs(boxes) do
        floor:box(box.x, box.h/2, box.z, box.w, box.h, box.d, 0x778490)
    end
    floor:upload()
    return world, floor
end

local world, floor = scene({})
renderer:atmosphere(-0.7, 1, -0.45, 0, 0, 0, 0, 0)
renderer:sight(100)

local players, avatars = {}, {}
for id, code in ipairs({Templates.codes[5], Templates.codes[2]}) do
    players[id] = {id = id, x = id == 1 and -0.86 or 0.86, z = 0, yaw = 0, speed = 0,
                   state = {look = code, wave = 0}}
    avatars[id] = Avatar.new()
end

-- Submit complete outfits through the normal Avatar path.
local function draw(time)
    for i, avatar in ipairs(avatars) do avatar:draw(renderer, players[i], time) end
end

-- Draw the same dressed meshes and joint matrices in the shadow and colour passes.
local function capture(name, time, x, y, z, height, centre)
    renderer:beginShadow(0, 0, -0.7, 1, -0.45, 5, 0.7, 5)
    draw(time)
    renderer:endShadow()
    window.begin()
    renderer:begin(x, y, z, 0, height, centre or 0.25, 38, 0x659bc6, 0xdaddda, time, 90)
    renderer:draw(floor, 0, 0, 0, 0, 0, 0)
    draw(time)
    renderer:finish()
    assert(window.screenshot("build/ragdoll-" .. name .. ".png"))
    window.finish()
end

for frame = 0, 305 do
    local time = frame/60
    for i, player in ipairs(players) do
        player.state.ragdoll = frame >= 1 and frame < 240
        player.state.impact = i == 2 and 10 or nil
        local avatar = avatars[i]
        avatar:animate(player, time, nil, world)
        if frame == 0 then
            assert(avatar.look.body == i and avatar.look.trousers <= 7 and avatar.look.shoes <= 3)
        end
        local _, y = avatar.pose:point("head", avatar.pose:pivot("head"))
        local h = avatar.motion.offset + y*avatar.motion.scale
        if frame == 0 or frame == 305 then assert(h > 1.4, "Expected upright figure") end
        if frame == 225 then assert(h > 0.05 and h < 0.35, "Expected head near floor") end
    end
    if frame == 0 then capture("stand", time, 0, 1.5, -3.52, 0.94) end
    if frame == 22 then capture("fall", time, 0.36, 2.6, -2.93, 0.58) end
    if frame == 225 then
        capture("floor", time, 0.02, 3.95, -0.47, 0.18)
        capture("side", time, 2.95, 1.26, 2.03, 0.27, 0.08)
    end
    if frame == 266 then capture("rise", time, 0.16, 1.9, -2.84, 0.66) end
    if frame == 305 then capture("restored", time, 0, 1.5, -3.52, 0.94) end
end

local wall = {x = -1.05, z = 0.56, w = 2.1, d = 0.18, h = 1.2}
local step = {x = 1.05, z = 0.96, w = 2.1, d = 0.92, h = 0.23}
world, floor = scene({wall, step})
for frame = 306, 486 do
    for i, player in ipairs(players) do
        player.state.ragdoll, player.state.impact = true, nil
        avatars[i]:animate(player, frame/60, nil, world)
    end
end
capture("obstacles", 486/60, 2.12, 2.48, -2.72, 0.54)

world, floor = scene({})
for frame = 487, 720 do
    for i, player in ipairs(players) do
        player.id = i*3
        player.state.ragdoll = frame >= 555
        avatars[i]:animate(player, frame/60, nil, world)
    end
    if frame == 584 then capture("brace", frame/60, -1.5, 1.55, -3.92, 0.42, -0.5) end
    if frame == 720 then capture("prone", frame/60, 0.10, 4.12, -1.08, 0.18, -0.57) end
end
print("PASS clothed ragdolls, shadow and colour passes")
