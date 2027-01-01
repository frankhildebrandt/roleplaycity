local Game = require("games.linden")
local Plan = require("games.linden.walkways.plan")
local Posture = require("games.linden.posture")
local Camera = require("engine.client.camera")
local Style = require("games.linden.client")
local world = require("engine.world").new(Game.layout)
local abs = math.abs

-- Pin the bytes of gestures, duty, objects and appearance. Changing them requires a new protocol version.
assert(Posture.encode({}) == "")
assert(Posture.encode({walk = 6, emote = 12}) == ":017000000")
assert(Posture.encode({walk = 6, emote = 12, activity = 5, remaining = 2, lift = 1.27, duty = 10}) == ":FxF001_0A")
assert(Posture.encode({walk = 3, sitting = true, car = 5}) == ":002050000")

local function packet(site)
    local state = Game.spawn(1, "Nora").state
    state.walk, state.climb, state.grip, state.lift = 6, site.id, 1, 1.16
    local copy = assert(Game.state.decode(Game.state.encode(state)))
    assert(copy.walk == 6 and copy.look == state.look and copy.climb == site.id and copy.grip == 1 and copy.lift == 1.16)
    for key, value in pairs({floor = 3, wave = 0.1, sitting = true, carry = 1, ragdoll = true,
        lift = site.height + 0.01, climb = 3, grip = 1.01}) do
        local old = state[key]
        state[key] = value
        assert(not Game.state.decode(Game.state.encode(state)), "Conflicting state accepted for " .. key)
        state[key] = old
    end
    state.grip = 0.4
    assert(not Game.state.decode(Game.state.encode(state)), "Transfer in mid-air")
    state.lift = 0
    assert(Game.state.decode(Game.state.encode(state)).lift == 0)
end

-- A camera turn, side keys and sprint cannot rotate or accelerate a ladder input.
local function keys()
    local camera, down, action = Camera.new()
    local original, focus = input, window.focused
    local function held(keyCode) return down[keyCode] end
    window.focused = function() return true end
    input = {down = held, pressed = held, mouse = function() return false end,
        wheel = function() return 0 end, delta = function() return 0, 0 end}
    local function dispatch(verb) action = verb end
    local p = {state = {climb = 1}}
    for _, yaw in ipairs({0, 1.2, math.pi, 5.2}) do
        camera.yaw = yaw
        for direction = -1, 1 do
            action = nil
            down = {[key.shift] = true, [string.byte("A")] = true, [string.byte("E")] = true,
                [string.byte("W")] = direction == 1, [string.byte("S")] = direction == -1}
            local x, z, run = Style.controls(camera, 1/60, dispatch, p)
            assert(x == 0 and z == -direction and not run and action == "use")
        end
    end
    input, window.focused = original, focus
end

-- The initial framing may turn the camera, but pausing or stepping off must preserve a manual pan.
local function cameraMotion(site, first, above)
    local p, camera = Game.spawn(1, "Nora"), Camera.new()
    p.x, p.z = Plan.point(site, 0, Plan.anchor)
    local y = above and site.height or 0
    local motion = {x = p.x, z = p.z, ground = y, eyeY = 1.57}
    camera.first, camera.yaw = first, 1.73
    local function update(t)
        p.state.grip = t
        camera:place(world, Style.viewpoint(camera, p, {motion = motion}))
        assert(camera.floor == y)
    end
    p.state.climb, p.state.lift = site.id, y
    for i = 0, 40 do update(i/40) end
    assert(camera.inside == first)
    if first then assert((camera.pitch > 0) == above) end
    camera:look(0.13, 0.02, 0)
    local yaw, pitch = camera.yaw, camera.pitch
    update(1)
    assert(camera.yaw == yaw and camera.pitch == pitch)
    for i = 39, 0, -1 do update(i/40) end
    assert(abs(math.sin(camera.yaw + site.yaw - 0.13)) < 0.0001 and abs(camera.pitch-0.115) < 0.0001)
    p.state.climb, p.state.lift = nil, nil
    update(nil)
    assert(not camera.ladder)
end

keys()
for _, site in ipairs(Plan.sites) do
    packet(site)
    for _, first in ipairs({true, false}) do
        cameraMotion(site, first, true)
        cameraMotion(site, first, false)
    end
end
