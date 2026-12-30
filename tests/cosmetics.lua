local Cosmetics = require("games.linden.character.cosmetics")
local Figure = require("games.linden.character.figure")
local Look = require("games.linden.character.look")

local bare, look = Look.neutral(), Look.neutral()
for key, labels in pairs(Cosmetics.labels) do
    assert(#labels == Look.limits[key] and bare[key] == 1, key)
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
    Cosmetics.apply(bare, skin, lashes)
    assert(skin.variant == face and lashes.variant == 0)
end

-- Only a lean body shows its bones. All bare skin carries the same code above the makeup, a net stays as it is.
assert(Figure.lean(bare) == 0 and Figure.lean({build = 9, fullness = 9}) == 0 and Figure.lean({build = 9, fullness = 1}) == 4)
assert(Figure.lean({build = 4, fullness = 5}) == 1 and Figure.lean({build = 5, fullness = 4}) == 2)
assert(Figure.lean({build = 1, fullness = 1}) == 7)
for body = 1, 2 do
    local slight = {body = body, build = 1, fullness = 1}
    local parts = {{kind = 1, variant = 65535}, {kind = 1}, {kind = 1, variant = -64}, {kind = 15, variant = 9}}
    for _ = 1, 2 do Cosmetics.bones(slight, parts) end
    local code = 65536 * (body == 1 and 15 or 7)
    assert(parts[1].variant == 65535 + code and parts[2].variant == code)
    assert(parts[3].variant == -64 and parts[4].variant == 9)
end

-- Bold make-up tells the pencil which brow it fills. The highest code still fits a 32-bit float exactly.
for brow = 1, Look.limits.brows do
    for glam = 1, Look.limits.glam do
        local parts = {{kind = 1, variant = 65535}}
        Cosmetics.bones({body = 1, build = 1, fullness = 1, brows = brow, glam = glam}, parts)
        assert(parts[1].variant == 65535 + 65536 * (15 + 16 * (glam - 1) * brow) and parts[1].variant < 2^24)
    end
end
local bold, thick = Look.neutral(), {}
bold.glam, bold.lashes = 2, 3
Cosmetics.apply(bold, {variant = 0}, thick)
assert(thick.variant == 6)
assert(Look.decode(Look.encode(bold)).glam == 2 and Look.decode(Look.encode(bare)).glam == 1)

for beard = 0, Look.limits.beard - 1 do
    for freckles = 0, Look.limits.freckles - 1 do check(beard + 8 * freckles) end
end
