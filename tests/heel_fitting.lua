local Avatar = require("games.linden.avatar")
local Framing = require("games.linden.editor.framing")
local Look = require("games.linden.character.look")
local Preview = require("games.linden.editor.preview")
local Stature = require("games.linden.character.stature")
local sole = require("games.linden.character.animation.soles")
local abs = math.abs

-- Read the two actual contact shadows from the posed avatar, not just its gait targets.
local function contacts(avatar)
    local count = 0
    local function contact(_, x, y, z, u, v, w)
        assert(abs(y) < 0.0001 and abs(v) < 0.0001)
        assert((x-u)^2 + (z-w)^2 > 0.09^2)
        count = count + 1
    end
    avatar:contacts({contact = contact}, {x = 0, z = 0})
    assert(count == 2)
end

-- Refit the same mannequin, including views which temporarily remove the shoes.
local function fit(renderer, body, height)
    local preview, look = Preview.new(), Look.neutral()
    local player, avatar = preview.player, preview.avatar
    look.body, look.height, look.top, look.bottom = body, height, 25, 40
    look.shoes, look.socks = 4, 4
    local eye = Stature.eyeHeight(body, false, height)
    local w, h = window.size()
    local layout = {stage = w, h = h, previewBottom = h-55}
    local function frame(view)
        preview:frame(view, look)
        local saved = Look.encode(look)
        player.state.look = preview:selection(look)
        local _, target = Framing.place(preview, renderer, look, layout, 0)
        assert(Look.encode(look) == saved)
        contacts(avatar)
        return target, avatar.motion.eyeY - eye
    end
    local face, shoe, wide = frame("face"), frame("feet"), frame("full")
    for color = 1, 3 do
        look.shoes = color
        local close, gain = frame("face")
        assert(avatar.parts.sole == sole(body, 1) and gain > 0.02 and abs(close - face - gain) < 1e-6)
    end
    look.shoes = 4
    for _, cut in ipairs({29, 46}) do
        look.shoeCut = cut
        local close, gain = frame("face")
        assert(gain > 0.05 and abs(close - face - gain) < 1e-6)
        assert(frame("feet") == shoe)
        assert(abs(frame("full") - wide - gain/2) < 1e-6)
        local _, bare = frame("socks")
        assert(bare == 0 and not avatar.parts.sole and look.shoeCut == cut)
    end
    look.costume = 17
    frame("full")
    assert(not avatar.parts.sole and avatar.motion.eyeY == eye)
    look.costume, player.state.duty = 1, 8
    frame("full")
    assert(avatar.parts.sole == sole(body, 1) and avatar.motion.eyeY > eye)
    player.state.duty = nil
    frame("full")
    assert(avatar.parts.sole and avatar.motion.eyeY > eye)
end

-- Look at the other actor's final eye height without changing their replicated position or look.
local function conversation(body)
    local world = {height = function() return 0 end, trace = function() return 1 end}
    local look = Look.neutral()
    look.body, look.top, look.bottom, look.shoes, look.socks = body, 25, 40, 4, 4
    local bare = {id = 1, x = 0, z = 0, yaw = 0, speed = 0, state = {wave = 0, look = Look.encode(look)}}
    look.shoeCut = 29
    local code = Look.encode(look)
    local high = {id = 2, x = 0, z = -1, yaw = math.pi, speed = 0, state = {wave = 0, look = code}}
    local a, b, actors = Avatar.new(), Avatar.new(), {bare, high}
    for frame = 1, 2 do
        a:animate(bare, frame, actors, world)
        b:animate(high, frame, actors, world)
    end
    local pitch = math.atan(b.parts.sole.gain)
    assert(abs(a.motion.face.elevation - pitch) < 1e-6 and abs(b.motion.face.elevation + pitch) < 1e-6)
    assert(high.z == -1 and high.state.look == code and not high.state.eyeY)
end

return function(renderer)
    window.begin()
    for body = 1, 2 do
        for _, height in ipairs({1, 5, 9}) do fit(renderer, body, height) end
        conversation(body)
    end
    window.finish()
    print("PASS heels | preview, foot shadows, gaze, temporary removal, mascot and duty overrides")
end
