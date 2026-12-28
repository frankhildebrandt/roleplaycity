local Look = require("games.linden.character.look")
local Motion = require("games.linden.character.motion")
local Ragdoll = require("games.linden.character.ragdoll")
local sole = require("games.linden.character.animation.soles")
local Levels = require("games.linden.levels")
local World = require("engine.world")
local yaw = 0.73
local s, c = math.sin(yaw), math.cos(yaw)

-- Measure the final skinning matrices in world space, including the visual root displacement.
local function point(a, name)
    local m, pose = a.motion, a.pose
    local x, y, z = pose:point(name, pose:pivot(name))
    local u, v = m.scale*math.cos(m.yaw), m.scale*math.sin(m.yaw)
    return m.x + u*x + v*z, m.ground + m.offset + m.scale*y, m.z + u*z - v*x
end

-- Give each run an independent skeleton, gait and clock.
local function actor(model, body, height, layer, cut)
    local pose, look = model:pose(), Look.neutral()
    look.body, look.height = body, height
    if cut then look.shoeCut, look.shoes = cut, 4 end
    local player = {id = 1, x = 0, z = 0, yaw = yaw, speed = 0,
                    state = {look = Look.encode(look), wave = 0, ragdoll = true}}
    return {player = player, pose = pose, layer = layer, motion = Motion.new(pose, body, height, nil, sole(body, cut)),
            ragdoll = Ragdoll.new(pose, look)}
end

-- Keep the same order as Avatar:animate, with no window or renderer required.
local function frame(a, time, ground)
    local m, p = a.motion, a.player
    m:apply(p, time, nil, a.layer)
    m.ground = ground or (a.layer and a.layer:height(p.x, p.z) or 0)
    a.ragdoll:apply(p, time, m, a.layer)
    local _, hip = point(a, "pelvis")
    local x, head, z = point(a, "head")
    return hip, head, x*s + z*c
end

-- Verify joint stops throughout the fall, including the first contact with the floor.
local function knees(a)
    for _, name in ipairs({"calf_l", "calf_r"}) do
        local x, y, z, w = a.pose:orientation(name)
        local angle = 2*math.atan2(w < 0 and -x or x, math.abs(w))
        assert(y*y + z*z < 1e-8 and angle >= -2 and angle <= 0.10, "Knee left its hinge")
        local _, h = point(a, name)
        assert(h > 0.04, "Knee penetrated the floor")
    end
end

-- A restarted fall must inherit the displayed pose, even halfway through getting up.
local function recovery(a)
    local p, m = a.player, a.motion
    p.state.ragdoll = nil
    local _, before = frame(a, 4)
    for i = 1, 21 do
        local _, head = frame(a, 4 + i/60)
        assert(math.abs(head - before) < 0.10, "Discontinuous rise")
        before = head
    end
    p.state.ragdoll = true
    local _, resumed = frame(a, 4.36)
    assert(math.abs(before - resumed) < 0.04, "Restart jumped back to standing")
    for i = 1, 60 do frame(a, 4.36 + i/60) end
    p.state.ragdoll = false
    for i = 1, 66 do frame(a, 5.36 + i/60) end
    assert(not a.ragdoll.rig and m.x == p.x and m.z == p.z and m.yaw == p.yaw)
    local _, upright = point(a, "head")
    assert(upright > 1.35, "Failed to return to Motion")
    a.pose:rotate("pelvis", 0.37, 0, 0)
    local x = a.pose:orientation("pelvis")
    assert(math.abs(x - math.sin(0.37/2)) < 1e-6, "Overlay outlived recovery")
    a.ragdoll:apply(p, 8, m)
    assert(x == a.pose:orientation("pelvis"), "Inactive ragdoll changed the pose")
end

-- Match the server's frozen root while the client falls under gravity at two frame rates.
local function fall(model, body, height)
    local slow, fast = actor(model, body, height), actor(model, body, height)
    local hit = actor(model, body, height)
    hit.player.state.impact = 10
    frame(hit, 0)
    local impact = frame(hit, 0.1)
    for i = 0, 480 do
        local hip, head, back = frame(fast, i/120)
        if i > 0 then knees(fast) end
        if i == 12 then assert(hip > impact + 0.20, "Impact speed ignored") end
        if i == 66 then assert(hip < 0.28 and head > hip + 0.16, "Shoulders must follow the hips") end
        if i % 4 == 0 then
            local h, y, z = frame(slow, i/120)
            assert(math.abs(y-head) + math.abs(h-hip) + math.abs(z-back) < 0.001, "Frame rate changed fall")
        end
        if i == 480 then
            assert(hip > 0.09 and hip < 0.24 and head > 0.04 and head < 0.30 and back > 0.5)
            assert(fast.ragdoll.rig.sleeping, "Settled body still simulating")
        end
    end
    assert(fast.player.x == 0 and fast.player.z == 0 and fast.player.yaw == yaw)
    recovery(fast)
end

-- A fallen shoe keeps its arch when the toes relax and regains both contacts after the rise.
local function heels(model, body, cut)
    local a = actor(model, body, 5, nil, cut)
    local m = a.motion
    for i = 0, 250 do
        a.player.state.ragdoll = i < 180
        frame(a, i/60)
        for j, leg in ipairs(m.gait.legs) do
            local x, _, _, w = a.pose:orientation(leg.ball)
            assert(math.abs(2*math.atan2(x, w) - m.gait.arch) < 1e-5, "Folded shoe")
            local _, back, _, _, front = m.gait.feet[j]:contacts(a.pose, leg)
            local low = m.offset + math.min(back, front)*m.scale
            assert(low > -0.001, "Shoe through floor")
            if i == 250 then assert(math.abs(low) < 0.0001 and math.abs(back - front) < 0.0001) end
        end
    end
end

-- A fall that begins above a floor must accelerate independently of the server's frozen root.
local function gravity(model, body)
    local layer = World.new({size = 8, extent = 2, generate = function() end})
    local a = actor(model, body, 5, layer)
    local y = frame(a, 0, 2)
    local drop = y - frame(a, 0.1, 2)
    local total = y - frame(a, 0.2, 2)
    assert(drop > 0.03 and drop < 0.07 and total > 3*drop and total < 5*drop, "Missing gravity")
end

-- A rotated wall stops the head. An open door permits the fall, and a low step catches it.
local function obstacle(model, body, step, open)
    local depth = step and 1.6 or 0.48
    local box = {id = "leaf", x = s*depth, z = c*depth, cos = c, sin = s,
                 w = 6, d = step and 2.2 or 0.13, h = step and 0.23 or 3}
    local layer = World.new({size = 8, extent = 2, generate = function(cell) cell.solids = {box} end})
    layer.open.leaf = open
    local a = actor(model, body, 5, layer)
    local head, back
    for i = 0, 180 do
        local _, y, z = frame(a, i/60)
        head, back = y, z
        if not step and not open then assert(back < 0.415, "Head passed through wall") end
    end
    if open then assert(back > 0.5 and head < 0.28) end
    if step then assert(back > 0.5 and head > 0.26, "Missed stair tread") end
end

-- A forward stride may already straddle a thin wall when physics takes over.
local function sprint(model, body)
    local box = {x = s*0.36, z = c*0.36, cos = c, sin = s, w = 6, d = 0.10, h = 3}
    local layer = World.new({size = 8, extent = 2, generate = function(cell) cell.solids = {box} end})
    local a = actor(model, body, 2, layer)
    a.player.id, a.player.yaw, a.player.speed = 2, yaw + math.pi, 5.8
    a.motion.gait.phase = 2/7
    a.player.state.impact = 14
    for i = 0, 120 do
        frame(a, i/60)
        for _, name in ipairs({"ball_l", "ball_r", "calf_l", "calf_r"}) do
            local x, _, z = point(a, name)
            assert(x*s + z*c < 0.31, "Leg crossed thin wall")
        end
    end
end

-- At the centre rail, the other flight's walking surface may be a whole storey higher.
local function landing(model)
    local layer = Levels.view(World.new(require("games.linden.layout")), 3)
    for _, site in ipairs(require("games.linden.island.buildings")) do
        if site.kind == "lookout" then
            local a = actor(model, 1, 5, layer)
            a.player.x, a.player.z, a.player.yaw = site.x + site.facing*0.73, site.z - site.facing*1.6, 0
            for i = 0, 180 do
                local hip = frame(a, i/60)
                assert(math.abs(hip - a.motion.ground) < 1.6, "Jumped to another storey")
            end
            return
        end
    end
    error("Missing lookout")
end

for body, name in ipairs({"male", "female"}) do
    local model = Rig.new("assets/characters/" .. name .. ".glb")
    gravity(model, body)
    fall(model, body, 1)
    fall(model, body, 9)
    heels(model, body, 29)
    heels(model, body, 46)
    obstacle(model, body, false, false)
    obstacle(model, body, false, true)
    obstacle(model, body, true, false)
    sprint(model, body)
    if body == 1 then landing(model) end
end
