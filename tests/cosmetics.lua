local Cosmetics = require("games.linden.character.cosmetics")
local Figure = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local Dyes = require("games.linden.character.dyes")

local bare = Look.neutral()
for key, labels in pairs(Cosmetics.labels) do
    assert(#labels == Look.limits[key] and bare[key] == 1, key)
end
for key, pigments in pairs(Cosmetics.pigments) do assert(#pigments == #Cosmetics.labels[key] and not pigments[1], key) end

-- The tables of the shader hold one row for every choice.
local function read(name)
    local file = assert(io.open("shaders/" .. name))
    local source = file:read("*a")
    file:close()
    return source
end
local source, paint = read("cosmetics.glsl"), read("face_paint.glsl")
local function rows(name, count)
    assert(tonumber(source:match("const vec%d " .. name .. "%[(%d+)%] = ")) == count, name)
end
for _, name in ipairs({"lids", "wings", "unders", "extras"}) do rows(name, #Cosmetics.labels.eyeliner - 1) end
for _, name in ipairs({"washes", "accents", "folds", "corners", "roots", "glows"}) do rows(name, #Cosmetics.labels.eyeStyle - 4) end
for motif = 1, #Cosmetics.labels.facePaint - 1 do assert(paint:find("motif == " .. motif .. "[^%d]"), motif) end
for style = 1, #Cosmetics.labels.lipStyle - 1 do assert(source:find("style == " .. style .. "[^%d]"), style) end

-- Return the marks of a face in the order of the zones.
local brown = 0x513425
local function applied(changes, face)
    local look, skin = Look.neutral(), {variant = face or 0}
    for key, value in pairs(changes) do look[key] = value end
    Cosmetics.apply(look, skin, brown)
    return skin, look
end

-- Each choice reaches the shader through a zone of its own. Beard and freckles stay in the low bits.
for _, field in ipairs({{"eyeshadow", 1}, {"lipstick", 4}, {"blush", 5}}) do
    local key, zone = unpack(field)
    for value = 2, Look.limits[key] do
        local skin = applied({[key] = value}, 37)
        assert(skin.variant == 64 + 37 and skin.zones[zone][1] == zone, key)
        assert(skin.zones[zone][2] == Cosmetics.pigments[key][value] and skin.zones[zone][3] > 0, key)
        for i, other in ipairs(skin.zones) do assert(i == zone or other[3] == 0, key) end
    end
end
for value = 2, Look.limits.eyeliner do assert(applied({eyeliner = value}).zones[3][3] == value - 1) end
for value = 2, Look.limits.facePaint do
    local zone = applied({facePaint = value}).zones[6]
    assert(zone[3] == value - 1 and zone[2] >= 0)
    assert(applied({facePaint = value, paintColor = 9}).zones[6][2] == Dyes.colors[9])
end
for key, step in pairs({complexion = 1, contour = 8, highlighter = 64}) do
    assert(Look.limits[key] <= 8)
    for value = 2, Look.limits[key] do assert(applied({[key] = value}).zones[8][3] == step * (value - 1)) end
end
assert(applied({eyeliner = 2}).zones[3][2] ~= applied({eyeliner = 3}).zones[3][2])
assert(applied({eyeliner = 2, linerColor = 30}).zones[3][2] == Dyes.colors[30])
assert(applied({eyeshadow = 5, eyeAccent = 40}).zones[2][2] == Dyes.colors[40])

-- A placement without colour paints nothing. Smoky eyes bring their own kohl, gloss works on bare lips.
for _, unused in ipairs({{eyeAccent = 7}, {eyeStyle = 9}, {blushStyle = 3}, {linerColor = 5}, {paintColor = 5}, {shadowFinish = 4},
                         {lashes = 6}, {browStyle = 5}, {browStyle = 7}}) do
    local skin = applied(unused, 63)
    assert(skin.variant == 63 and not skin.zones)
end
assert(applied({eyeStyle = 2}).zones[1][3] == 2 and applied({lipStyle = 3}).zones[4][3] == 2)

-- Taking the make-up off leaves the same skin as before.
local worn = applied({lipstick = 3, facePaint = 9}, 21)
Cosmetics.apply(bare, worn, brown)
assert(worn.variant == 21 and not worn.zones)

-- Drawn brows replace the loose hairs, bleached ones keep them, shaved ones have neither.
for style = 1, Look.limits.browStyle do
    local skin, look = applied({browStyle = style, brows = 4})
    local drawn, hairs = skin.zones ~= nil, Cosmetics.brows(look, brown)
    assert(drawn == Cosmetics.drawnBrows(look) and not (drawn and hairs))
    assert((hairs ~= nil) == (style == 1 or style == 5))
    if drawn then assert(skin.zones[7][2] == brown and skin.zones[7][3] == style - 1 + 24) end
end

-- The natural lashes keep their coats. False ones have a texture, a length and rows of their own.
for style = 1, Look.limits.lashes do
    local texture, coat, color = Cosmetics.lashes({lashes = style, lashColor = 1})
    if style < 5 then
        assert(texture == "lashes.png" and coat == style - 1 and color)
    elseif style == 5 then
        assert(not texture)
    else
        assert(math.floor(coat / 16) % 2 == 1 and coat < 512 and math.floor(coat / 32) % 4 < 3)
        assert(io.open("assets/characters/" .. texture, "rb")):close()
    end
    if texture then assert(select(3, Cosmetics.lashes({lashes = style, lashColor = 12})) == Dyes.colors[12]) end
end

-- Only a lean body shows its bones. All bare skin carries the same code above the makeup, including skin under a net.
assert(Figure.lean(bare) == 0 and Figure.lean({build = 9, fullness = 9}) == 0 and Figure.lean({build = 9, fullness = 1}) == 4)
assert(Figure.lean({build = 4, fullness = 5}) == 1 and Figure.lean({build = 5, fullness = 4}) == 2)
assert(Figure.lean({build = 1, fullness = 1}) == 7)
for body = 1, 2 do
    local slight = {body = body, build = 1, fullness = 1}
    local parts = {{kind = 1, variant = 2^20 - 1}, {kind = 1}, {kind = 1, variant = -64}, {kind = 15, variant = 9}, {kind = 1, variant = -128}}
    for _ = 1, 2 do Cosmetics.bones(slight, parts) end
    local code = 2^20 * (body == 1 and 15 or 7)
    assert(parts[1].variant == 2^20 - 1 + code and parts[2].variant == code)
    assert(parts[3].variant == -64 - code and parts[4].variant == 9 and parts[5].variant == -128 - code)
end
