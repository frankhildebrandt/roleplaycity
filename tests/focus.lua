-- Two actors at the same distance. The autofocus ray passes between them into the distance.
local Avatar = require("games.linden.avatar")
local Lens = require("engine.client.lens")
local Picture = require("tests.picture")
local Scene = require("engine.client.scene")
local Templates = require("games.linden.editor.templates")
window.open(720, 540, "Third person focus", true)
window.limit(0)
local renderer = Renderer.new(512, require("engine.client.shader"))
local lens = assert(Lens.new(renderer))
local world = {trace = function() return 1 end}
local camera = {eye = {x = 0, y = 1, z = 2.25}, target = {x = 0, y = 1, z = 0}}
local scene = {avatars = {}, renderer = renderer, world = world, scenery = function() end,
               graphics = {motion = 0.1, rays = 0}}
local actors = {}
for id, x in ipairs({-0.58, 0.58}) do
    local actor = {id = id, x = x, z = 0, speed = 0, yaw = id == 1 and 0 or math.pi,
                   state = {wave = 0, look = Templates.codes[id == 1 and 5 or 2]}}
    actors[id] = actor
    local avatar = Avatar.new()
    avatar:animate(actor, 0)
    scene.avatars[id] = avatar
end

renderer:atmosphere(0.7, 0.8, 0.6, 0, 0, 0, 0, 0)
window.begin()
renderer:beginLayer(0, 0, 1, 0, 0.7, 0.8, 0.6, 16)
renderer:endShadow()
window.finish()

local time = 0
local function shot(owner, blur, frames, name)
    -- Start each comparison at the end of the focus pull.
    time = time + 1
    scene.graphics.focus = blur
    for i = 1, frames do
        window.begin()
        time = time + 1/60
        lens:begin(scene, camera, owner, time)
        renderer:begin(0, 1, 2.25, 0, 1, 0, 54, 0x4888ba, 0xeecf8a, 0, 7000)
        Scene.draw(scene, {id = owner}, actors, camera, 0, false)
        renderer:finish()
        renderer:endEffects()
        if i == frames then
            if name and arg[4] == "proof" then assert(window.screenshot(arg[3] .. "/" .. name .. ".png")) end
            return Picture.take()
        end
        window.finish()
    end
end

-- Average red channel error over each half against the same image without depth of field.
local function difference(a, b, side)
    local total, half = 0, math.floor(a.width/2)
    for y = 0, a.height - 1 do
        local first = 4 * (y * a.width + (side-1) * half) + 1
        for i = first, first + 4*(half-1), 4 do
            total = total + math.abs(a.pixels:byte(i) - b.pixels:byte(i))
        end
    end
    return total / (a.height * half)
end

local function verify(aa, hdr, scale)
    local label = ("aa%d-%d-"):format(aa, scale * 100)
    renderer:resolution(scale)
    renderer:antialias(aa)
    renderer:film({hdr = hdr, bounce = hdr})
    -- Compare matching phases of the TAA sample sequence at each render resolution.
    local area = math.floor(720 * scale + 0.5) * math.floor(540 * scale + 0.5)
    local frames = aa == 3 and math.ceil(8 * math.max(1, 720 * 540 / area)) or 1
    if aa == 3 then shot(1, 0, frames) end
    local reference = shot(1, 0, frames, label .. "off")
    for owner = 1, 2 do
        -- The collected frames still remember the blur around the owner before.
        if aa == 3 then shot(owner, 1, 2 * frames) end
        local image = shot(owner, 1, frames, label .. owner)
        local own = difference(reference, image, owner)
        local other = difference(reference, image, 3-owner)
        print(("edges %d, scale %.2f, owner %d, error %.3f, other %.3f"):format(aa, scale, owner, own, other))
        assert(lens.focus == 32, "The camera owner caught the focus ray")
        assert(other > 0.1, "The other actor lost depth of field")
        assert(own < other * 0.15, "Depth of field blurred the camera owner")
    end
    camera.inside = true
    if aa == 3 then shot(1, 1, 2 * frames) end
    local first = shot(1, 1, frames)
    assert(difference(reference, first, 1) > 2, "The owner's body is visible in first person")
    assert(difference(reference, first, 2) > 0.1, "The owner mask leaked into first person")
    camera.inside = false
end

verify(0, false, 1)
if window.backend then
    verify(1, true, 1)
    verify(2, false, 0.77)
    verify(3, false, 0.67)
    verify(3, true, 1)
    verify(3, true, 1.5)
end
print("PASS focus")
