-- Two dressed people in cuffs who faint, lie on the ground and get up again. Look at the hands, the rings and the chain.
local Avatar = require("games.linden.avatar")
local Templates = require("games.linden.editor.templates")
local World = require("engine.world")

window.open(1200, 560, "Fallen in cuffs", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
renderer:atmosphere(-0.7, 1, -0.45, 0, 0, 0, 0, 0)
renderer:sight(100)
local world = World.new({size = 8, extent = 1, generate = function() end})
local floor = Geometry.new()
floor:box(0, -0.05, 0, 20, 0.1, 20, 0xbed0c5)
floor:upload()

local codes = {Templates.codes[5], Templates.codes[2]}
-- Seconds of each picture, with the eye (x, y, z). A view with a person looks closely at their hands from there.
local views = {
    {"closing", 4.5, 0, 3.6, -1.4}, {"floor", 9.5, 0, 3.6, -1.4}, {"side", 9.5, 0, 0.9, 3.0}, {"front", 9.5, 0, 0.9, -3.0},
    {"hands-1", 9.5, -0.5, 1.0, 0.6, 1}, {"hands-2", 9.5, 0.5, 1.0, 0.6, 2},
    {"rise", 10.25, 0, 1.7, -3.2}, {"rising", 10.5, 0, 1.7, 3.2}, {"stand", 11.3, 0, 1.7, 3.2},
}

-- The place of the left wrist in the world.
local function hands(avatar)
    local m, pose = avatar.motion, avatar.pose
    local x, y, z = pose:point("hand_l", pose:pivot("hand_l"))
    local c, s = math.cos(m.yaw) * m.scale, math.sin(m.yaw) * m.scale
    return m.x + x*c + z*s, m.ground + m.offset + y*m.scale, m.z + z*c - x*s
end

-- The cuffs close at the second "closed". The id decides to which side somebody falls.
local function scene(cuffs, closed, id)
    local people = {}
    for i, code in ipairs(codes) do
        people[i] = {avatar = Avatar.new(), player = {id = id, x = i == 1 and -0.9 or 0.9, z = 0, yaw = 0, speed = 0,
                     state = {look = code, wave = 0}}}
    end
    local function draw(time)
        for _, one in ipairs(people) do one.avatar:draw(renderer, one.player, time) end
    end
    local next = 1
    for frame = -60, 680 do
        local time = frame / 60
        for _, one in ipairs(people) do
            one.player.state.cuffs = time >= closed and cuffs or nil
            one.player.state.ragdoll = time >= 0 and time < 10 or nil
            one.avatar:animate(one.player, time, nil, world)
        end
        while views[next] and time >= views[next][2] do
            local name, _, x, y, z, who = unpack(views[next])
            local a, b, c, angle = 0, time > 10 and 0.7 or 0.1, 0, 46
            if who then
                a, b, c = hands(people[who].avatar)
                x, y, z, angle = a + x, b + y, c + z, 40
            end
            window.begin()
            renderer:beginShadow(0, 0, -0.7, 1, -0.45, 5, 0.7, 5)
            draw(time)
            renderer:endShadow()
            renderer:begin(x, y, z, a, b, c, angle, 0x659bc6, 0xdaddda, time, 90)
            renderer:draw(floor, 0, 0, 0, 0, 0, 0)
            draw(time)
            renderer:finish()
            assert(window.screenshot(("build/ohnmacht-%s-%s-%d-%s.png"):format(
                cuffs == 1 and "vorne" or "hinten", closed < 0 and "vorher" or "boden", id, name)))
            window.finish()
            next = next + 1
        end
    end
end

for cuffs = 1, 2 do
    for _, closed in ipairs({-1, 4}) do
        for _, id in ipairs({1, 6}) do scene(cuffs, closed, id) end
    end
end
print("PASS fallen in cuffs")
