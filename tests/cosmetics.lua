local Cosmetics = require("games.linden.character.cosmetics")
local Figure = require("games.linden.character.figure")
local Figure = require("games.linden.character.figure")
local Look = require("games.linden.character.look")

local bare, look = Look.neutral(), Look.neutral()
for key, labels in pairs(Cosmetics.labels) do
    assert(#labels == Look.limits[key] and bare[key] == 1, key)
end

-- The swatches of the editor promise the colours of the shader.
local file = assert(io.open("shaders/cosmetics.glsl"))
local source = file:read("*a")
file:close()
for key, name in pairs({lipstick = "lipColors", eyeshadow = "shadowColors", blush = "cheekColors"}) do
    local pigments = Cosmetics.pigments[key]
    local count, body = source:match("const vec3 " .. name .. "%[(%d+)%] = vec3%[%d+%]%((.-)\n%);")
    assert(#pigments == #Cosmetics.labels[key] and tonumber(count) == #pigments - 1, key)
    local i = 1
    for r, g, b in body:gmatch("vec3%(([%d.]+), ([%d.]+), ([%d.]+)%)") do
        i = i + 1
        local rgb = pigments[i]
        for shift, value in pairs({[65536] = r, [256] = g, [1] = b}) do
            assert(math.abs(math.floor(rgb / shift) % 256 / 255 - value) < 0.08, key .. " " .. i)
        end
    end
    assert(i == #pigments, key)
end

-- Reuse the same parts through every palette combination, then remove the makeup.
local function check(face)
    local skin, lashes = {variant = face}, {}
    for colors = 0, 63 do
        look.lipstick, look.eyeshadow = colors % 8 + 1, math.floor(colors / 8) + 1
        for accents = 0, 63 do
            look.blush, look.eyeliner = accents % 4 + 1, math.floor(accents / 4) % 4 + 1
            look.lashes = math.floor(accents / 16) + 1
            Cosmetics.apply(look, skin, lashes)
            assert(skin.variant == face + 64 * colors + 4096 * (accents % 16))
            assert(lashes.variant == look.lashes - 1)
        end
    end
    look.blush, look.eyeliner = 4, 4
    for lips = 1, 16 do
        for shadow = 1, 16 do
            for style = 1, 4 do
                look.lipstick, look.eyeshadow, look.eyeStyle = lips, shadow, style
                Cosmetics.apply(look, skin, lashes)
                local n = skin.variant
                assert(n < 2^24 and n % 64 == face and math.floor(n / 4096) % 16 == 15)
                local later = math.floor(n / 65536)
                assert(math.floor(n / 64) % 8 + 8 * (later % 2) == lips - 1)
                assert(math.floor(n / 512) % 8 + 8 * (math.floor(later / 2) % 2) == shadow - 1)
                assert(math.floor(later / 4) == style - 1)
            end
        end
    end
    look.eyeStyle = 1
    Cosmetics.apply(bare, skin, lashes)
    assert(skin.variant == face and lashes.variant == 0)
end

-- Only a lean body shows its bones. All bare skin carries the same code above the makeup, a net stays as it is.
assert(Figure.lean(bare) == 0 and Figure.lean({build = 9, fullness = 9}) == 0 and Figure.lean({build = 9, fullness = 1}) == 4)
assert(Figure.lean({build = 4, fullness = 5}) == 1 and Figure.lean({build = 5, fullness = 4}) == 2)
assert(Figure.lean({build = 1, fullness = 1}) == 7)
for body = 1, 2 do
    local slight = {body = body, build = 1, fullness = 1}
    local parts = {{kind = 1, variant = 2^20 - 1}, {kind = 1}, {kind = 1, variant = -64}, {kind = 15, variant = 9}}
    for _ = 1, 2 do Cosmetics.bones(slight, parts) end
    local code = 2^20 * (body == 1 and 15 or 7)
    assert(parts[1].variant == 2^20 - 1 + code and parts[2].variant == code)
    assert(parts[3].variant == -64 and parts[4].variant == 9)
end

for beard = 0, Look.limits.beard - 1 do
    for freckles = 0, Look.limits.freckles - 1 do check(beard + 8 * freckles) end
end
