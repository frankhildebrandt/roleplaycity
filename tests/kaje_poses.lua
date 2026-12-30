local Figure = require("tests.animation_figure")
local Emotes = require("games.linden.character.animation.emotes")
local Walks = require("games.linden.character.animation.walks")
local Look = require("games.linden.character.look")
local Ragdoll = require("games.linden.character.ragdoll")
local Rest = require("games.linden.rest.pose")
local Swim = require("games.linden.diving.pose")
local Plan = require("games.linden.walkways.plan")
local cycles = require("games.linden.vehicles.cycles")
local ride = require("games.linden.vehicles.rider")
local drive = require("games.linden.vehicles.pose")
local Seating = require("games.linden.vehicles.seating")
local sole = require("games.linden.character.animation.soles")
local world = require("engine.world").new(require("games.linden").layout)

local joints = {"pelvis", "spine_01", "spine_02", "spine_03", "thigh_l", "thigh_r", "calf_l", "calf_r",
                "foot_l", "foot_r", "ball_l", "ball_r"}
print(table.concat(joints, " "))

-- Read all twelve skinning matrices in the rig's local coordinates, including secondary poses.
local function sample(f)
    local pose = f.pose
    io.write(f.body, " ", f.cut)
    for _, joint in ipairs(joints) do
        local x, y, z = pose:point(joint, 0, 0, 0)
        local function row(a, b, c)
            local u, v, w = pose:point(joint, a, b, c)
            io.write((" %.8f %.8f %.8f"):format(u-x, v-y, w-z))
        end
        row(1, 0, 0)
        row(0, 1, 0)
        row(0, 0, 1)
        io.write((" %.8f %.8f %.8f"):format(x, y, z))
    end
    io.write("\n")
end

local function locomotion(actor)
    for walk in ipairs(Walks) do
        local f = actor({walk = walk}):run(3)
        sample(f)
        for _, speed in ipairs({1.55, 3.25, 5.8, 7.6}) do
            f.player.speed = speed
            f:run(1)
            local period = f.motion.gait.length * f.motion.scale / speed
            for _ = 1, 8 do
                f:step(period / 8)
                sample(f)
            end
        end
    end
    for id in ipairs(Emotes) do
        local f = actor({emote = id, wave = 2})
        for _ = 1, 4 do sample(f:run(0.45)) end
    end
    for device = 1, 3 do sample(actor({device = device}):run(1)) end
    local carrier = actor({carry = 1})
    carrier.player.speed = 1.55
    sample(carrier:run(1))
    local f = actor({}):run(0.25)
    f.player.state.sitting = true
    for _ = 1, 8 do sample(f:run(0.10)) end
end

local function obstacles(actor)
    local f = actor({})
    f.player.speed = 3.25
    f:run(1)
    for frame = 1, 72 do
        local t = frame / 60
        f.player.lift = math.max(0, 3.8*t - 4.905*t*t)
        f:step(1/60)
        if frame % 4 == 0 then sample(f) end
    end
    local site = Plan.sites[1]
    f = actor({climb = site.id, grip = 1})
    f.player.x, f.player.z = Plan.point(site, 0, Plan.anchor)
    f.player.yaw = site.yaw
    for i = 0, 16 do
        f.player.lift = Plan.pitch * (2 + i/8)
        f.player.state.lift = f.player.lift
        f:apply(1/60)
        sample(f)
    end
end

local function travel(actor)
    for _, depth in ipairs({0.15, 2.5}) do
        local f = actor({depth = depth, stroke = 1})
        f.player.speed = 1.26
        for i = 1, 90 do
            f:step(1/60)
            f.motion.ground = 0
            Swim.apply(f.motion, f.player, f.time)
            if i % 6 == 0 then sample(f) end
        end
    end
    local driver = actor({sitting = true, car = 1})
    driver:apply(1)
    drive(nil, {x = 0, y = 0, z = 0, yaw = 0, steer = 0.2, suspension = {pitch = 0.12, roll = -0.07}}, driver.motion,
          Seating.of()[1], true)
    sample(driver)
    for _, spec in ipairs({cycles.bike, cycles.scooter, cycles.moped, cycles.motorbike}) do
        local f = actor({sitting = true, car = 1})
        for i = 0, 7 do
            local a = i * math.pi / 4
            local car = {x = 0, y = 0, z = 0, yaw = 0, steer = 0.62*math.sin(a), crank = -a}
            f:apply(1/60)
            ride(nil, car, f.motion, spec, 0.16*math.cos(a), -0.38*math.sin(a))
            sample(f)
        end
    end
end

local function rest(actor, look)
    local f = actor({})
    local fall = Ragdoll.new(f.pose, look)
    for i = 1, 144 do
        f.player.state.ragdoll = i <= 84
        f:apply(1/60)
        f.motion.ground = 0
        fall:apply(f.player, f.time, f.motion)
        if i % 8 == 0 then sample(f) end
    end
    for _, bed in ipairs({1, 2, 5}) do
        f = actor({bed = bed})
        f:apply(1)
        f.motion.ground = 0
        Rest.new():apply(f.player, f.time, f.motion, world)
        sample(f)
    end
end

for body = 1, 2 do
    for _, cut in ipairs({1, 158, 159, 160, 161, 162, 163, 164}) do
        local look = Look.neutral()
        look.body, look.shoeCut, look.shoes = body, cut, 4
        if cut == 163 then look.skirt, look.trousers = 24, 8 end
        local function actor(state)
            state.look = Look.encode(look)
            local f = Figure.new(body, state, nil, look.height, cut > 1 and sole(body, cut) or nil, look)
            f.cut = cut
            return f
        end
        locomotion(actor)
        obstacles(actor)
        travel(actor)
        rest(actor, look)
    end
end
