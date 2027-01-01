-- Light spreads inside skin: the sun glows through an ear, a cheek stays free of red and cloth does not change.
local shader = require("engine.client.shader")
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Motion = require("games.linden.character.motion")
local Templates = require("games.linden.editor.templates")
local Picture = require("tests.picture")
local tone, warmth = Picture.tone, Picture.warmth
window.open(560, 420, "Skin light test", true)
window.limit(0)
local renderer = Renderer.new(2048, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)

local look = Look.decode(Templates.codes[5])
look.glasses, look.beard = 1, 1
local person = {id = 1, x = 0, z = 0, speed = 0, yaw = 0, state = {wave = 0, look = Look.encode(look)}}
local avatar = Avatar.new()
local eyes = Motion.eyeHeight(look.body, false, look.height)

-- A face looks along negative z, straight into the camera. The sun shines from the given side.
local function shot(scatter, x, z)
    renderer:film({hdr = true, scatter = scatter})
    renderer:atmosphere(x, 0.3, z, 0, 0, 0, 0, 0)
    window.begin()
    avatar:animate(person, 0)
    renderer:beginLayer(0, 0, eyes, 0, x, 0.3, z, 40)
    avatar:draw(renderer, person, 0)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, eyes, -0.75, 0, eyes - 0.05, 0, 34, 0x4888ba, 0xeecf8a, 0, 7000)
    avatar:draw(renderer, person, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Light that wandered far through skin has lost its blue.
local ear, cheek, brow, sleeve = {0.65, 0.37}, {0.40, 0.393}, {0.5, 0.19}, {0.14, 0.83}
local flat, deep = shot(false, 0.3, 1), shot(true, 0.3, 1)
print(("skin behind ear=%.2f cheek=%.2f -> %.2f"):format(warmth(deep, unpack(ear)), warmth(flat, unpack(cheek)),
                                                         warmth(deep, unpack(cheek))))
assert(warmth(deep, unpack(ear)) > 1.3 * warmth(deep, unpack(cheek)), "The sun does not glow through the ear")
assert(warmth(flat, unpack(cheek)) < 1.1 * warmth(deep, unpack(cheek)), "Skin without scattering blushes in the shade")
local before, after = shot(false, 0.2, -1), shot(true, 0.2, -1)
for i, value in ipairs(tone(before, unpack(brow))) do
    assert(math.abs(tone(after, unpack(brow))[i] - value) < 12, "Skin in the sun changed its tone")
end
for _, pair in ipairs({{flat, deep}, {before, after}}) do
    local a, b = tone(pair[1], unpack(sleeve)), tone(pair[2], unpack(sleeve))
    for i = 1, 3 do assert(math.abs(a[i] - b[i]) < 0.1, "Light spreads into cloth") end
end
print("PASS skin")
