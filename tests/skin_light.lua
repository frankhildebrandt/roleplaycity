-- Light spreads inside skin: the sun glows through an ear, a cheek stays free of red and cloth does not change.
local shader = require("engine.client.shader")
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Motion = require("games.linden.character.motion")
local Templates = require("games.linden.editor.templates")
window.open(560, 420, "Skin light test", true)
window.limit(0)
local renderer = Renderer.new(2048, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)

local file = (arg[3] or "build") .. "/skin-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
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
    local width, height = window.renderSize()
    assert(window.screenshot(file))
    window.finish()
    local stream = assert(io.open(file, "rb"))
    local pixels = assert(stream:read("*a"))
    stream:close()
    assert(os.remove(file))
    return {pixels = pixels, width = width, height = height}
end

-- Mean red, green and blue of a small square around a point, given as shares of the picture.
local function tone(picture, u, v)
    local sum, count = {0, 0, 0}, 0
    for y = math.floor((v - 0.012) * picture.height), math.floor((v + 0.012) * picture.height) do
        for x = math.floor((u - 0.012) * picture.width), math.floor((u + 0.012) * picture.width) do
            local r, g, b = picture.pixels:byte(4 * (y * picture.width + x) + 1, 4 * (y * picture.width + x) + 3)
            sum[1], sum[2], sum[3], count = sum[1] + r, sum[2] + g, sum[3] + b, count + 1
        end
    end
    return {sum[1] / count, sum[2] / count, sum[3] / count}
end

-- Red against blue. Light that wandered far through skin has lost its blue.
local function warmth(picture, u, v)
    local seen = tone(picture, u, v)
    return seen[1] / seen[3]
end

local ear, cheek, brow, sleeve = {0.655, 0.393}, {0.40, 0.393}, {0.5, 0.19}, {0.14, 0.83}
local flat, deep = shot(false, 0.3, 1), shot(true, 0.3, 1)
print(("skin behind ear=%.2f cheek=%.2f -> %.2f"):format(warmth(deep, unpack(ear)), warmth(flat, unpack(cheek)),
                                                         warmth(deep, unpack(cheek))))
assert(warmth(deep, unpack(ear)) > 1.3 * warmth(deep, unpack(cheek)), "The sun does not glow through the ear")
assert(warmth(deep, unpack(cheek)) < 0.9 * warmth(flat, unpack(cheek)), "Light reaches through the whole head")
local before, after = shot(false, 0.2, -1), shot(true, 0.2, -1)
for i, value in ipairs(tone(before, unpack(brow))) do
    assert(math.abs(tone(after, unpack(brow))[i] - value) < 12, "Skin in the sun changed its tone")
end
for _, pair in ipairs({{flat, deep}, {before, after}}) do
    local a, b = tone(pair[1], unpack(sleeve)), tone(pair[2], unpack(sleeve))
    for i = 1, 3 do assert(math.abs(a[i] - b[i]) < 0.1, "Light spreads into cloth") end
end
print("PASS skin")
