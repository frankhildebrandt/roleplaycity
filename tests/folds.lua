-- Cloth gathers in the crook of a bent joint. It lies flat outside of it, on straight limbs and in the distance. Skin,
-- hair, shoes and jewellery keep their shape, and folds grow without a jump while a joint bends.
local folds = require("games.linden.character.folds")
local shader = require("engine.client.shader")
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Picture = require("tests.picture")

for _, name in ipairs({"skin", "hair1", "shoes1", "gloves1", "swimwear", "top98", "bottom110"}) do
    assert(not folds(name), name .. " must keep its shape")
end
local shirtDepth, shirtWidth = folds("top1")
for _, name in ipairs({"top162", "openCoat1", "bottom12"}) do
    local depth, width = folds(name)
    assert(depth > shirtDepth and width > shirtWidth, name .. " needs coarser folds than a shirt")
end
local leatherDepth, leatherWidth = folds("openCoat24")
assert(leatherDepth / leatherWidth < 0.4 * shirtDepth / shirtWidth, "Leather hardly gives")

window.open(400, 400, "Folds test", true)
require("tests.render_scenes").resize(400, 400)
if not window.backend then
    print("SKIP folds | the reference renderer keeps cloth smooth")
    return
end
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
local sun = {0.8, 0.7, -0.5}

local function figure(values)
    local look = Look.neutral()
    look.outfit, look.trousers, look.hair = 8, 8, 3
    for name, value in pairs(values) do look[name] = value end
    return {avatar = Avatar.new(), player = {id = 1, x = 0, z = 0, yaw = 0, speed = 0, distance = 0, state = {}},
            look = Look.encode(look)}
end

-- Where a joint is in the world, and the way from there to another one.
local function place(avatar, joint)
    local motion = avatar.motion
    local x, y, z = avatar.pose:point(joint, avatar.pose:pivot(joint))
    return {x * motion.scale, motion.ground + motion.offset + y * motion.scale, z * motion.scale}
end

local function towards(from, to)
    local x, y, z = to[1] - from[1], to[2] - from[2], to[3] - from[3]
    local length = math.sqrt(x * x + y * y + z * z)
    return {x / length, y / length, z / length}
end

-- The way out of the crook of a joint, between its two neighbours, or out of its back.
local function facing(avatar, limb, side)
    local at = place(avatar, limb[2])
    local a, b = towards(at, place(avatar, limb[1])), towards(at, place(avatar, limb[3]))
    return towards({0, 0, 0}, {side * (a[1] + b[1]), side * (a[2] + b[2]), side * (a[3] + b[3])})
end

-- Look at a joint from the crook, from its back or from a fixed direction.
local function shot(guest, on, limb, side, away)
    local avatar, player = guest.avatar, guest.player
    local at = place(avatar, limb[2])
    local view = type(side) == "table" and side or facing(avatar, limb, side)
    renderer:film({hdr = true, polish = true, folds = on})
    renderer:atmosphere(sun[1], sun[2], sun[3], 0, 0, 0, 0, 0)
    window.begin()
    renderer:beginLayer(0, 0, 1, 0, sun[1], sun[2], sun[3], 7)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(at[1] + away * view[1], at[2] + away * view[2], at[3] + away * view[3], at[1], at[2], at[3],
                   math.deg(2 * math.atan(0.12 / away)), 0x9fb4c4, 0xd8d8d0, 0, 7000)
    avatar:draw(renderer, player, 1)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Mean change of a colour value by the folds in the middle of the picture.
local function change(guest, limb, side, away)
    local flat, folded = shot(guest, false, limb, side, away or 0.7), shot(guest, true, limb, side, away or 0.7)
    local sum, count = 0, 0
    for y = math.floor(0.2 * flat.height), math.floor(0.8 * flat.height), 2 do
        for x = math.floor(0.2 * flat.width), math.floor(0.8 * flat.width), 2 do
            local at = 4 * (y * flat.width + x) + 2
            sum, count = sum + math.abs(flat.pixels:byte(at) - folded.pixels:byte(at)), count + 1
        end
    end
    return sum / count
end

local function strike(guest, state)
    state.wave, state.look = state.wave or 0, guest.look
    guest.player.state = state
    guest.avatar:animate(guest.player, 1)
    return guest
end

local arm, leg = {"upperarm_l", "lowerarm_l", "hand_l"}, {"thigh_l", "calf_l", "foot_l"}
local crook, back = 1, -1
local shirt = figure({top = 86, topColor = 26, bottom = 26, bottomColor = 27})
local leather = figure({top = 20, topColor = 26, coat = 24, coatColor = 26, bottom = 27, bottomColor = 26})
local jacket = figure({top = 20, topColor = 26, coat = 135, coatColor = 26, bottom = 27, bottomColor = 26})
local tee = figure({outfit = 4, trousers = 4})
local function report(name, value) print(("folds %-14s %.3f"):format(name, value)) return value end

local function degrees(avatar, limb)
    local at = place(avatar, limb[2])
    local a, b = towards(place(avatar, limb[1]), at), towards(at, place(avatar, limb[3]))
    return math.deg(math.acos(math.min(1, a[1] * b[1] + a[2] * b[2] + a[3] * b[3])))
end

-- The largest change of the folds from one frame of a movement to the next, beyond what the turn of the joint
-- explains. A share of the strongest folds.
local function jump(guest, limb, view, frames, move)
    local angle, last, largest, high
    for frame = 1, frames do
        move(guest.player, frame / 60)
        guest.avatar:animate(guest.player, 1 + frame / 60)
        local now, turned = change(guest, limb, view), degrees(guest.avatar, limb)
        if last then largest = math.max(largest or 0, math.abs(now - last) - 0.2 * math.abs(turned - angle)) end
        angle, last, high = turned, now, math.max(high or 0, now)
    end
    assert(high > 1, "The movement makes no folds")
    return largest / high
end

strike(shirt, {wave = 1.1})
local bent = report("elbow", change(shirt, arm, crook))
assert(bent > 1.2, "A bent elbow gathers no cloth")
assert(report("elbow outside", change(shirt, arm, back)) < 0.6 * bent, "The outside of the elbow is not taut")
assert(report("elbow far", change(shirt, arm, crook, 15)) < 0.01, "Folds reach too far away")
assert(report("skin", change(strike(tee, {wave = 1.1}), arm, crook)) < 0.1, "Skin folds")
local suit = report("suit", change(strike(jacket, {wave = 1.1}), arm, crook))
assert(report("leather", change(strike(leather, {wave = 1.1}), arm, crook)) < 0.7 * suit, "Leather folds like wool")
strike(shirt, {sitting = true})
local seated = report("knee", change(shirt, leg, crook))
assert(seated > 2.5, "A bent knee gathers no cloth")
assert(report("knee outside", change(shirt, leg, back)) < 0.2 * seated, "The knee is not taut")
strike(shirt, {})
assert(report("arm at rest", change(shirt, arm, crook)) < 0.05, "A resting arm has folds")
assert(report("leg at rest", change(shirt, leg, crook)) < 0.05, "A straight leg has folds")
shirt.player.speed = 1.5
local walk = report("walking", jump(shirt, leg, {0, 0, 1}, 60, function(player, t) player.distance = 1.5 * t end))
assert(walk < 0.1, "Folds jump")
print("PASS folds")
