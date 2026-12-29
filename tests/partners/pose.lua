local Figure = require("tests.animation_figure")
local Format = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local sole = require("games.linden.character.animation.soles")
local Catalog = require("games.linden.partners.catalog")
local State = require("games.linden.partners.state")
local arrange = require("games.linden.partners.pose")
local start = State.period - 25
local max, min, sin, cos = math.max, math.min, math.sin, math.cos
local count, errorMax = 0, 0

local function figure(id, body, height, size, gap, angle, action, shoe)
    local look = Look.neutral()
    look.body, look.height = body, height
    for _, field in ipairs(Format.fields) do look[field] = size end
    local p = {action = action, start = start, lead = id == 1, passed = false, peer = 3-id}
    local f = Figure.new(body, {partner = p}, nil, height, sole(body, shoe), look)
    local actor = f.player
    actor.id, actor.yaw = id, angle + (id-1)*math.pi
    actor.x, actor.z = 13+sin(actor.yaw)*gap/2, -17+cos(actor.yaw)*gap/2
    return f
end

-- Read the finished skeleton independently of the arm solver, in the first participant's axes.
local function relative(a, joint, b, other)
    local ax, ay, az = a:at(joint)
    local bx, by, bz = b:at(other)
    local c, s = cos(a.player.yaw), sin(a.player.yaw)
    return (ax-bx)*c - (az-bz)*s, ay-by, -(ax-bx)*s - (az-bz)*c
end

local function contact(a, right, b, left, x, y, z)
    local dx, dy, dz = relative(a, "middle_01_" .. right, b, "middle_01_" .. left)
    local error = math.sqrt((dx-x)^2 + (dy-y)^2 + (dz-z)^2)
    assert(error < 0.001, ("Griff um %.1f mm verfehlt"):format(error*1000))
    count, errorMax = count+1, max(errorMax, error)
end

local function embrace(a, b)
    local x, y, z = relative(a, "head", b, "head")
    assert(x*x+y*y+z*z > 0.21^2)
    for _, side in ipairs({"r", "l"}) do
        local dx, _, front = relative(a, "middle_01_" .. side, b, "spine_03")
        assert(front > 0 and math.abs(dx) < 0.30, "Hand verfehlt Rücken")
    end
end

local function pair(action, gap, angle, size, dy, first, second)
    local a = figure(1, first[1], first[2], size, gap, angle, action, first[3])
    local b = figure(2, second[1], second[2], size, gap, angle, action, second[3])
    local avatars, actors = {a, b}, {a.player, b.player}
    local ax, az, bx, bz = a.player.x, a.player.z, b.player.x, b.player.z
    local previous, high, low = nil, -1, 10
    for tick = 0, Catalog.duration(action)-1, 3 do
        for i, f in ipairs(avatars) do
            local actor = f.player
            actor.tick, actor.sampleTick = start+tick+3, start+tick
            actor.state.partner.passed = not Catalog.labels[action] and tick >= Catalog.contact
            f:apply(1/20)
            f.ground, f.motion.ground = i == 1 and dy or 0, i == 1 and dy or 0
        end
        arrange(avatars, actors)
        assert(a.pair and a.pair == b.pair)
        if tick == 0 or tick >= Catalog.duration(action)-15 then assert(a.pair.weight == 0) end
        assert(a.player.x == ax and a.player.z == az and b.player.x == bx and b.player.z == bz)
        for _, f in ipairs(avatars) do
            local ground = 10
            for _, side in ipairs({"l", "r"}) do
                for _, point in ipairs(f:sole(side)) do ground = min(ground, point[2] - f.ground) end
            end
            assert(ground > -0.003 and ground < 0.006, "Kein sicherer Stand")
        end
        if action == "shake" and tick >= 42 and tick <= 111 then
            contact(a, "r", b, "r", 0.034, 0, 0.09)
            local _, y = a:at("middle_01_r")
            high, low = max(high, y), min(low, y)
        elseif action == "dance" and tick >= 51 and tick <= 480 then
            contact(a, "r", b, "l", 0, 0.034, 0.086)
            contact(a, "l", b, "r", 0, -0.034, 0.086)
        elseif action == "hug" and tick >= 69 and tick <= 141 then
            embrace(a, b)
            embrace(b, a)
        elseif not Catalog.labels[action] and tick >= 24 and tick <= 141 then
            local passed = tick >= Catalog.contact
            local prop = assert((passed and b or a).held)
            assert(prop.action == action and not (passed and a or b).held)
            if tick >= 66 and tick <= 102 then
                contact(a, "r", b, "r", 2*prop.side, 0, 2*prop.front)
            end
            if tick == Catalog.contact then
                assert((prop.x-previous.x)^2 + (prop.y-previous.y)^2 + (prop.z-previous.z)^2 < 0.01^2)
            end
            previous = prop
        end
    end
    if action == "shake" then assert(high-low > 0.075) end
end

-- Both rigs, high heels, different ground heights, rotated pairs and the tick wrap.
local tall, short, heels = {1, 9, 1}, {2, 1, 3}, {2, 9, 29}
for _, action in ipairs({"shake", "hug", "dance", "water", "coffee", "parcel"}) do
    pair(action, 1.15, -1.23, 1, 0.12, tall, short)
    pair(action, 1.15, 2.67, 9, -0.12, short, tall)
    pair(action, 0.64, 0, 5, 0, tall, tall)
    pair(action, 1.15, 0.48, 9, 0, short, short)
    pair(action, 0.64, -2.44, 5, 0.12, heels, {1, 1, 3})
end
print(("PASS %d Griffkontakte, größter Versatz %.4f mm"):format(count, errorMax*1000))

-- Join in the middle of the handover. Never draw the prop twice, with a stale role, or across a closing door.
local a = figure(1, 1, 6, 5, 1, 0, "water", 1)
local b = figure(2, 2, 4, 5, 1, 0, "water", 3)
local avatars, actors = {a, b}, {a.player, b.player}
local world = {
    height = function() return 0 end, blocked = function() return false end, trace = function() return 1 end,
}
local function show()
    for _, f in ipairs(avatars) do
        f:apply(1/60)
        f.motion.ground = 0
    end
    arrange(avatars, actors, world)
    assert(not (a.held and b.held))
    return a.held or b.held
end
a.player.tick, b.player.tick = start+78, start+78
assert(show() and a.held)
local role = b.player.state.partner
for key, value in pairs({peer = 3, action = "hug", lead = true, start = 2, passed = true}) do
    local saved = role[key]
    role[key] = value
    assert(not show())
    role[key] = saved
end
actors[2] = nil
assert(not show())
actors[2] = b.player
b.player.tick = start+81
assert(not show())
a.player.tick = start+81
assert(show())
world.trace = function() return 0.4 end
assert(not show())
